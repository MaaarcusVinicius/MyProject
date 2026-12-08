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
