import { For, Show } from "solid-js"
import type { ContextTone, SessionAction, SessionOrder, SessionRow } from "./context"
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
  /** Contexto das sessões exibidas (já ranqueadas e limitadas), ao vivo. */
  sessions: () => SessionRow[]
  /** Total de sessões medidas (pode ser maior que as exibidas). */
  sessionTotal: () => number
  order: () => SessionOrder
  onToggleOrder: () => void
  /** `/compact` na sessão da linha. */
  onCompact: (row: SessionRow) => void
  /** `/handoff` na sessão da linha + nova sessão com o prompt colado. */
  onHandoff: (row: SessionRow) => void
  /** Ação em andamento naquela sessão (desabilita os dois botões). */
  busy: (row: SessionRow) => SessionAction | null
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

/** "Comprimir": setas convergindo para o centro. */
const CompactIcon = () => (
  <svg viewBox="0 0 16 16" fill="none" aria-hidden="true">
    <path
      d="M1.5 8h4.3M14.5 8h-4.3M2.5 4.9 5.7 8 2.5 11.1M13.5 4.9 10.3 8l3.2 3.1"
      stroke="currentColor"
      stroke-width="1.25"
      stroke-linecap="round"
      stroke-linejoin="round"
    />
  </svg>
)

/** "Handoff": sair da caixa atual para uma nova à direita. */
const HandoffIcon = () => (
  <svg viewBox="0 0 16 16" fill="none" aria-hidden="true">
    <path
      d="M9.2 2.5h4.3v11H9.2"
      stroke="currentColor"
      stroke-width="1.25"
      stroke-linecap="round"
      stroke-linejoin="round"
    />
    <path
      d="M1.6 8h7.2M6.2 5.1 9.1 8l-2.9 2.9"
      stroke="currentColor"
      stroke-width="1.25"
      stroke-linecap="round"
      stroke-linejoin="round"
    />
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

  /** Rodapé de uma sessão: "84.3k / 1M tokens". */
  const sessionMeta = (row: SessionRow) => {
    if (row.used <= 0) return "no usage yet"
    if (row.limit <= 0) return `${formatTokens(row.used)} tokens · janela do modelo desconhecida`
    return `${formatTokens(row.used)} / ${formatTokens(row.limit)} tokens${
      row.estimated ? " · estimated" : ""
    }`
  }

  /** Tooltip completo: tokens, percentual e modelo — sem esconder o overflow. */
  const sessionTitle = (row: SessionRow) => {
    if (row.used <= 0) return `${row.title} — sem medição de contexto ainda`
    const model = row.model ? ` · ${row.model}` : ""
    if (row.limit <= 0) return `${row.title} — ${formatTokens(row.used)} tokens (janela desconhecida)${model}`
    return `${row.title} — ${formatTokens(row.used)} de ${formatTokens(row.limit)} tokens (${row.percent}%)${model}`
  }

  /** Só a sessão montada gera o aviso de "contexto no limite". */
  const currentFull = () =>
    props.sessions().find((row) => row.current && !row.unknown && row.percent >= 91)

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

      {/* Contexto por sessão: a MESMA barra do uso da assinatura, porém
          medindo tokens da janela de contexto de cada sessão aberta. */}
      <Show when={props.sessions().length > 0}>
        <div class="tl-section">
          <div class="tl-section-head">
            <span class="tl-section-title">Context by session</span>
            <div class="tl-section-actions">
              <span class="tl-section-hint">
                {props.sessionTotal() > props.sessions().length
                  ? `${props.sessions().length} of ${props.sessionTotal()}`
                  : props.sessionTotal() === 1
                    ? "1 session"
                    : `${props.sessionTotal()} sessions`}
              </span>
              <button
                type="button"
                class="tl-sort"
                aria-label={
                  props.order() === "desc"
                    ? "Ordenar do menor para o maior"
                    : "Ordenar do maior para o menor"
                }
                title={
                  props.order() === "desc"
                    ? "Maior → menor (clique para inverter)"
                    : "Menor → maior (clique para inverter)"
                }
                onClick={() => props.onToggleOrder()}
              >
                {props.order() === "desc" ? "↓" : "↑"}
              </button>
            </div>
          </div>
          <div class="tl-sessions" role="list">
            <For each={props.sessions()}>
              {(row) => (
                <div
                  class="tl-session"
                  classList={{ "is-current": row.current, "is-unknown": row.unknown }}
                  role="listitem"
                  title={sessionTitle(row)}
                >
                  <div class="tl-session-top">
                    <span class="tl-session-name">{row.title}</span>
                    <Show when={row.current}>
                      <span class="tl-session-badge">atual</span>
                    </Show>
                    <span class="tl-session-actions">
                      <button
                        type="button"
                        class="tl-action"
                        data-busy={props.busy(row) === "compact" ? "true" : undefined}
                        disabled={props.busy(row) !== null}
                        aria-label={`Compactar a sessão ${row.title}`}
                        title="/compact — compactar esta sessão"
                        onClick={() => props.onCompact(row)}
                      >
                        <Show
                          when={props.busy(row) === "compact"}
                          fallback={<CompactIcon />}
                        >
                          <span class="tl-spin">↻</span>
                        </Show>
                      </button>
                      <button
                        type="button"
                        class="tl-action"
                        data-busy={props.busy(row) === "handoff" ? "true" : undefined}
                        disabled={props.busy(row) !== null}
                        aria-label={`Gerar handoff e abrir nova sessão a partir de ${row.title}`}
                        title="/handoff — gera o handoff e abre uma nova sessão com o prompt colado"
                        onClick={() => props.onHandoff(row)}
                      >
                        <Show
                          when={props.busy(row) === "handoff"}
                          fallback={<HandoffIcon />}
                        >
                          <span class="tl-spin">↻</span>
                        </Show>
                      </button>
                    </span>
                    <span class={`tl-session-pct tl-tone-${row.tone}`}>
                      {row.unknown ? "—" : `${Math.min(100, row.percent)}%`}
                    </span>
                  </div>
                  <div class="tl-session-bar">
                    <div
                      class={`tl-session-fill tl-tone-${row.tone}`}
                      style={{
                        width: `${Math.min(100, Math.max(0, row.percent))}%`,
                        "min-width": !row.unknown && row.percent > 0 ? "3px" : "0",
                      }}
                    />
                  </div>
                  <div class="tl-session-meta">
                    {sessionMeta(row)}
                    <Show when={row.model}>
                      {(name) => <span class="tl-session-model"> · {name()}</span>}
                    </Show>
                  </div>
                </div>
              )}
            </For>
          </div>
          <Show when={currentFull()}>
            {(row) => (
              <div class="tl-context-warn">
                ⚠ Contexto da sessão atual em {Math.min(100, row().percent)}% —
                compacte para liberar espaço.
              </div>
            )}
          </Show>
        </div>
      </Show>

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
  sessions: () => SessionRow[]
  sessionTotal: () => number
  order: () => SessionOrder
  onToggleOrder: () => void
  onCompact: (row: SessionRow) => void
  onHandoff: (row: SessionRow) => void
  busy: (row: SessionRow) => SessionAction | null
  /** Cor do contexto da sessão atual, para o anel do ícone. */
  tone: () => ContextTone | null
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
        data-tone={props.tone() ?? undefined}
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
          sessions={props.sessions}
          sessionTotal={props.sessionTotal}
          order={props.order}
          onToggleOrder={props.onToggleOrder}
          onCompact={props.onCompact}
          onHandoff={props.onHandoff}
          busy={props.busy}
          onRefresh={props.onRefresh}
          onOpenConsole={props.onOpenConsole}
          officialHint={props.officialHint}
        />
      </Show>
    </div>
  )
}

export { DEFAULT_SUBTITLE }
