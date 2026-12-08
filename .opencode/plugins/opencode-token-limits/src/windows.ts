/**
 * Janelas de uso, compartilhadas entre a parte server (medição real) e a parte
 * GUI (fallback enquanto o server não responde). Sem dependências de runtime:
 * pode ser empacotada no bundle CJS da GUI sem trazer nada do servidor.
 *
 * O formato espelha o painel "Limits" do plano Go:
 *   - rolling  -> bucket fixo de 5h alinhado ao epoch
 *   - weekly   -> semana civil, reset na próxima segunda-feira 00:00 UTC
 *   - monthly  -> mês civil, reset no dia 1º do mês seguinte 00:00 UTC
 */

export const FIVE_HOURS = 5 * 60 * 60 * 1000
export const WEEK_MS = 7 * 24 * 60 * 60 * 1000

/** Início do bucket rolling de 5h que contém `now`. */
export function rollingStart(now: number): number {
  return Math.floor(now / FIVE_HOURS) * FIVE_HOURS
}

/** Segunda-feira 00:00 UTC da semana de `now`. */
export function weeklyStart(now: number): number {
  const d = new Date(now)
  const daysSinceMonday = (d.getUTCDay() + 6) % 7
  return Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate() - daysSinceMonday)
}

export function nextWeeklyReset(now: number): number {
  return weeklyStart(now) + WEEK_MS
}

/** Dia 1º 00:00 UTC do mês de `now`. */
export function monthlyStart(now: number): number {
  const d = new Date(now)
  return Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), 1)
}

export function nextMonthlyReset(now: number): number {
  const d = new Date(now)
  return Date.UTC(d.getUTCFullYear(), d.getUTCMonth() + 1, 1)
}
