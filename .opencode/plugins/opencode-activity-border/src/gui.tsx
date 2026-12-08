import { createEffect, createRoot, createSignal } from "solid-js"
import { Portal } from "solid-js/web"
import { Command, Plugin, Slot, Style, type SessionRef } from "@opencode/plugin/gui"
import css from "./style.css?inline"
import { ActivityFrame } from "./frame"
import {
  DEFAULT_TOOL_TOKENS,
  runningComputerTool,
  toolTokens,
  type MessageLike,
} from "./computer"

const DEFAULT_WIDTH = 3
const DEFAULT_SPEED = 4.5
const DEFAULT_LINGER_MS = 700
const DEFAULT_COLOR = "#2f7bff"
/** Rede de segurança: relê as ferramentas a cada 500 ms. */
const POLL_MS = 500

const clamp = (value: number, min: number, max: number) =>
  Math.min(max, Math.max(min, value))

const readNumber = (value: unknown, fallback: number, min: number, max: number) =>
  typeof value === "number" && Number.isFinite(value) ? clamp(value, min, max) : fallback

const readColor = (value: unknown) => {
  if (typeof value !== "string") return DEFAULT_COLOR
  const color = value.trim()
  return /^#([0-9a-f]{3}|[0-9a-f]{6})$/i.test(color) ? color : DEFAULT_COLOR
}

/** `tools` nas options substitui a lista padrão; vazio mantém a padrão. */
const readTokens = (value: unknown): ReadonlySet<string> => {
  const list =
    Array.isArray(value) && value.length > 0
      ? value.filter((item): item is string => typeof item === "string" && item.trim().length > 0)
      : []
  const source = list.length > 0 ? list : DEFAULT_TOOL_TOKENS
  return new Set(source.flatMap((item) => toolTokens(item)))
}

/**
 * Borda azul com degradê até a transparência enquanto o agente ATIVO está
 * usando o computador: navegador, comandos/terminal, automação de tela, apps.
 *
 * Regra: só acende com uma ferramenta de computador em execução no passo mais
 * recente do assistente da sessão roteada. Pensar, responder texto ou editar
 * arquivos não acende.
 */
export default Plugin.define({
  i18n: {
    en: {
      "command.toggle": "Toggle activity border",
      "command.group": "Appearance",
    },
    "pt-BR": {
      "command.toggle": "Ligar/desligar borda de atividade",
      "command.group": "Aparência",
    },
  },

  setup(ctx) {
    const options = (ctx.options ?? {}) as Record<string, unknown>

    /** Espessura do anel, em px. Pedido original: 2 a 4 px. */
    const width = readNumber(options.width, DEFAULT_WIDTH, 1, 8)
    /** Duração de uma volta do degradê. */
    const speed = readNumber(options.speed, DEFAULT_SPEED, 0.5, 60)
    /** Quanto tempo a borda continua visível depois que a ferramenta termina. */
    const lingerMs = readNumber(options.lingerMs, DEFAULT_LINGER_MS, 0, 10_000)
    const color = readColor(options.color)
    /** "current" = só a sessão roteada (padrão); "any" = qualquer sessão da janela. */
    const scope = options.scope === "any" ? "any" : "current"
    /** Tokens de nome de ferramenta que contam como "usar o computador". */
    const tokens = readTokens(options.tools)

    const [enabled, setEnabled] = createSignal(options.enabled !== false)
    const [visible, setVisible] = createSignal(false)

    /**
     * Sessões relevantes para esta janela. A montada entra mesmo antes de
     * aparecer em `sessions.list()`.
     */
    const refs = (): SessionRef[] => {
      const current = ctx.sessions.current()
      if (scope === "current") return current ? [current] : []

      const byKey = new Map<string, SessionRef>()
      for (const ref of ctx.sessions.list()) byKey.set(ref.key, ref)
      if (current) byKey.set(current.key, current)
      return [...byKey.values()]
    }

    const readMessages = (ref: SessionRef, id: string): MessageLike[] => {
      try {
        return ref.server.data.session.message.list(id) as unknown as MessageLike[]
      } catch {
        return []
      }
    }

    /** A sessão e seus descendentes (subagentes) no mesmo servidor. */
    const family = (ref: SessionRef): string[] => {
      try {
        const ids = ref.server.data.session.family(ref.id)
        return Array.isArray(ids) && ids.length > 0 ? ids : [ref.id]
      } catch {
        return [ref.id]
      }
    }

    /** Nome da ferramenta de computador rodando agora, se houver. */
    const computerTool = (): string | undefined => {
      for (const ref of refs()) {
        for (const id of family(ref)) {
          const name = runningComputerTool(readMessages(ref, id), tokens)
          if (name) return name
        }
      }
      return undefined
    }

    let timer: ReturnType<typeof setTimeout> | undefined

    /** Acende/apaga conforme o estado atual, respeitando o `lingerMs`. */
    const sync = () => {
      const busy = computerTool() !== undefined

      if (timer !== undefined) {
        clearTimeout(timer)
        timer = undefined
      }

      if (busy) {
        setVisible(true)
        return
      }

      timer = setTimeout(() => {
        timer = undefined
        setVisible(false)
      }, lingerMs)
    }

    /**
     * Mantém o efeito (e o timer) dentro de um root reativo do plugin.
     * O `createEffect` cobre as atualizações reativas da transcrição; o
     * intervalo é uma rede de segurança barata caso a leitura não notifique.
     */
    const dispose = createRoot((dispose) => {
      createEffect(() => sync())
      const poll = setInterval(sync, POLL_MS)

      return () => {
        clearInterval(poll)
        dispose()
      }
    })

    ctx.add(Style, css)

    ctx.add(Slot, {
      at: "window.bottom",
      render: () => (
        <Portal>
          <ActivityFrame
            active={visible()}
            enabled={enabled()}
            width={width}
            speed={speed}
            color={color}
          />
        </Portal>
      ),
    })

    ctx.add(Command, (): Command => ({
      id: "toggle",
      title: ctx.t("command.toggle"),
      group: ctx.t("command.group"),
      bind: "mod+shift+b",
      featured: true,
      run: () => {
        setEnabled((value) => !value)
      },
    }))

    return () => {
      dispose()
      if (timer !== undefined) clearTimeout(timer)
    }
  },
})
