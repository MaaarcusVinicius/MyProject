# Tarefa: criar e instalar o plugin `opencode-token-limits` no OpenCode Desktop

Você é um agente de código rodando dentro do OpenCode. Crie, compile e instale o
plugin abaixo **exatamente como especificado**. Não simplifique, não troque a
fonte de dados e não "melhore" o design.

## O que o plugin faz

- Reproduz o card **"Limits"** do OpenCode Console (plano Go): título `Limits` +
  `›`, subtítulo "When your Go usage resets" e 3 linhas `Rolling / Weekly /
  Monthly` com `Resets in …`, `% used` e barra verde.
- Fica no **canto superior direito**, **oculto por padrão**. Um ícone de gauge
  fica sempre visível: **hover abre**, **clique fixa**, `Esc`/clique fora
  fecham. Atalho `mod+shift+u`; comando "Toggle Limits panel"; aba dockada na
  *side region* pelo menu `+`.
- Rodapé: `tokens/min` medido localmente + sparkline de 60 s.
- Nota de rodapé: `✓ Renova em 26 dias e 5 horas.` (renovação da assinatura).

## Regras invioláveis (não negociáveis)

1. As 3 linhas vêm **somente** de `client.experimental.usage.limits()` →
   `GET /api/experimental/usage/limits`. **Nunca** calcule percentual a partir de
   tokens locais, tetos fixos ou calendário (isso foi um bug real: mostrava
   `100%/31%/8%` e `18d` enquanto o site mostrava `5%/5%/2%` e `27d`).
2. O rodapé `tokens/min` vem de `session.step.ended` (parte server), somando
   `input + output + reasoning + cache.read + cache.write` numa janela de 60 s.
   **Ignore** `session.usage.updated` (é cumulativo e duplicaria a contagem).
3. A nota de renovação vem de `go.monthly.resetsAt` (já presente na resposta
   oficial). **Não crie method/RPC novo** para isso.
4. Barras sempre verdes (sem cor de "limited"). `tokens/min` mostra `—` quando
   não há amostra — nunca `0` falso.
5. A GUI do Desktop **só** carrega plugins declarados na config **global**
   `opencode.json(c)`.
6. O bundle GUI é um **CJS pré-compilado** pelo preset
   `@opencode/plugin/gui/vite`. Nunca edite `dist/` à mão.
7. Não regrida o visual: `.tl-card` tem `width: 336px; min-height: 310px`
   (calibrado contra o print). Mantenha os prefixos de classe `tl-`.

## Estrutura de arquivos

```text
<PLUGIN_DIR>/
├── package.json
├── vite.config.ts
├── tsconfig.json
├── .gitignore
├── preview.html            (opcional: preview visual)
├── README.md
└── src/
    ├── rpc.ts
    ├── meter.ts
    ├── index.ts
    ├── gui.tsx
    ├── widget.tsx
    └── style.css
```

## Conteúdo dos arquivos

Copie cada bloco para o caminho indicado, **literalmente**.

### `package.json`

````json
{
  "name": "opencode-token-limits",
  "version": "1.0.0",
  "private": true,
  "type": "module",
  "description": "Painel 'Limits' flutuante (estilo Go) com medicao de tokens por minuto para o OpenCode Desktop",
  "exports": {
    ".": "./src/index.ts",
    "./gui-experimental": "./dist/gui-experimental.cjs",
    "./rpc": "./src/rpc.ts"
  },
  "dependencies": {
    "@opencode/plugin": "2.2.7"
  },
  "devDependencies": {
    "@opencode/client": "2.2.7",
    "solid-js": "^1.9.0",
    "typescript": "^5.9.0",
    "vite": "^7.0.0",
    "vite-plugin-solid": "^2.11.0"
  },
  "scripts": {
    "build": "vite build",
    "watch": "vite build --watch",
    "typecheck": "tsc --noEmit"
  }
}
````

### `vite.config.ts`

````ts
import { defineConfig } from "vite"
import { gui } from "@opencode/plugin/gui/vite"

// O preset gera UM arquivo CommonJS em dist/gui-experimental.cjs e mantém
// externos os módulos que o app fornece (solid-js, @opencode/plugin/gui, ...).
export default defineConfig({ plugins: [gui()] })
````

### `tsconfig.json`

````json
{
  "compilerOptions": {
    "target": "ES2022",
    "module": "ESNext",
    "moduleResolution": "Bundler",
    "lib": ["ES2022", "DOM", "DOM.Iterable"],
    "jsx": "preserve",
    "jsxImportSource": "solid-js",
    "strict": true,
    "skipLibCheck": true,
    "noEmit": true,
    "esModuleInterop": true,
    "resolveJsonModule": true,
    "allowImportingTsExtensions": true,
    "types": ["vite/client"]
  },
  "include": ["src", "vite.config.ts"]
}
````

### `.gitignore`

````text
node_modules/
*.log
````

### `src/rpc.ts`

````ts
import { Rpc } from "@opencode/plugin/rpc"

/**
 * Medidor OFICIAL do plano Go (`UsageLimits.Meter`), obtido de
 * `GET /api/experimental/usage/limits` — a MESMA fonte do card "Limits" do
 * Console (opencode.ai/console/.../activity/overview).
 *
 * ATENÇÃO: estes valores NÃO são calculados localmente. A versão anterior
 * derivava percentuais de `session.step.ended` com tetos arbitrários e janelas
 * de calendário, o que divergia do Console (ex.: mensal "18d" vs "27d").
 */
export interface Meter {
  /** 0..100, exatamente como no Console ("5% used"). */
  percent: number
  limited: boolean
  /** Timestamp ms da renovação real da janela (não dia 1º do mês). */
  resetsAt: number
}

export interface Limits {
  rolling: Meter
  weekly: Meter
  monthly: Meter
}

/** Estado do medidor LOCAL de tokens/min (rodapé do card). */
export interface MeterSnapshot {
  /** Soma de tokens registrados nos últimos 60s = tokens/min corrente. */
  tokensPerMinute: number
  tokensLast60s: number
  /** Total acumulado desde que o plugin foi carregado. */
  tokensTotal: number
  /** Maior taxa já observada nesta execução. */
  peakPerMinute: number
  /** 12 buckets de 5s (mais antigo -> mais recente) para o mini-gráfico. */
  spark: number[]
  updatedAt: number
  /** false enquanto nenhum token foi visto (rodapé mostra "—"). */
  started: boolean
}

/**
 * Contrato RPC entre a parte server (mede tokens/min) e a parte GUI.
 * Os limites do plano Go NÃO passam por aqui: a GUI lê diretamente
 * `client.experimental.usage.limits()`.
 */
export const TokenLimits = Rpc.define({
  id: "token-limits",
  methods: {
    snapshot: {
      input: {
        type: "object" as const,
        properties: {},
        additionalProperties: false,
      },
      output: {
        type: "object" as const,
        properties: {
          tokensPerMinute: { type: "number" as const },
          tokensLast60s: { type: "number" as const },
          tokensTotal: { type: "number" as const },
          peakPerMinute: { type: "number" as const },
          spark: { type: "array" as const, items: { type: "number" as const } },
          updatedAt: { type: "number" as const },
          started: { type: "boolean" as const },
        },
        required: [
          "tokensPerMinute",
          "tokensLast60s",
          "tokensTotal",
          "peakPerMinute",
          "spark",
          "updatedAt",
          "started",
        ],
        additionalProperties: false,
      },
    },
  },
  events: {},
})
````

### `src/meter.ts`

````ts
import type { MeterSnapshot } from "./rpc"

/* Type alias (e não interface) para ser aceito pelo tipo `Json` do
   `ctx.storage`: aliases recebem index signature implícita, interfaces não. */
type Sample = {
  t: number
  tokens: number
}

const WINDOW_MS = 60_000
const BUCKETS = 12
const BUCKET_MS = WINDOW_MS / BUCKETS
const MAX_SAMPLES = 20_000

/**
 * Medidor LOCAL de tokens por minuto (rodapé do card).
 *
 * Cada `session.step.ended` carrega um `TokenUsage.Info`; somamos todos os
 * campos (input, output, reasoning, cache.read, cache.write) e guardamos a
 * amostra com o timestamp do evento. A taxa "tokens/min" é literalmente a soma
 * das amostras dos últimos 60 segundos.
 *
 * IMPORTANTE: este medidor **não** alimenta as 3 linhas Rolling/Weekly/Monthly.
 * Elas vêm da API oficial `experimental.usage.limits()` (dólares por modelo,
 * renovação real da assinatura). Calcular percentuais a partir de tokens locais
 * com tetos arbitrários foi justamente o erro que divergia do Console.
 */
export class TokenMeter {
  private samples: Sample[] = []
  private total = 0
  private peak = 0

  /** Restaura o histórico persistido em `ctx.storage` entre reinícios. */
  restore(saved: unknown): void {
    if (!Array.isArray(saved)) return
    for (const item of saved) {
      if (!item || typeof item !== "object") continue
      const raw = item as Record<string, unknown>
      const t = Number(raw.t)
      const tokens = Number(raw.tokens)
      if (!Number.isFinite(t) || t <= 1e12 || !Number.isFinite(tokens) || tokens <= 0) continue
      this.samples.push({ t, tokens })
      this.total += tokens
    }
    this.samples.sort((a, b) => a.t - b.t)
    this.prune(Date.now())
  }

  /** Histórico serializável para `ctx.storage.set`. */
  history(): Sample[] {
    return this.samples.map((sample) => ({ t: sample.t, tokens: sample.tokens }))
  }

  add(tokens: number, at = Date.now()): void {
    if (!Number.isFinite(tokens) || tokens <= 0) return
    const t = Number.isFinite(at) && at > 1e12 ? at : Date.now()
    this.samples.push({ t, tokens })
    this.total += tokens
    this.prune(t)
    const current = this.sum(t)
    if (current > this.peak) this.peak = current
  }

  /** Mantém no máximo ~1 minuto de amostras + limite de segurança. */
  private prune(now: number): void {
    const cutoff = now - WINDOW_MS
    let drop = 0
    while (drop < this.samples.length && this.samples[drop].t < cutoff) drop++
    if (drop > 0) this.samples.splice(0, drop)
    if (this.samples.length > MAX_SAMPLES) {
      this.samples.splice(0, this.samples.length - MAX_SAMPLES)
    }
  }

  private sum(now: number): number {
    let total = 0
    for (const sample of this.samples) {
      if (sample.t >= now - WINDOW_MS && sample.t <= now) total += sample.tokens
    }
    return total
  }

  state(now = Date.now()): MeterSnapshot {
    this.prune(now)
    const spark = Array.from({ length: BUCKETS }, () => 0)
    for (const sample of this.samples) {
      const age = now - sample.t
      if (age < 0 || age >= WINDOW_MS) continue
      const index = BUCKETS - 1 - Math.floor(age / BUCKET_MS)
      if (index >= 0 && index < BUCKETS) spark[index] += sample.tokens
    }
    const tokensLast60s = this.sum(now)
    if (tokensLast60s > this.peak) this.peak = tokensLast60s

    return {
      tokensPerMinute: Math.round(tokensLast60s),
      tokensLast60s: Math.round(tokensLast60s),
      tokensTotal: Math.round(this.total),
      peakPerMinute: Math.round(this.peak),
      spark,
      updatedAt: now,
      started: this.total > 0,
    }
  }
}

/** `TokenUsage.Info`: input + output + reasoning + cache.read + cache.write. */
export function usageTokens(usage: unknown): number {
  if (!usage || typeof usage !== "object") return 0
  const value = usage as Record<string, unknown>
  const number = (input: unknown): number =>
    typeof input === "number" && Number.isFinite(input) ? input : 0
  const cache =
    value.cache && typeof value.cache === "object"
      ? (value.cache as Record<string, unknown>)
      : {}

  return (
    number(value.input) +
    number(value.output) +
    number(value.reasoning) +
    number(cache.read) +
    number(cache.write)
  )
}
````

### `src/index.ts`

````ts
import { Plugin } from "@opencode/plugin"
import { TokenMeter, usageTokens } from "./meter"
import { TokenLimits } from "./rpc"

const SAVE_MS = 15_000

/**
 * Parte server: escuta `session.step.ended` — cada chamada de modelo encerrada
 * carrega `tokens: TokenUsage.Info` — e publica APENAS a taxa de tokens/min
 * via RPC para o rodapé do card.
 *
 * As 3 linhas Rolling/Weekly/Monthly NÃO são calculadas aqui: a GUI lê a API
 * oficial `experimental.usage.limits()`, que é a mesma fonte do Console.
 * A versão anterior calculava percentuais locais com tetos arbitrários e
 * janelas de calendário, divergindo do site (ex.: 100% vs 5%, "18d" vs "27d").
 *
 * `session.usage.updated` é ignorado: é cumulativo e contaria duas vezes.
 * O histórico é persistido em `ctx.storage` para não zerar a cada reinício.
 */
export default Plugin.define({
  id: "token-limits",
  async setup(ctx) {
    const meter = new TokenMeter()

    try {
      meter.restore(await ctx.storage.get("history"))
    } catch {
      // Sem histórico salvo ainda: começa do zero.
    }

    const controller = new AbortController()
    void (async () => {
      try {
        const stream = ctx.event.subscribe({
          types: ["session.step.ended"],
          signal: controller.signal,
        })
        for await (const event of stream) {
          const raw = event as unknown as {
            created?: number
            data?: { tokens?: unknown }
          }
          const at =
            typeof raw.created === "number" && raw.created > 1e12
              ? raw.created
              : Date.now()
          meter.add(usageTokens(raw.data?.tokens), at)
        }
      } catch {
        // O stream é encerrado quando o plugin é descarregado.
      }
    })()

    const persist = () =>
      void ctx.storage.set("history", meter.history()).catch(() => undefined)
    const saver = setInterval(persist, SAVE_MS)

    const registration = await ctx.rpc.register(TokenLimits, {
      snapshot: async () => meter.state(),
    })

    return () => {
      controller.abort()
      clearInterval(saver)
      persist()
      const disposable = registration as unknown as { dispose?: () => Promise<void> }
      if (typeof disposable.dispose === "function") {
        void disposable.dispose().catch(() => undefined)
      }
    }
  },
})
````

### `src/gui.tsx`

````tsx
import { createSignal } from "solid-js"
import { Portal } from "solid-js/web"
import {
  Command,
  MenuItem,
  Panel,
  Plugin,
  Slot,
  Style,
  type PanelTab,
} from "@opencode/plugin/gui"
import css from "./style.css?inline"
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

    void refresh(true)
    const timer = setInterval(() => void refresh(), pollMs)

    /* --- interação: hover abre, clique fixa, Esc / clique fora fecha --- */

    const show = () => setOpen(true)
    const hide = () => {
      if (!pinned()) setOpen(false)
    }
    const toggle = () => {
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
````

### `src/widget.tsx`

````tsx
import { For, Show } from "solid-js"
import type { Limits, Meter, MeterSnapshot } from "./rpc"

export interface WorkspaceInfo {
  id: string
  name?: string
  usageURL: string
}

export interface ViewState {
  /** Limites OFICIAIS do Console (3 linhas do card). */
  limits: Limits | null
  /** Medição LOCAL de tokens/min (rodapé). */
  meter: MeterSnapshot | null
  now: number
  error: string | null
  /** Procedência: qual workspace do Console gerou os números. */
  workspace: WorkspaceInfo | null
  /** Quando os limites oficiais foram lidos com sucesso pela última vez. */
  fetchedAt: number | null
  /** Verdadeiro quando os números não são atuais/confiáveis. */
  stale: boolean
  refreshing: boolean
}

export interface LimitsCardProps {
  state: () => ViewState
  subtitle: () => string
  docked?: boolean
  onRefresh?: () => void
  onOpenConsole?: () => void
  officialHint?: string
}

const ROWS = [
  { key: "rolling", label: "Rolling" },
  { key: "weekly", label: "Weekly" },
  { key: "monthly", label: "Monthly" },
] as const

const DEFAULT_SUBTITLE = "When your Go usage resets"

/** "4h 53m", "3d 10h", "27d 4h" — mesmo formato do Console. */
export function formatReset(resetsAt: number, now: number): string {
  const diff = resetsAt - now
  if (!Number.isFinite(diff) || diff <= 0) return "now"
  const days = Math.floor(diff / 86_400_000)
  const hours = Math.floor((diff % 86_400_000) / 3_600_000)
  const minutes = Math.floor((diff % 3_600_000) / 60_000)
  if (days > 0) return `${days}d ${hours}h`
  if (hours > 0) return `${hours}h ${minutes}m`
  return `${minutes}m`
}

export function formatTokens(value: number): string {
  if (!Number.isFinite(value)) return "0"
  if (value >= 1_000_000) return `${(value / 1_000_000).toFixed(1)}M`
  if (value >= 10_000) return `${(value / 1_000).toFixed(1)}k`
  return Math.round(value).toLocaleString("en-US")
}

function formatAge(ms: number): string {
  if (ms < 1_000) return "agora"
  if (ms < 60_000) return `há ${Math.floor(ms / 1_000)}s`
  if (ms < 3_600_000) return `há ${Math.floor(ms / 60_000)}min`
  return `há ${Math.floor(ms / 3_600_000)}h`
}

function plural(value: number, one: string, many: string): string {
  return `${value} ${value === 1 ? one : many}`
}

/**
 * Nota de rodapé da assinatura, no formato do Console:
 * "Renova em 26 dias e 5 horas."
 *
 * A data vem do MESMO dado já carregado — `go.monthly.resetsAt` —, que é a
 * renovação real da assinatura (ex.: 9/12 → 26 dias). Nenhum method novo é
 * chamado: apenas formatamos o que `experimental.usage.limits()` já retorna.
 */
export function formatRenewal(resetsAt: number, now: number): string {
  const diff = resetsAt - now
  if (!Number.isFinite(diff) || diff <= 0) return "Renovação em processamento."

  const days = Math.floor(diff / 86_400_000)
  const hours = Math.floor((diff % 86_400_000) / 3_600_000)
  const minutes = Math.floor((diff % 3_600_000) / 60_000)

  if (days > 0) {
    const d = plural(days, "dia", "dias")
    return hours > 0
      ? `Renova em ${d} e ${plural(hours, "hora", "horas")}.`
      : `Renova em ${d}.`
  }
  if (hours > 0) {
    return `Renova em ${plural(hours, "hora", "horas")} e ${plural(minutes, "minuto", "minutos")}.`
  }
  return `Renova em ${plural(minutes, "minuto", "minutos")}.`
}

const Check = () => (
  <svg class="tl-renewal-icon" viewBox="0 0 16 16" fill="none" aria-hidden="true">
    <circle cx="8" cy="8" r="6.4" stroke="currentColor" stroke-width="1.3" />
    <path
      d="M5.4 8.2l1.7 1.7 3.5-3.6"
      stroke="currentColor"
      stroke-width="1.3"
      stroke-linecap="round"
      stroke-linejoin="round"
    />
  </svg>
)

const Gauge = () => (
  <svg viewBox="0 0 20 20" fill="none" aria-hidden="true">
    <path
      d="M3.2 14.5a8 8 0 1 1 13.6 0"
      stroke="currentColor"
      stroke-width="1.7"
      stroke-linecap="round"
    />
    <path
      d="M10 10l4-3.2"
      stroke="currentColor"
      stroke-width="1.7"
      stroke-linecap="round"
    />
    <circle cx="10" cy="10" r="1.5" fill="currentColor" />
  </svg>
)

function Sparkline(props: { bars: number[] }) {
  const max = () => Math.max(1, ...props.bars)
  return (
    <div class="tl-spark" aria-hidden="true">
      <For each={props.bars}>
        {(bar) => (
          <span
            class="tl-spark-bar"
            style={{ height: `${Math.max(1, Math.round((bar / max()) * 18))}px` }}
          />
        )}
      </For>
    </div>
  )
}

/**
 * Card idêntico ao Console. As 3 linhas vêm de `experimental.usage.limits()`;
 * o rodapé é a medição local de tokens/min (a parte nova do plugin).
 */
export function LimitsCard(props: LimitsCardProps) {
  const meterFor = (key: (typeof ROWS)[number]["key"]): Meter | undefined =>
    props.state().limits?.[key]

  const tokens = () => {
    const meter = props.state().meter
    // "—" em vez de um zero falso enquanto não houve nenhuma amostra.
    return meter && meter.started ? formatTokens(meter.tokensPerMinute) : "—"
  }

  /** Renovação da assinatura = `monthly.resetsAt` (o mesmo "Renews Dec 9"). */
  const renewal = () => {
    const monthly = props.state().limits?.monthly
    return monthly ? formatRenewal(monthly.resetsAt, props.state().now) : null
  }

  /** Tooltip com a procedência: prova que é o MESMO workspace do site. */
  const provenance = () => {
    const ws = props.state().workspace
    const at = props.state().fetchedAt
    const age = at ? formatAge(Math.max(0, props.state().now - at)) : "sem leitura"
    const source = ws
      ? `${ws.name ?? "Console"} · ${ws.id} · ${age} · ${ws.usageURL}`
      : `Console oficial · ${age}`
    return props.officialHint ? `${props.officialHint}\n${source}` : source
  }

  return (
    <div
      class={props.docked ? "tl-card tl-card--docked" : "tl-card"}
      classList={{ "is-stale": props.state().stale }}
      role="dialog"
      aria-label="Limits"
    >
      <div class="tl-head">
        <span class="tl-title" title={provenance()}>
          Limits
        </span>
        <div class="tl-head-actions">
          <Show when={props.state().stale || props.state().refreshing}>
            <button
              type="button"
              class="tl-chevron tl-refresh"
              title="Recarregar do Console oficial"
              aria-label="Recarregar limites"
              onClick={() => props.onRefresh?.()}
            >
              <span classList={{ "tl-spin": props.state().refreshing }}>↻</span>
            </button>
          </Show>
          <button
            type="button"
            class="tl-chevron"
            title="Abrir Console oficial (mesma fonte dos números)"
            aria-label="Abrir Console oficial"
            onClick={() => props.onOpenConsole?.()}
          >
            ›
          </button>
        </div>
      </div>
      <div class="tl-sub">{props.subtitle()}</div>

      <div class="tl-rows">
        <For each={ROWS}>
          {(row) => {
            const meter = () => meterFor(row.key)
            const percent = () => meter()?.percent ?? 0
            const reset = () =>
              meter() ? formatReset(meter()!.resetsAt, props.state().now) : "—"
            return (
              <div class="tl-row">
                <div class="tl-row-top">
                  <div class="tl-row-left">
                    <span class="tl-row-label">{row.label}</span>
                    <span class="tl-row-reset">Resets in {reset()}</span>
                  </div>
                  <span class="tl-row-pct">{percent()}% used</span>
                </div>
                <div class="tl-bar">
                  {/* Sempre verde: é assim no Console (sem cor inventada). */}
                  <div
                    class="tl-bar-fill"
                    style={{
                      width: `${Math.min(100, Math.max(0, percent()))}%`,
                      "min-width": percent() > 0 ? "4px" : "0",
                    }}
                  />
                </div>
              </div>
            )
          }}
        </For>
      </div>

      <div class="tl-foot">
        <span class="tl-dot" aria-hidden="true" />
        <span class="tl-tpm">{tokens()}</span>
        <span class="tl-tpm-label">tokens/min</span>
        <Show when={props.state().meter?.spark.length}>
          <Sparkline bars={props.state().meter!.spark} />
        </Show>
      </div>

      {/* Nota de rodapé: quando a assinatura Go será revalidada. */}
      <Show when={renewal()}>
        {(text) => (
          <div class="tl-renewal">
            <Check />
            <span>{text()}</span>
          </div>
        )}
      </Show>

      <Show when={props.state().stale}>
        <div class="tl-warn">⚠ Limites possivelmente desatualizados — clique em ↻.</div>
      </Show>
      <Show when={props.state().error}>
        {(message) => <div class="tl-hint">{message()}</div>}
      </Show>
    </div>
  )
}

export interface WidgetProps {
  state: () => ViewState
  subtitle: () => string
  open: () => boolean
  pinned: () => boolean
  onEnter: () => void
  onLeave: () => void
  onTrigger: () => void
  onRefresh: () => void
  onOpenConsole: () => void
  officialHint: string
}

/** Ícone + card flutuante, ancorados no canto superior direito. */
export function LimitsWidget(props: WidgetProps) {
  return (
    <div class="tl-root" onMouseEnter={props.onEnter} onMouseLeave={props.onLeave}>
      <button
        type="button"
        class="tl-trigger"
        data-active={props.open() ? "true" : "false"}
        aria-label="Limits: clique para fixar, passe o mouse para abrir"
        aria-expanded={props.open()}
        title="Limits — clique para fixar"
        onClick={props.onTrigger}
      >
        <Gauge />
      </button>

      <Show when={props.open()}>
        <LimitsCard
          state={props.state}
          subtitle={props.subtitle}
          onRefresh={props.onRefresh}
          onOpenConsole={props.onOpenConsole}
          officialHint={props.officialHint}
        />
      </Show>
    </div>
  )
}

export { DEFAULT_SUBTITLE }
````

### `src/style.css`

````css
/* ------------------------------------------------------------------
   opencode-token-limits
   Reprodução do card "Limits" do print + rodapé de tokens/min.
   Tudo prefixado com `tl-` para não vazar estilos no app.

   Medidas calibradas pelo print de referência (card ~336x301, padding 20,
   três linhas com pitch ~48px e área vazia antes do rodapé).
   ------------------------------------------------------------------ */

.tl-root {
  position: fixed;
  top: 52px;
  right: 16px;
  z-index: 2147483000;
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  gap: 8px;
  width: max-content;
  font-family: ui-sans-serif, system-ui, -apple-system, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
  -webkit-font-smoothing: antialiased;
}

.tl-root *,
.tl-root *::before,
.tl-root *::after {
  box-sizing: border-box;
}

/* --- ícone (sempre visível; o card fica oculto por padrão) -------- */

.tl-trigger {
  width: 30px;
  height: 30px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  padding: 0;
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 9px;
  background: #1b1b1b;
  color: #e9e9e9;
  cursor: pointer;
  box-shadow: 0 2px 10px rgba(0, 0, 0, 0.45);
  transition: background 0.15s ease, border-color 0.15s ease, transform 0.15s ease;
}

.tl-trigger:hover,
.tl-trigger[data-active="true"] {
  background: #242424;
  border-color: rgba(255, 255, 255, 0.22);
}

.tl-trigger:focus-visible {
  outline: 2px solid #4ac98b;
  outline-offset: 2px;
}

.tl-trigger svg {
  width: 16px;
  height: 16px;
  display: block;
}

/* --- card --------------------------------------------------------- */

.tl-card {
  width: 336px;
  min-height: 310px;
  padding: 20px 20px 18px;
  display: flex;
  flex-direction: column;
  border: 1px solid #303030;
  border-radius: 12px;
  background: #1c1c1c;
  box-shadow: 0 18px 45px rgba(0, 0, 0, 0.55), 0 2px 8px rgba(0, 0, 0, 0.35);
  color: #ededed;
  transform-origin: top right;
  animation: tl-in 0.16s ease-out;
}

@keyframes tl-in {
  from {
    opacity: 0;
    transform: translateY(-6px) scale(0.985);
  }
  to {
    opacity: 1;
    transform: none;
  }
}

@media (prefers-reduced-motion: reduce) {
  .tl-card {
    animation: none;
  }
  .tl-bar-fill,
  .tl-trigger {
    transition: none;
  }
}

.tl-card--docked {
  width: 100%;
  min-height: 0;
  box-shadow: none;
  animation: none;
}

.tl-dock {
  padding: 12px;
}

.tl-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  line-height: 20px;
}

.tl-title {
  font-size: 16px;
  font-weight: 600;
  letter-spacing: 0.1px;
  color: #f5f5f5;
}

.tl-chevron {
  font-size: 18px;
  line-height: 1;
  color: #8a8a8a;
}

.tl-sub {
  margin-top: 4px;
  font-size: 13px;
  line-height: 18px;
  color: #8d8d8d;
}

.tl-rows {
  margin-top: 26px;
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.tl-row {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.tl-row-top {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  gap: 8px;
  line-height: 18px;
}

.tl-row-left {
  display: flex;
  align-items: baseline;
  gap: 8px;
  min-width: 0;
}

.tl-row-label {
  font-size: 14px;
  font-weight: 600;
  color: #f0f0f0;
}

.tl-row-reset {
  font-size: 12px;
  color: #8d8d8d;
  white-space: nowrap;
}

.tl-row-pct {
  font-size: 13.5px;
  font-weight: 600;
  color: #f0f0f0;
  white-space: nowrap;
  font-variant-numeric: tabular-nums;
}

.tl-bar {
  height: 6px;
  border-radius: 999px;
  background: #3a3a3a;
  overflow: hidden;
}

.tl-bar-fill {
  height: 100%;
  border-radius: 999px;
  background: #4ac98b;
  transition: width 0.35s ease;
}

/* --- rodapé: tokens por minuto ------------------------------------ */

.tl-foot {
  margin-top: auto;
  padding-top: 12px;
  border-top: 1px solid #2c2c2c;
  display: flex;
  align-items: center;
  gap: 8px;
}

.tl-dot {
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: #4ac98b;
  flex: none;
}

.tl-tpm {
  font-size: 13px;
  font-weight: 700;
  color: #f0f0f0;
  font-variant-numeric: tabular-nums;
}

.tl-tpm-label {
  font-size: 11px;
  color: #8d8d8d;
}

.tl-spark {
  margin-left: auto;
  display: flex;
  align-items: flex-end;
  gap: 2px;
  height: 18px;
}

.tl-spark-bar {
  width: 3px;
  min-height: 1px;
  border-radius: 1px;
  background: #4ac98b;
  opacity: 0.7;
}

/* --- procedência / atualização (acrescido na correção da fonte) ---- */

.tl-head-actions {
  display: flex;
  align-items: center;
  gap: 6px;
}

/* O "›" do print agora abre o Console oficial; o "↻" força a releitura. */
button.tl-chevron {
  padding: 0;
  border: 0;
  background: transparent;
  cursor: pointer;
  font-family: inherit;
}

button.tl-chevron:hover {
  color: #f0f0f0;
}

button.tl-chevron:focus-visible {
  outline: 2px solid #4ac98b;
  outline-offset: 2px;
}

.tl-refresh {
  font-size: 14px;
}

.tl-spin {
  display: inline-block;
  animation: tl-rotate 0.9s linear infinite;
}

@keyframes tl-rotate {
  to {
    transform: rotate(360deg);
  }
}

@media (prefers-reduced-motion: reduce) {
  .tl-spin {
    animation: none;
  }
}

.tl-warn,
.tl-hint {
  margin-top: 8px;
  font-size: 10.5px;
  line-height: 1.4;
}

.tl-warn {
  color: #e5a54b;
}

.tl-hint {
  color: #6f6f6f;
}

.tl-card.is-stale .tl-row-pct {
  color: #e5a54b;
}

/* --- nota de rodapé: renovação da assinatura ----------------------- */

.tl-renewal {
  margin-top: 10px;
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 11px;
  line-height: 1.4;
  color: #4ac98b;
  font-variant-numeric: tabular-nums;
}

.tl-renewal-icon {
  width: 13px;
  height: 13px;
  flex: none;
  color: #4ac98b;
}
````

### `preview.html`

````html
<!doctype html>
<html lang="pt-BR">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Limits — preview visual</title>
    <!-- Mesma folha de estilo usada pelo plugin: uma única fonte de verdade. -->
    <link rel="stylesheet" href="./src/style.css" />
    <style>
      html,
      body {
        margin: 0;
        min-height: 100%;
        background: #171717;
      }
      body {
        min-height: 100vh;
      }
      .pv-note {
        position: fixed;
        left: 24px;
        bottom: 24px;
        max-width: 320px;
        color: #6f6f6f;
        font: 12px/1.6 ui-sans-serif, system-ui, "Segoe UI", sans-serif;
      }
      .pv-note strong {
        color: #b9b9b9;
        font-weight: 600;
      }
    </style>
  </head>
  <body>
    <!--
      Réplica exata da marcação gerada por src/widget.tsx.
      No plugin o card começa OCULTO (open = false). Aqui ele abre por padrão
      apenas para você comparar lado a lado com o print enviado.
    -->
    <div class="tl-root" id="tlRoot">
      <button
        type="button"
        class="tl-trigger"
        id="tlTrigger"
        data-active="true"
        aria-label="Limits: clique para fixar, passe o mouse para abrir"
        aria-expanded="true"
        title="Limits — clique para fixar"
      >
        <svg viewBox="0 0 20 20" fill="none" aria-hidden="true">
          <path d="M3.2 14.5a8 8 0 1 1 13.6 0" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" />
          <path d="M10 10l4-3.2" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" />
          <circle cx="10" cy="10" r="1.5" fill="currentColor" />
        </svg>
      </button>

      <div class="tl-card" id="tlCard" role="dialog" aria-label="Limits">
        <div class="tl-head">
          <span class="tl-title" title="Fonte oficial: /api/experimental/usage/limits (OpenCode Console)">Limits</span>
          <div class="tl-head-actions">
            <button type="button" class="tl-chevron tl-refresh" title="Recarregar do Console" aria-label="Recarregar limites">↻</button>
            <button type="button" class="tl-chevron" title="Abrir Console oficial" aria-label="Abrir Console oficial">›</button>
          </div>
        </div>
        <div class="tl-sub">When your Go usage resets</div>

        <div class="tl-rows">
          <div class="tl-row">
            <div class="tl-row-top">
              <div class="tl-row-left">
                <span class="tl-row-label">Rolling</span>
                <span class="tl-row-reset">Resets in 4h 53m</span>
              </div>
              <span class="tl-row-pct">0% used</span>
            </div>
            <div class="tl-bar"><div class="tl-bar-fill" style="width: 0%"></div></div>
          </div>

          <div class="tl-row">
            <div class="tl-row-top">
              <div class="tl-row-left">
                <span class="tl-row-label">Weekly</span>
                <span class="tl-row-reset">Resets in 3d 10h</span>
              </div>
              <span class="tl-row-pct">3% used</span>
            </div>
            <div class="tl-bar">
              <div class="tl-bar-fill" style="width: 3%; min-width: 4px"></div>
            </div>
          </div>

          <div class="tl-row">
            <div class="tl-row-top">
              <div class="tl-row-left">
                <span class="tl-row-label">Monthly</span>
                <span class="tl-row-reset">Resets in 27d 4h</span>
              </div>
              <span class="tl-row-pct">1% used</span>
            </div>
            <div class="tl-bar">
              <div class="tl-bar-fill" style="width: 1%; min-width: 4px"></div>
            </div>
          </div>
        </div>

        <div class="tl-foot">
          <span class="tl-dot" aria-hidden="true"></span>
          <span class="tl-tpm" id="tlTpm">1.2k</span>
          <span class="tl-tpm-label">tokens/min</span>
          <div class="tl-spark" id="tlSpark" aria-hidden="true"></div>
        </div>

        <div class="tl-renewal">
          <svg class="tl-renewal-icon" viewBox="0 0 16 16" fill="none" aria-hidden="true">
            <circle cx="8" cy="8" r="6.4" stroke="currentColor" stroke-width="1.3" />
            <path d="M5.4 8.2l1.7 1.7 3.5-3.6" stroke="currentColor" stroke-width="1.3" stroke-linecap="round" stroke-linejoin="round" />
          </svg>
          <span>Renova em 26 dias e 5 horas.</span>
        </div>
      </div>
    </div>

    <div class="pv-note">
      <strong>Preview visual</strong> — comparação com o print.<br />
      No plugin o card nasce <strong>oculto</strong>: passe o mouse no ícone para
      abrir, clique para fixar, <kbd>Esc</kbd> ou clique fora para fechar. Aqui ele
      já está aberto/fixado para facilitar a comparação.<br />
      Abra <code>?state=hidden</code> para ver o estado inicial real (só o ícone).<br />
      <strong>Dados:</strong> as 3 linhas vêm de
      <code>/api/experimental/usage/limits</code> (a mesma fonte do Console);
      o rodapé <code>tokens/min</code> é medido localmente.
    </div>

    <script>
      (() => {
        const root = document.getElementById("tlRoot")
        const trigger = document.getElementById("tlTrigger")
        const card = document.getElementById("tlCard")
        const tpm = document.getElementById("tlTpm")
        const spark = document.getElementById("tlSpark")

        // Preview: aberto e fixado por padrão para comparar com o print.
        // Use ?state=hidden para ver exatamente o estado inicial do plugin.
        const hidden = new URLSearchParams(location.search).get("state") === "hidden"
        let open = !hidden
        let pinned = !hidden

        const render = () => {
          card.style.display = open ? "" : "none"
          trigger.dataset.active = String(open)
          trigger.setAttribute("aria-expanded", String(open))
        }

        root.addEventListener("mouseenter", () => {
          open = true
          render()
        })
        root.addEventListener("mouseleave", () => {
          if (!pinned) open = false
          render()
        })
        trigger.addEventListener("click", () => {
          pinned = !pinned
          open = pinned
          render()
        })
        document.addEventListener("keydown", (event) => {
          if (event.key === "Escape") {
            pinned = false
            open = false
            render()
          }
        })
        document.addEventListener("pointerdown", (event) => {
          if (pinned && !root.contains(event.target)) {
            pinned = false
            open = false
            render()
          }
        })

        // Rodapé "vivo" só para demonstrar o tokens/min (dados mockados).
        const bars = [4, 7, 3, 9, 6, 12, 8, 5, 11, 7, 9, 6]
        const paintSpark = () => {
          const max = Math.max(1, ...bars)
          spark.innerHTML = bars
            .map((bar) => `<span class="tl-spark-bar" style="height:${Math.max(1, Math.round((bar / max) * 18))}px"></span>`)
            .join("")
        }
        let rate = 1240
        setInterval(() => {
          rate = Math.max(0, rate + Math.round((Math.random() - 0.45) * 320))
          tpm.textContent = rate >= 1000 ? `${(rate / 1000).toFixed(1)}k` : String(rate)
          bars.shift()
          bars.push(Math.max(1, Math.round(rate / 120)))
          paintSpark()
        }, 1000)

        paintSpark()
        render()
      })()
    </script>
  </body>
</html>
````

### `README.md`

````md
# opencode-token-limits

Plugin customizado para o **OpenCode Desktop** que reproduz a tela **"Limits"**
do print enviado e acrescenta um medidor de **tokens por minuto**.

- **Tela:** card escuro idêntico ao print (`Limits` + `›`, subtítulo, 3 linhas
  `Rolling / Weekly / Monthly` com barras e `% used`) e um rodapé com
  `tokens/min` + mini-gráfico dos últimos 60 s.
- **Posição:** canto superior direito, sobre a barra lateral direita. Também
  disponível como aba dockada na *side region* (barra lateral direita).
- **Estado:** **oculto por padrão**. Um ícone de gauge fica sempre visível;
  **passar o mouse** abre (peek) e **clicar** fixa o card aberto.
  `Esc` ou clique fora fecham. Atalho `mod+shift+u` e comando `Limits` na
  paleta / menu `+` do painel lateral.

---

## 1. Ver o visual sem instalar nada

Abra [`preview.html`](./preview.html) no navegador (duplo clique). Ele usa a
**mesma** `src/style.css` do plugin e a mesma marcação de `src/widget.tsx`, com
valores idênticos aos do print. Lá o card já vem aberto/fixado para comparação;
no plugin ele nasce oculto.

> O preview tem dados mockados. No plugin, as 3 linhas vêm da **API oficial**
> (`/api/experimental/usage/limits`) e o rodapé `tokens/min` das sessões locais.

---

## 2. Onde está instalado

| Cópia | Caminho | Função |
| --- | --- | --- |
| Fonte (repositório) | `C:\MyProjeto\.opencode\plugins\opencode-token-limits` | código-fonte + build |
| Cópia carregada | `%USERPROFILE%\.config\opencode\plugins\opencode-token-limits` | a GUI do Desktop lê **somente** plugins declarados na config global |

Registro já existente em `%USERPROFILE%\.config\opencode\opencode.jsonc`:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "plugins": [
    {
      "package": "./plugins/opencode-token-limits",
      "options": { "top": 52, "right": 16, "pollMs": 1000 }
    }
  ]
}
```

**Importante:** depois de editar a fonte, recompile e copie `src/`, `dist/`,
`package.json`, `vite.config.ts` e `tsconfig.json` para a cópia global — sem
isso o Desktop continua usando o bundle antigo.

---

## 3. Build

```powershell
cd C:\MyProjeto\.opencode\plugins\opencode-token-limits
npm install
npm run typecheck
npm run build        # gera dist/gui-experimental.cjs
npm run watch        # opcional: recompila a cada alteração
```

O preset `@opencode/plugin/gui/vite` gera **um único arquivo CommonJS** e mantém
externos os módulos que o app fornece (`solid-js`, `@opencode/plugin/gui`, …).
Cada rebuild recarrega a GUI em todas as janelas; não é preciso reiniciar o
OpenCode.

Sincronizar com a cópia global (PowerShell):

```powershell
$src = "C:\MyProjeto\.opencode\plugins\opencode-token-limits"
$dst = "$env:USERPROFILE\.config\opencode\plugins\opencode-token-limits"
Copy-Item "$src\src\*" "$dst\src\" -Force -Recurse
Copy-Item "$src\dist\gui-experimental.cjs" "$dst\dist\" -Force
Copy-Item "$src\package.json","$src\vite.config.ts","$src\tsconfig.json","$src\preview.html","$src\README.md" "$dst\" -Force
```

---

## 4. Opções (`options` no `opencode.jsonc`)

| Opção | Padrão | Descrição |
| --- | --- | --- |
| `top` | `52` | Distância do topo, em px, do ícone/card flutuante |
| `right` | `16` | Distância da direita, em px |
| `pollMs` | `1000` | Intervalo de atualização do card (mín. 250) |
| `subtitle` | `"When your Go usage resets"` | Texto abaixo do título |
| `limitsTtlMs` | `10000` | Intervalo de releitura da API oficial (mín. 1000) |
| `workspace` | — | Opcional: `org_...` esperado; alerta se o Console devolver outro |

### Fonte dos números (corrigido)

As 3 linhas **não são calculadas localmente**. A GUI chama
`client.experimental.usage.limits()` → `GET /api/experimental/usage/limits`,
que é a **mesma fonte do card "Limits" do Console** e retorna:

```json
{
  "workspace": { "id": "org_01M70…", "name": "Personal", "usageURL": "https://opencode.ai/console/…/activity/overview" },
  "go": {
    "rolling": { "percent": 5, "limited": false, "resetsAt": 1794509550000 },
    "weekly":  { "percent": 5, "limited": false, "resetsAt": 1794787200000 },
    "monthly": { "percent": 2, "limited": false, "resetsAt": 1796842328000 }
  }
}
```

`percent` e `resetsAt` são usados **diretamente**. A renovação é a data real da
assinatura (ex.: 9/12 → "27d 4h"), não o dia 1º do mês civil.

No rodapé, uma nota mostra **quando a assinatura será revalidada**, no formato
do Console: `✓ Renova em 26 dias e 5 horas.` Ela é derivada do **mesmo**
`go.monthly.resetsAt` já carregado — nenhum method/RPC extra é chamado. Texto em
pt-BR com plural correto (dia/dias, hora/horas, minuto/minutos).

Regras oficiais do plano Go (`/docs/console/go/#usage-limits`): limites são
**valores mensais em dólares por modelo**; a janela de 5 h equivale a 20% do
limite mensal, a semanal a 50% e a mensal a 100%. O `›` do cabeçalho abre o
Console oficial; o `↻` (visível quando o dado está desatualizado) força a
releitura. O tooltip do título mostra workspace + idade do dado.

> **Erro corrigido:** uma refatoração anterior havia trocado essa API por um
> cálculo local (`DEFAULT_CAPS` 5M/25M/100M + semana/mês civis), produzindo
> `100% / 31% / 8%` e `18d 9h` enquanto o site mostrava `5% / 5% / 2%` e
> `27d 4h`. O cálculo local foi removido; `src/windows.ts` ficou apenas como
> referência histórica e não é mais usado.

---

## 5. Arquitetura

```
FONTE OFICIAL (3 linhas do card)
GET /api/experimental/usage/limits ── client.experimental.usage.limits()
        │  go.rolling / go.weekly / go.monthly → percent + resetsAt
        ▼
src/gui.tsx ───────────────────────────────┐
                                           │
MEDIÇÃO LOCAL (rodapé tokens/min)          │
session.step.ended                         │
        │  data.tokens = TokenUsage.Info    │
        ▼                                  │
src/index.ts ── TokenMeter ── ctx.storage  │
        │         • soma dos últimos 60 s   │
        │         • 12 buckets de 5 s       │
        ▼                                  ▼
src/rpc.ts ── RPC "token-limits.snapshot" ──► src/widget.tsx ── src/style.css
                                           │
                                           ├─ Slot "window.bottom" + Portal → card flutuante
                                           ├─ Panel "side"                 → versão dockada
                                           ├─ Command / MenuItem
                                           └─ Style (CSS isolado, prefixo tl-)
```

**Duas fontes, sem mistura:** as 3 linhas são 100% oficiais; o rodapé é 100%
local. `session.usage.updated` é ignorado porque traz totais cumulativos e
causaria duplicidade. `TokenUsage.Info` é somado inteiro:
`input + output + reasoning + cache.read + cache.write`.

Se a leitura oficial falhar, o card **não inventa números**: mostra `—`, marca
os valores existentes como desatualizados (âmbar), exibe o erro e oferece `↻`
para recarregar. `src/windows.ts` (janelas de calendário) não é mais usado —
ficou apenas como referência histórica do erro corrigido.

---

## 6. Limitações conhecidas

- A API de plugins GUI do OpenCode é **experimental** (`./gui-experimental`) e
  pode mudar entre versões; o plugin foi escrito contra `@opencode/plugin` 2.2.7.
- Funciona no **Desktop / web**, não no TUI (não há hover nem sidebar no terminal).
- Os `% used` e os `Resets in` vêm da **API oficial**; o servidor local pode
  devolver um snapshot cacheado do Console — por isso o card mostra a idade do
  dado e permite recarregar (`↻`) ou abrir o Console (`›`).
- O histórico do medidor de tokens/min é guardado por `ctx.storage`; ao trocar
  de servidor, aquele medidor começa do zero (o rodapé mostra `—`).
- `pollMs` atualiza o rodapé a cada 1 s; `limitsTtlMs` (10 s) evita abusar do
  proxy remoto do Console.
````

## Build

```sh
cd <PLUGIN_DIR>
npm install
npm run typecheck
npm run build
```

`npm run build` deve gerar `dist/gui-experimental.cjs`. O preset mantém
externos `solid-js`, `solid-js/web`, `solid-js/store`, `@opencode/plugin/gui` e
`@opencode/plugin/rpc`; qualquer outro `solid-js/*` falha o build.

## Instalação (global, todos os projetos)

Use `<CONFIG_DIR>/plugins/opencode-token-limits` como `<PLUGIN_DIR>` e **crie os
arquivos diretamente lá** (não é preciso copiar depois).

1. Destino:
   - Windows: `%USERPROFILE%\.config\opencode\plugins\opencode-token-limits`
   - macOS/Linux: `~/.config/opencode/plugins/opencode-token-limits`
2. Garanta em `<CONFIG_DIR>/opencode.jsonc`:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "plugins": [
    {
      "package": "./plugins/opencode-token-limits",
      "options": {
        "top": 52,
        "right": 16,
        "pollMs": 1000,
        "limitsTtlMs": 10000
      }
    }
  ]
}
```

> Se preferir manter o fonte em outro lugar, use um caminho absoluto
> (`file:///...` ou `./...` relativo ao `opencode.jsonc`). A GUI **não** carrega
> plugin que esteja apenas em `.opencode/` do projeto.

## Verificação

```sh
opencode api get /api/plugin
opencode api get "/api/plugin/gui?id=token-limits"
opencode api post /api/rpc/token-limits/snapshot -d '{"input":{}}'
opencode api get /api/experimental/usage/limits
```

Esperado:

- `/api/plugin` lista `token-limits` com `server`, `rpc` e `gui` ativos;
- `/api/plugin/gui` devolve um bundle CJS contendo `experimental` (e **não**
  `DEFAULT_CAPS`);
- o RPC retorna `tokensPerMinute`, `spark` e `started`;
- `/api/experimental/usage/limits` retorna `go.rolling/weekly/monthly` com
  `percent` e `resetsAt`.

## Pegadinhas já resolvidas (não repita)

- `Rpc.define` exige `input` **e** `output` em cada method; use
  `type: "object" as const` para satisfazer `JsonSchema`/`PortableDefinition`.
- `Command` do GUI SDK 2.2.7 **não** tem campo `palette`.
- Solid `style={{ … }}` usa **kebab-case** (`"min-width"`, `"background-color"`).
- `opencode plugin list` lista apenas plugins de pacote npm; para plugins locais
  confira `/api/plugin`.
- Se a leitura oficial falhar, mostre aviso + botão `↻` e marque o dado como
  desatualizado. **Nunca** exiba número velho silenciosamente.
- O rebuild da GUI recarrega as janelas, mas **não** reinicia a parte server;
  altere uma `option` na config (ou reinicie o serviço) para recarregá-la.

## Critérios de aceite

- [ ] Card abre por hover e fixa por clique; fecha com `Esc`/clique fora.
- [ ] `% used` e `Resets in …` idênticos ao Console (mesmo `percent`/`resetsAt`).
- [ ] `tokens/min` sobe durante uma sessão e mostra `—` sem amostras.
- [ ] Nota `Renova em X dias e Y horas.` presente e correta.
- [ ] `npm run typecheck` e `npm run build` limpos.
- [ ] O `›` abre o Console oficial; o tooltip mostra workspace + idade do dado.
