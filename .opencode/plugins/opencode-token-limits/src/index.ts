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
