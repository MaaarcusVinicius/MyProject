/**
 * Medidor de CONTEXTO por sessão (o "quanto do contexto já foi usado").
 *
 * Fonte: a mesma que o app usa para pintar o indicador de contexto — a última
 * mensagem do assistente que carrega `tokens`, depois da última compactação
 * concluída e antes da fronteira de revert. Esta função é uma cópia fiel de
 * `lastAssistantWithUsage` de `@opencode/client/solid` (10 linhas) para não
 * depender de um import de runtime no bundle da GUI.
 *
 * Percentual = tokens da janela / `limit.context` do MODELO daquela mensagem.
 * Nada é inventado: se o modelo não estiver no catálogo, a linha mostra "—" (e
 * os tokens), em vez de um percentual falso. `contextLimit` nas options só
 * serve para quem quer fixar um divisor explícito.
 */

/** Regra de cor pedida: verde <= 60%, laranja 61–90%, vermelho >= 91%. */
export type ContextTone = "green" | "orange" | "red" | "none"

/** Ordem da lista: maior percentual primeiro ou menor primeiro. */
export type SessionOrder = "desc" | "asc"

/** Ação por sessão disparada pelos botões do card. */
export type SessionAction = "compact" | "handoff"

/** Máximo de sessões exibidas no card. */
export const SESSIONS_MAX = 5

export interface TokenUsageLike {
  input?: number
  output?: number
  reasoning?: number
  cache?: { read?: number; write?: number }
}

export interface ModelRefLike {
  id?: string
  providerID?: string
}

export interface ModelInfoLike {
  id?: string
  modelID?: string
  providerID?: string
  name?: string
  limit?: { context?: number }
}

/** Forma mínima de `SessionMessageInfo` que o medidor precisa. */
export interface MessageLike {
  id: string
  type: string
  status?: string
  tokens?: TokenUsageLike
  model?: ModelRefLike
}

export interface SessionRow {
  /** `${server id}\n${session id}` — chave estável entre servidores. */
  key: string
  title: string
  /** Sessão roteada/montada na janela agora. */
  current: boolean
  /** `true` enquanto o agente trabalha nela. */
  running: boolean
  /** Último `time.updated` conhecido (ordenação). */
  updatedAt: number
  /** Tokens que ocupam a janela (prompt + resposta do último passo). */
  used: number
  /** Janela do modelo; `0` quando o modelo não está no catálogo. */
  limit: number
  /** 0..N (arredondado). Pode passar de 100 se o provedor estourar a janela. */
  percent: number
  tone: ContextTone
  /** Sem percentual confiável: nenhum passo com tokens ou janela desconhecida. */
  unknown: boolean
  /** O divisor veio de `contextLimit`, não do catálogo de modelos. */
  estimated: boolean
  /** "deepseek-v4.1-flash" ou "provider/model". */
  model: string | null
}

const num = (value: unknown): number =>
  typeof value === "number" && Number.isFinite(value) ? value : 0

/**
 * Tokens que ocupam a janela de contexto no último passo:
 * `input + cache.read + cache.write` (o prompt enviado) + `output` (a resposta,
 * que entra no próximo prompt). `reasoning` fica de fora: é cobrado, mas não é
 * um requisito para o próximo turno na maioria dos provedores.
 */
export function contextTokens(tokens: TokenUsageLike | undefined): number {
  if (!tokens) return 0
  const cache = tokens.cache ?? {}
  return num(tokens.input) + num(cache.read) + num(cache.write) + num(tokens.output)
}

/** Fronteira de revert como `session.revert.messageID`. */
export function lastAssistantWithUsage(
  messages: ReadonlyArray<MessageLike>,
  boundary?: string,
): MessageLike | undefined {
  const boundaryIndex = boundary
    ? messages.findIndex((message) => message.id === boundary)
    : -1
  if (boundary && boundaryIndex === -1) return undefined

  const end = boundaryIndex === -1 ? messages.length : boundaryIndex
  let compactionIndex = -1
  for (let index = end - 1; index >= 0; index--) {
    const message = messages[index]
    if (message.type === "compaction" && message.status === "completed") {
      compactionIndex = index
      break
    }
  }

  for (let index = end - 1; index > compactionIndex; index--) {
    const message = messages[index]
    if (message.type === "assistant" && message.tokens !== undefined) {
      return message
    }
  }
  return undefined
}

/** Cor exata pedida, aplicada ao percentual ARREDONDADO (o mesmo exibido). */
export function toneForPercent(percent: number): ContextTone {
  const rounded = Math.round(percent)
  if (rounded >= 91) return "red"
  if (rounded >= 61) return "orange"
  return "green"
}

export function resolveModel(
  models: ReadonlyArray<ModelInfoLike>,
  ref: ModelRefLike | null | undefined,
): ModelInfoLike | undefined {
  if (!ref) return undefined
  return models.find(
    (model) =>
      model.providerID === ref.providerID &&
      (model.id === ref.id || model.modelID === ref.id),
  )
}

export interface SessionUsageInput {
  key: string
  title?: string
  current?: boolean
  running?: boolean
  updatedAt?: number
  messages: ReadonlyArray<MessageLike>
  /** `session.revert?.messageID`. */
  boundary?: string
  /** Modelo escolhido na sessão, quando não há mensagem ainda. */
  model?: ModelRefLike | null
  models: ReadonlyArray<ModelInfoLike>
  fallbackLimit?: number
}

/** Reduz uma sessão a uma linha pronta para o card (função pura). */
export function sessionRow(input: SessionUsageInput): SessionRow {
  const last = lastAssistantWithUsage(input.messages, input.boundary)
  const used = last ? contextTokens(last.tokens) : 0
  const modelRef = last?.model ?? input.model ?? null
  const matched = resolveModel(input.models, modelRef)

  const catalogContext = matched?.limit?.context
  const catalogLimit =
    typeof catalogContext === "number" && catalogContext > 0 ? catalogContext : 0
  const configured =
    typeof input.fallbackLimit === "number" && input.fallbackLimit >= 1_000
      ? input.fallbackLimit
      : 0
  // Só usamos o divisor configurado quando o catálogo não respondeu; nunca
  // inventamos um teto para o modelo.
  const limit = catalogLimit > 0 ? catalogLimit : configured

  const known = used > 0 && limit > 0
  const rawPercent = known ? (used / limit) * 100 : 0
  const percent = Math.min(999, Math.round(rawPercent))

  const model = matched?.name
    ? matched.name
    : modelRef?.id
      ? modelRef.providerID
        ? `${modelRef.providerID}/${modelRef.id}`
        : modelRef.id
      : null

  return {
    key: input.key,
    title: (input.title ?? "").trim() || input.key.split("\n")[1]?.slice(-6) || "sessão",
    current: input.current === true,
    running: input.running === true,
    updatedAt: num(input.updatedAt),
    used,
    limit,
    percent,
    tone: known ? toneForPercent(percent) : "none",
    unknown: !known,
    estimated: catalogLimit <= 0 && configured > 0,
    model,
  }
}

/**
 * Ranking do card: no MÁXIMO `limit` sessões (padrão 5). O corte é sempre
 * pelas MAIORES taxas de uso; o botão ↓/↑ só inverte a apresentação dessas
 * mesmas sessões. Sessões sem percentual (`—`) ficam por último. A sessão atual
 * nunca é escondida: se ficar fora do corte, entra no lugar da última colocada.
 */
export function rankSessions(
  rows: ReadonlyArray<SessionRow>,
  order: SessionOrder = "desc",
  limit = SESSIONS_MAX,
): SessionRow[] {
  const max = Math.max(1, Math.floor(limit))

  /** Seleção: sempre do maior uso para o menor (desconhecidas por último). */
  const select = (a: SessionRow, b: SessionRow): number => {
    if (a.unknown !== b.unknown) return a.unknown ? 1 : -1
    if (a.unknown) return b.updatedAt - a.updatedAt
    const delta = b.percent - a.percent
    return delta !== 0 ? delta : b.updatedAt - a.updatedAt
  }

  /** Apresentação: respeita a ordem escolhida, desconhecidas sempre por último. */
  const compare = (a: SessionRow, b: SessionRow): number => {
    if (a.unknown !== b.unknown) return a.unknown ? 1 : -1
    if (a.unknown) return b.updatedAt - a.updatedAt
    const delta = order === "desc" ? b.percent - a.percent : a.percent - b.percent
    return delta !== 0 ? delta : b.updatedAt - a.updatedAt
  }

  const picked = [...rows].sort(select).slice(0, max)
  const current = picked.find((row) => row.current)
    ? undefined
    : rows.find((row) => row.current)
  if (current) {
    if (picked.length >= max) picked[picked.length - 1] = current
    else picked.push(current)
  }

  return picked.sort(compare)
}

/* ------------------------------------------------------------------ */
/* Handoff: achar o arquivo gerado e montar o prompt da sessão nova.   */
/* ------------------------------------------------------------------ */

/** Prompt colado na nova sessão; `{handoff}` vira o caminho do arquivo. */
export const DEFAULT_HANDOFF_PROMPT =
  "Continue o trabalho a partir de {handoff}.\n\nLeia o arquivo, confirme o estado atual e siga os próximos passos."

const HANDOFF_FILE = /(^|[\\/])HANDOFF\.md$/i

export interface HandoffMessageLike {
  id: string
  type: string
  time?: { created?: number }
  content?: ReadonlyArray<{
    type: string
    state?: {
      status?: string
      input?: unknown
      metadata?: unknown
    }
  }>
  error?: { message?: string }
}

/**
 * Caminho do `HANDOFF.md` gravado pelo agente depois de `since`, lido dos
 * inputs/metadados das ferramentas concluídas. `null` quando não foi possível
 * detectar (o prompt então cita apenas "HANDOFF.md").
 */
export function findHandoffPath(
  messages: ReadonlyArray<HandoffMessageLike>,
  since = 0,
): string | null {
  let found: string | null = null

  const scan = (value: unknown) => {
    if (!value || typeof value !== "object") return
    for (const item of Object.values(value as Record<string, unknown>)) {
      if (typeof item === "string" && HANDOFF_FILE.test(item)) found = item
    }
  }

  for (const message of messages) {
    if (message.type !== "assistant") continue
    if ((message.time?.created ?? 0) < since) continue
    for (const part of message.content ?? []) {
      if (part.type !== "tool") continue
      const state = part.state
      if (state?.status !== "completed") continue
      scan(state.input)
      scan(state.metadata)
    }
  }
  return found
}

/** Troca `{handoff}` pelo caminho detectado (ou por "HANDOFF.md"). */
export function renderHandoffPrompt(template: string, path: string | null): string {
  const target = path ?? "HANDOFF.md"
  return template.includes("{handoff}") ? template.replaceAll("{handoff}", target) : template
}
