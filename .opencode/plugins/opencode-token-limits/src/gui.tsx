import { createMemo, createSignal } from "solid-js"
import { Portal } from "solid-js/web"
import {
  Command,
  MenuItem,
  Panel,
  Plugin,
  Slot,
  Style,
  type PanelTab,
  type SessionRef,
} from "@opencode/plugin/gui"
import type {
  ModelInfo,
  SessionInfo,
  SessionMessageInfo,
} from "@opencode/client"
import css from "./style.css?inline"
import {
  DEFAULT_HANDOFF_PROMPT,
  findHandoffPath,
  rankSessions,
  renderHandoffPrompt,
  sessionRow,
  SESSIONS_MAX,
  type ContextTone,
  type SessionAction,
  type SessionOrder,
  type SessionRow,
} from "./context"
import { TokenLimits, type Limits, type MeterSnapshot } from "./rpc"
import {
  DEFAULT_SUBTITLE,
  LimitsCard,
  LimitsWidget,
  type ViewState,
  type WorkspaceInfo,
} from "./widget"

const POLL_MS = 1_000
/** Relee o endpoint oficial a cada 10s (o Console remoto é caro; 1/s seria abuso). */
const LIMITS_TTL_MS = 10_000
/** Acima disso, os números são marcados como desatualizados na tela. */
const STALE_MS = 45_000

/** Regras oficiais do plano Go: https://opencode.ai/docs/console/go/#usage-limits */
const OFFICIAL_HINT =
  "Fonte oficial: /api/experimental/usage/limits → OpenCode Console. " +
  "Plano Go: janela de 5h = 20% do limite mensal, semanal = 50%, mensal = 100%. " +
  "Limites em dólares por modelo; renovação na data da assinatura."

interface GoMeter {
  percent?: number
  limited?: boolean
  resetsAt?: number
}

interface GoLimits {
  rolling?: GoMeter
  weekly?: GoMeter
  monthly?: GoMeter
}

interface GoResponse {
  data?: { go?: GoLimits; workspace?: WorkspaceInfo }
}

/** O método oficial completo: `client.experimental.usage.limits(input?, opts?)`. */
type LimitsClient = {
  experimental?: {
    usage?: {
      limits?: (
        input?: unknown,
        requestOptions?: unknown,
      ) => Promise<GoResponse>
    }
  }
}

function normalize(raw: GoLimits | undefined): Limits | null {
  if (!raw?.rolling || !raw?.weekly || !raw?.monthly) return null
  const meter = (value: GoMeter) => ({
    percent: Number.isFinite(value.percent) ? Number(value.percent) : 0,
    limited: value.limited === true,
    resetsAt: Number.isFinite(value.resetsAt) ? Number(value.resetsAt) : 0,
  })
  return {
    rolling: meter(raw.rolling),
    weekly: meter(raw.weekly),
    monthly: meter(raw.monthly),
  }
}

interface FreshLimits {
  limits: Limits
  workspace: WorkspaceInfo | null
}

export default Plugin.define({
  i18n: {
    en: {
      "command.toggle": "Toggle Limits panel",
      "command.refresh": "Refresh Limits from Console",
      "command.group": "Usage",
      "menu.open": "Usage limits",
      "panel.title": "Limits",
    },
    "pt-BR": {
      "command.toggle": "Alternar painel de limites",
      "command.refresh": "Recarregar limites do Console",
      "command.group": "Uso",
      "menu.open": "Limites de uso",
      "panel.title": "Limits",
    },
  },

  setup(ctx) {
    const options = (ctx.options ?? {}) as Record<string, unknown>
    const top = typeof options.top === "number" ? options.top : 52
    const right = typeof options.right === "number" ? options.right : 16
    const pollMs =
      typeof options.pollMs === "number" && options.pollMs >= 250
        ? options.pollMs
        : POLL_MS
    const limitsTtlMs =
      typeof options.limitsTtlMs === "number" && options.limitsTtlMs >= 1_000
        ? options.limitsTtlMs
        : LIMITS_TTL_MS
    const subtitleText =
      typeof options.subtitle === "string" && options.subtitle.trim()
        ? options.subtitle
        : DEFAULT_SUBTITLE
    /** Opcional: fixa o org id esperado e alerta se o Console devolver outro. */
    const expectedWorkspace =
      typeof options.workspace === "string" && options.workspace.length > 0
        ? options.workspace
        : null
    /** Seção "Context by session" (ligada por padrão). */
    const showSessions = options.sessions !== false
    /** Máximo de sessões no card (padrão 5). */
    const sessionsMax =
      typeof options.sessionsMax === "number" && options.sessionsMax >= 1
        ? Math.min(20, Math.floor(options.sessionsMax))
        : SESSIONS_MAX
    /** Opcional: divisor explícito (só quando o modelo não está no catálogo). */
    const fallbackContextLimit =
      typeof options.contextLimit === "number" && options.contextLimit >= 1_000
        ? options.contextLimit
        : 0
    /** Prompt colado na sessão nova do handoff; `{handoff}` = caminho do arquivo. */
    const handoffPrompt =
      typeof options.handoffPrompt === "string" && options.handoffPrompt.trim()
        ? options.handoffPrompt
        : DEFAULT_HANDOFF_PROMPT

    const [open, setOpen] = createSignal(false)
    const [pinned, setPinned] = createSignal(false)
    const [state, setState] = createSignal<ViewState>({
      limits: null,
      meter: null,
      now: Date.now(),
      error: null,
      workspace: null,
      fetchedAt: null,
      stale: true,
      refreshing: false,
    })

    /* --- Leitura da fonte OFICIAL ----------------------------------- */

    let lastLimits: Limits | null = null
    let lastWorkspace: WorkspaceInfo | null = null
    let fetchedAt: number | null = null
    let lastAttempt = 0
    let lastError: string | null = "Aguardando primeira leitura do Console…"
    let inFlight = false

    /**
     * ÚNICA fonte das 3 linhas: `GET /api/experimental/usage/limits`.
     * É o mesmo endpoint que o site do Console usa — NÃO calculamos nada
     * localmente a partir de tokens de sessão.
     *
     * `ctx.client` é relido a cada chamada (ele muda após restart do servidor).
     */
    const readLimits = async (): Promise<FreshLimits> => {
      const client = ctx.client as unknown as LimitsClient
      const call = client?.experimental?.usage?.limits
      if (typeof call !== "function") {
        throw new Error("client.experimental.usage.limits indisponível")
      }
      const response = await call.call(client.experimental!.usage, undefined, {
        headers: { "cache-control": "no-cache", pragma: "no-cache" },
      })
      const limits = normalize(response?.data?.go)
      if (!limits) throw new Error("Resposta oficial sem go.rolling/weekly/monthly")
      return { limits, workspace: response?.data?.workspace ?? null }
    }

    const publish = (meter: MeterSnapshot | null) => {
      const now = Date.now()
      const age = fetchedAt === null ? Infinity : now - fetchedAt
      const mismatchId =
        expectedWorkspace && lastWorkspace && lastWorkspace.id !== expectedWorkspace
          ? lastWorkspace.id
          : null
      const error = mismatchId
        ? `Workspace divergente: esperado ${expectedWorkspace}, recebido ${mismatchId}`
        : lastError

      setState({
        limits: lastLimits,
        meter,
        now,
        workspace: lastWorkspace,
        fetchedAt,
        // Nunca exibimos número velho "silenciosamente": se falhou ou passou
        // do TTL, o card mostra o aviso e o botão de recarregar.
        stale: lastLimits === null || age > STALE_MS || error !== null,
        error,
        refreshing: false,
      })
    }

    const refresh = async (force = false) => {
      if (inFlight) return
      inFlight = true
      setState((current) => ({ ...current, refreshing: true }))
      try {
        const now = Date.now()

        if (force || now - lastAttempt >= limitsTtlMs) {
          lastAttempt = now
          try {
            const fresh = await readLimits()
            lastLimits = fresh.limits
            lastWorkspace = fresh.workspace
            fetchedAt = Date.now()
            lastError = null
          } catch (cause) {
            lastError = `Falha ao ler limites oficiais: ${
              cause instanceof Error ? cause.message : String(cause)
            }`
          }
        }

        // Rodapé: medição LOCAL de tokens/min (parte nova do plugin).
        let meter: MeterSnapshot | null = null
        try {
          const raw = await ctx.client.rpc(TokenLimits).snapshot({})
          meter = raw as unknown as MeterSnapshot
        } catch {
          // A parte server ainda não carregou (ou está em outro servidor).
        }

        publish(meter)
      } finally {
        inFlight = false
      }
    }

    const forceRefresh = () => {
      lastAttempt = 0
      void refresh(true)
    }

    const openConsole = () => {
      void ctx.system.openExternal(
        lastWorkspace?.usageURL ?? "https://opencode.ai/console",
      )
    }

    const subtitle = () => subtitleText

    /* --- contexto por sessão ---------------------------------------- */

    // Transcrição e catálogo de modelos são lidos UMA vez por sessão; depois o
    // store reativo do app mantém os tokens atualizados sozinho (eventos).
    const primed = new Set<string>()
    const priming = new Set<string>()
    const attempts = new Map<string, number>()
    const syncedLocations = new Set<string>()

    const primeSessions = () => {
      if (!showSessions) return
      const current = ctx.sessions.current()
      const refs = [...ctx.sessions.list()]
      // A sessão montada entra mesmo antes de a aba aparecer na lista.
      if (current && !refs.some((ref) => ref.key === current.key)) refs.unshift(current)

      for (const ref of refs) {
        if (primed.has(ref.key) || priming.has(ref.key)) continue
        // Falha transitória não vira polling infinito: no máximo 3 tentativas.
        const tried = attempts.get(ref.key) ?? 0
        if (tried >= 3) continue
        attempts.set(ref.key, tried + 1)
        priming.add(ref.key)

        const location = ref.location
        const locationKey = `${ref.server.id}\n${location?.directory ?? ""}\n${location?.workspaceID ?? ""}`

        void (async () => {
          // O catálogo é por diretório, não por sessão: sincroniza uma vez.
          if (!syncedLocations.has(locationKey)) {
            syncedLocations.add(locationKey)
            try {
              await ref.server.data.location.model.sync(location)
            } catch {
              // Sem catálogo: a linha cai no limite de fallback ("estimated").
              syncedLocations.delete(locationKey)
            }
          }
          try {
            await ref.server.data.session.message.sync(ref.id)
            primed.add(ref.key)
          } catch {
            // Transcrição indisponível agora; tenta de novo no próximo tick.
          } finally {
            priming.delete(ref.key)
          }
        })()
      }
    }

    const readInfo = (ref: SessionRef): SessionInfo | undefined => {
      try {
        const data = ref.server.data
        return data.session.missing(ref.id) ? undefined : data.session.get(ref.id)
      } catch {
        return undefined
      }
    }

    const readMessages = (ref: SessionRef): SessionMessageInfo[] => {
      try {
        return ref.server.data.session.message.list(ref.id)
      } catch {
        return []
      }
    }

    const readModels = (ref: SessionRef): ModelInfo[] => {
      try {
        return ref.server.data.location.model.list(ref.location) ?? []
      } catch {
        return []
      }
    }

    const isRunning = (ref: SessionRef): boolean => {
      try {
        return ref.server.data.session.status(ref.id) === "running"
      } catch {
        return false
      }
    }

    /**
     * Uma linha por sessão ABERTA (abas da shell) + a sessão montada. Os tokens
     * vêm da última mensagem do assistente com uso, após a última compactação
     * concluída — exatamente a regra que o app usa no indicador de contexto.
     */
    const collectSessions = (): SessionRow[] => {
      if (!showSessions) return []
      const current = ctx.sessions.current()
      const byKey = new Map<string, SessionRef>()
      for (const ref of ctx.sessions.list()) byKey.set(ref.key, ref)
      if (current) byKey.set(current.key, current)

      const rows = [...byKey.values()].map((ref) => {
        const info = readInfo(ref)
        return sessionRow({
          key: ref.key,
          title: info?.title,
          current: current?.key === ref.key,
          running: isRunning(ref),
          updatedAt: info?.time?.updated,
          messages: readMessages(ref),
          boundary: info?.revert?.messageID,
          model: info?.model ?? null,
          models: readModels(ref),
          fallbackLimit: fallbackContextLimit,
        })
      })

      return rows
    }

    /** Botão ↓/↑ do card: maior→menor por padrão. */
    const [descending, setDescending] = createSignal(true)
    const order = (): SessionOrder => (descending() ? "desc" : "asc")
    const toggleOrder = () => setDescending((value) => !value)

    const allSessions = createMemo<SessionRow[]>(() => collectSessions())
    /** Lista exibida: no máximo `sessionsMax`, ranqueada por percentual. */
    const sessions = createMemo<SessionRow[]>(() =>
      rankSessions(allSessions(), order(), sessionsMax),
    )
    const sessionTotal = () => allSessions().length
    const currentTone = (): ContextTone | null => {
      const row = allSessions().find((item) => item.current)
      return row && !row.unknown ? row.tone : null
    }

    /* --- ações por sessão: /compact e /handoff ----------------------- */

    const HANDOFF_TIMEOUT_MS = 10 * 60_000
    const [busy, setBusy] = createSignal<Record<string, SessionAction>>({})

    const markBusy = (key: string, action: SessionAction) =>
      setBusy((current) => ({ ...current, [key]: action }))
    const clearBusy = (key: string) =>
      setBusy((current) => {
        const next = { ...current }
        delete next[key]
        return next
      })
    const busyFor = (row: SessionRow): SessionAction | null => busy()[row.key] ?? null

    const delay = (ms: number) => new Promise<void>((resolve) => setTimeout(resolve, ms))

    /** A linha vem da lista; o ref vivo fica na lista/rota. */
    const refFor = (row: SessionRow): SessionRef | undefined => {
      const current = ctx.sessions.current()
      if (current?.key === row.key) return current
      return ctx.sessions.list().find((ref) => ref.key === row.key)
    }

    const directoryFor = (ref: SessionRef): string | undefined => {
      const direct = ref.location?.directory
      if (direct) return direct
      try {
        return ref.server.data.session.get(ref.id)?.location?.directory
      } catch {
        return undefined
      }
    }

    const describe = (cause: unknown): string =>
      cause instanceof Error ? cause.message : String(cause)

    const syncMessages = (ref: SessionRef) =>
      ref.server.data.session.message.sync(ref.id).catch(() => undefined)

    const commandExists = async (ref: SessionRef, name: string): Promise<boolean> => {
      try {
        await ref.server.data.location.command.sync(ref.location)
        const list = ref.server.data.location.command.list(ref.location)
        // Lista ainda não sincronizada: tenta mesmo assim (o servidor decide).
        return list ? list.some((command) => command.name === name) : true
      } catch {
        return true
      }
    }

    /**
     * Espera a mensagem de usuário criada pelo comando. `seen` é capturado
     * ANTES de disparar o comando — senão uma sessão ociosa poderia criar a
     * mensagem antes de começarmos a observar.
     */
    const waitForCommandPrompt = async (ref: SessionRef, seen: ReadonlySet<string>) => {
      const deadline = Date.now() + HANDOFF_TIMEOUT_MS
      while (Date.now() < deadline) {
        await delay(900)
        await syncMessages(ref)
        const messages = readMessages(ref)
        const user = [...messages]
          .reverse()
          .find((message) => message.type === "user" && !seen.has(message.id))
        if (user) return user
      }
      throw new Error("o comando /handoff não iniciou (tempo esgotado)")
    }

    /** Espera o último passo do assistente terminar E a sessão ficar idle. */
    const waitForAssistantDone = async (ref: SessionRef, commandMessageID: string) => {
      const deadline = Date.now() + HANDOFF_TIMEOUT_MS
      while (Date.now() < deadline) {
        await delay(1_200)
        await syncMessages(ref)
        const messages = readMessages(ref)
        const index = messages.findIndex((message) => message.id === commandMessageID)
        if (index < 0) continue

        let finished = false
        for (let cursor = messages.length - 1; cursor > index; cursor--) {
          const message = messages[cursor]
          if (message.type !== "assistant") continue
          if (message.error) throw new Error(message.error.message ?? "o agente falhou")
          finished = message.finish !== undefined || message.time?.completed !== undefined
          break
        }

        if (finished && ref.server.data.session.status(ref.id) !== "running") return
      }
      throw new Error("tempo esgotado aguardando o fim do handoff")
    }

    /** `/compact` na sessão escolhida. */
    const runCompact = (row: SessionRow) => {
      const ref = refFor(row)
      if (!ref || busyFor(row)) return

      markBusy(row.key, "compact")
      const toast = ctx.toast.show({
        title: "Compactando sessão…",
        description: row.title,
        variant: "loading",
        persistent: true,
      })

      void (async () => {
        try {
          const data = ref.server.data
          if (typeof data.session.compact === "function") {
            await data.session.compact({ sessionID: ref.id })
          } else {
            await ref.server.client.session.command({
              sessionID: ref.id,
              name: "compact",
              text: "",
              delivery: "queue",
            })
          }
          toast.dismiss()
          ctx.toast.show({
            title: "Compactação iniciada",
            description: row.title,
            variant: "success",
          })
        } catch (cause) {
          toast.dismiss()
          ctx.toast.show({
            title: "Falha ao compactar",
            description: describe(cause),
            variant: "error",
          })
        } finally {
          clearBusy(row.key)
        }
      })()
    }

    /**
     * `/handoff` na sessão escolhida e, quando o agente termina de escrever o
     * HANDOFF.md, abre uma sessão nova na mesma pasta com o prompt já colado.
     */
    const runHandoff = (row: SessionRow) => {
      const ref = refFor(row)
      if (!ref || busyFor(row)) return

      const directory = directoryFor(ref)
      if (!directory) {
        ctx.toast.show({
          title: "Handoff indisponível",
          description: "Não foi possível descobrir a pasta desta sessão.",
          variant: "error",
        })
        return
      }

      markBusy(row.key, "handoff")
      const toast = ctx.toast.show({
        title: "Gerando handoff…",
        description: `${row.title} — a nova sessão abre quando terminar.`,
        variant: "loading",
        persistent: true,
      })

      void (async () => {
        try {
          if (!(await commandExists(ref, "handoff"))) {
            throw new Error(
              "comando /handoff não encontrado — crie .opencode/commands/handoff.md",
            )
          }

          // Linha de base ANTES do comando: só o que aparecer depois conta.
          await syncMessages(ref)
          const seen = new Set(readMessages(ref).map((message) => message.id))

          await ref.server.client.session.command({
            sessionID: ref.id,
            name: "handoff",
            text: "",
            delivery: "queue",
          })

          const commandMessage = await waitForCommandPrompt(ref, seen)
          await waitForAssistantDone(ref, commandMessage.id)
          await syncMessages(ref)

          const path = findHandoffPath(
            readMessages(ref),
            commandMessage.time?.created ?? 0,
          )
          const prompt = renderHandoffPrompt(handoffPrompt, path)

          // Abre uma sessão nova (draft) na MESMA pasta, com o prompt colado.
          ctx.layout.draft({ server: ref.server.id, directory, prompt })

          toast.dismiss()
          ctx.toast.show({
            title: "Nova sessão aberta",
            description: path
              ? `Prompt aponta para ${path}.`
              : "Prompt de continuação colado no composer.",
            variant: "success",
          })
        } catch (cause) {
          toast.dismiss()
          ctx.toast.show({
            title: "Handoff falhou",
            description: describe(cause),
            variant: "error",
          })
        } finally {
          clearBusy(row.key)
        }
      })()
    }

    primeSessions()
    void refresh(true)
    const timer = setInterval(() => {
      primeSessions()
      void refresh()
    }, pollMs)

    /* --- interação: hover abre, clique fixa, Esc / clique fora fecha --- */

    const show = () => {
      primeSessions()
      setOpen(true)
    }
    const hide = () => {
      if (!pinned()) setOpen(false)
    }
    const toggle = () => {
      primeSessions()
      const next = !pinned()
      setPinned(next)
      setOpen(next)
    }

    const onKeyDown = (event: KeyboardEvent) => {
      if (event.key === "Escape") {
        setPinned(false)
        setOpen(false)
      }
    }

    const onPointerDown = (event: PointerEvent) => {
      if (!pinned()) return
      const root = document.querySelector(".tl-root")
      const target = event.target as Node | null
      if (root && target && !root.contains(target)) {
        setPinned(false)
        setOpen(false)
      }
    }

    document.addEventListener("keydown", onKeyDown)
    document.addEventListener("pointerdown", onPointerDown, true)

    /* --- contribuições na janela ----------------------------------- */

    // CSS calibrado no preview + ajuste de posição vindo das options.
    ctx.add(Style, `${css}\n.tl-root{top:${top}px !important;right:${right}px !important;}`)

    ctx.add(Slot, {
      at: "window.bottom",
      render: () => (
        <Portal>
          <LimitsWidget
            state={state}
            subtitle={subtitle}
            sessions={sessions}
            sessionTotal={sessionTotal}
            order={order}
            onToggleOrder={toggleOrder}
            onCompact={runCompact}
            onHandoff={runHandoff}
            busy={busyFor}
            tone={currentTone}
            open={open}
            pinned={pinned}
            onEnter={show}
            onLeave={hide}
            onTrigger={toggle}
            onRefresh={forceRefresh}
            onOpenConsole={openConsole}
            officialHint={OFFICIAL_HINT}
          />
        </Portal>
      ),
    })

    ctx.add(Command, (): Command => ({
      id: "toggle",
      title: ctx.t("command.toggle"),
      group: ctx.t("command.group"),
      bind: "mod+shift+u",
      featured: true,
      run: () => toggle(),
    }))

    ctx.add(Command, (): Command => ({
      id: "refresh",
      title: ctx.t("command.refresh"),
      group: ctx.t("command.group"),
      run: () => forceRefresh(),
    }))

    const tab: PanelTab = {
      id: "limits",
      get title() {
        return ctx.t("panel.title")
      },
      closable: "compact",
      fallback: true,
    }

    ctx.add(Panel, {
      id: "limits",
      region: "side",
      width: "narrow",
      mobile: {
        get title() {
          return ctx.t("panel.title")
        },
        order: 45,
        kind: "menu",
        icon: "status",
      },
      list: (input) => (input.open.includes("limits") ? [tab] : []),
      render: () => (
        <div class="tl-dock">
          <LimitsCard
            state={state}
            subtitle={subtitle}
            sessions={sessions}
            sessionTotal={sessionTotal}
            order={order}
            onToggleOrder={toggleOrder}
            onCompact={runCompact}
            onHandoff={runHandoff}
            busy={busyFor}
            docked
            onRefresh={forceRefresh}
            onOpenConsole={openConsole}
            officialHint={OFFICIAL_HINT}
          />
        </div>
      ),
    })

    ctx.add(MenuItem, (): MenuItem => {
      const session = ctx.sessions.current()
      const key = `${ctx.id}:limits`
      return {
        menu: "session.panel",
        id: "limits",
        title: ctx.t("menu.open"),
        icon: "status",
        keybind: `${ctx.id}.toggle`,
        opened: !!session && ctx.layout.state(key, session) !== "closed",
        run: () => {
          if (session) ctx.layout.toggle(key, session)
        },
      }
    })

    return () => {
      clearInterval(timer)
      document.removeEventListener("keydown", onKeyDown)
      document.removeEventListener("pointerdown", onPointerDown, true)
    }
  },
})
