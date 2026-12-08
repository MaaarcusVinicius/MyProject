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
