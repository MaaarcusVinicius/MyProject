/**
 * Detecção de "o agente está usando o computador agora".
 *
 * A borda só deve acender enquanto uma ferramenta que mexe na máquina está
 * EXECUTANDO (`state.status === "running"`): navegador, terminal/comandos,
 * automação de tela (mouse/teclado), apps, área de transferência.
 *
 * Pensar, escrever texto ou editar arquivos NÃO acende a borda.
 */

/**
 * Tokens procurados no nome da ferramenta. O nome é quebrado em pedaços por
 * qualquer caractere que não seja letra/número, então:
 *
 * - `browser.tabs.open`  → ["browser","tabs","open"]  → casa "browser"
 * - `computer_use`       → ["computer","use"]         → casa "computer"
 * - `mcp__playwright__click` → casa "playwright"
 */
export const DEFAULT_TOOL_TOKENS: readonly string[] = [
  // navegador / automação web
  "browser",
  "playwright",
  "puppeteer",
  "selenium",
  // terminal / comandos
  "shell",
  "bash",
  "zsh",
  "pwsh",
  "powershell",
  "cmd",
  "terminal",
  "exec",
  "execute",
  "process",
  "pty",
  // computador / tela
  "computer",
  "desktop",
  "screen",
  "mouse",
  "keyboard",
  "clipboard",
  "app",
  "window",
  "screenshot",
]

/** Quebra o nome nos pedaços alfanuméricos, em minúsculas. */
export function toolTokens(name: string): string[] {
  return name
    .toLowerCase()
    .split(/[^a-z0-9]+/)
    .filter(Boolean)
}

/** `true` quando algum pedaço do nome está na lista de tokens. */
export function usesComputer(name: string, tokens: ReadonlySet<string>): boolean {
  return toolTokens(name).some((token) => tokens.has(token))
}

/** Forma mínima de um item de conteúdo do assistente. */
export interface ContentLike {
  type?: string
  name?: string
  state?: { status?: string }
}

/** Forma mínima de uma mensagem da transcrição. */
export interface MessageLike {
  type?: string
  content?: ReadonlyArray<ContentLike>
}

/**
 * Nome da ferramenta de computador em execução AGORA, se houver.
 *
 * Só a última mensagem do assistente importa: cada passo do agente é uma
 * mensagem e a ferramenta que está rodando pertence ao passo mais recente.
 * Ferramentas já concluídas (`completed`) ou com erro não acendem a borda.
 */
export function runningComputerTool(
  messages: ReadonlyArray<MessageLike>,
  tokens: ReadonlySet<string>,
): string | undefined {
  for (let index = messages.length - 1; index >= 0; index--) {
    const message = messages[index]
    if (message?.type !== "assistant") continue

    const content = message.content ?? []
    for (const item of content) {
      if (item?.type !== "tool") continue
      if (item.state?.status !== "running") continue
      if (typeof item.name === "string" && usesComputer(item.name, tokens)) return item.name
    }

    // Encontrou o último passo do assistente e nenhuma ferramenta rodando nele.
    return undefined
  }

  return undefined
}
