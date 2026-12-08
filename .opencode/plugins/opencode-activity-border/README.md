# opencode-activity-border

Borda azul em volta da janela do **OpenCode Desktop** apenas enquanto o agente
**ativo** está usando o computador: navegador, terminal/comandos, automação de
tela, apps. O anel tem 3 px (configurável de 1 a 8) e o degradê gira e some até
a transparência nas pontas.

| Situação | Borda |
| --- | --- |
| Agente pensando ou escrevendo texto | não |
| Editando/lendo arquivos do projeto (`edit`, `write`, `read`, `grep`, `glob`) | não |
| **Executando ferramenta de computador** (`browser.*`, `shell`, `execute`, `computer_use`, `desktop`, …) | **sim** |
| Ferramenta terminou | some suavemente após `lingerMs` (0,7 s) |
| Outra aba trabalhando | não (padrão `scope: "current"`) |

A decisão vem da transcrição: a última mensagem do assistente da sessão
**roteada** (e dos subagentes dela) é lida e o anel acende se houver um item
`type: "tool"` com `state.status === "running"` cujo nome seja de uma ferramenta
de computador.

## Onde está

| Cópia | Caminho | Função |
| --- | --- | --- |
| Fonte (repositório) | `C:\MyProjeto\.opencode\plugins\opencode-activity-border` | código + build |
| Cópia carregada | `%USERPROFILE%\.config\opencode\plugins\opencode-activity-border` | **junction** para a fonte |

Registro em `%USERPROFILE%\.config\opencode\opencode.jsonc`:

```jsonc
{
  "plugins": [
    {
      "package": "./plugins/opencode-activity-border",
      "options": { "width": 3, "color": "#2f7bff", "speed": 4.5, "lingerMs": 700 }
    }
  ]
}
```

O Desktop só carrega a GUI de plugins declarados na **config global**.

## Opções

| Opção | Padrão | Descrição |
| --- | --- | --- |
| `width` | `3` | Espessura do anel em px (1–8). O pedido original era 2–4. |
| `color` | `"#2f7bff"` | Cor base do anel (hex `#rgb` ou `#rrggbb`). |
| `speed` | `4.5` | Segundos para uma volta completa do degradê. |
| `lingerMs` | `700` | Quanto tempo a borda fica visível depois que a ferramenta termina (evita piscar entre chamadas encadeadas). |
| `scope` | `"current"` | `"current"` = só a sessão roteada (o agente ativo); `"any"` = qualquer sessão da janela. |
| `tools` | lista padrão | Nomes/tokens de ferramentas que contam como “usar o computador”. Substitui a lista padrão quando informado. |
| `enabled` | `true` | Começa ligado. |

Atalho **`mod+shift+b`** liga/desliga a borda (também na paleta de comandos como
*Ligar/desligar borda de atividade*).

### Quais ferramentas acendem

O nome da ferramenta é quebrado por caracteres não alfanuméricos e comparado com
estes tokens (padrão):

```
browser, playwright, puppeteer, selenium,
shell, bash, zsh, pwsh, powershell, cmd, terminal, exec, execute, process, pty,
computer, desktop, screen, mouse, keyboard, clipboard, app, window, screenshot
```

Assim `browser.tabs.open`, `computer_use`, `shell` e
`mcp__playwright__browser_click` acendem; `edit`, `write`, `read`, `grep`,
`glob`, `skill`, `websearch` e `webfetch` não.

Para incluir/limitar, passe `tools` explicitamente, por exemplo:

```jsonc
{ "package": "./plugins/opencode-activity-border", "options": { "tools": ["browser", "shell"] } }
```

## Como funciona

```
GUI (src/gui.tsx)
  ctx.sessions.current()                        ← agente ATIVO (rota)
    └─ server.data.session.family(id)           ← sessão + subagentes
         └─ session.message.list(id)            ← store reativo da transcrição
              └─ runningComputerTool()          ← src/computer.ts (função pura)
                   └─ último assistente + tool running + nome permitido
                        └─ sinal `visible` (com linger de 0,7 s)
                             └─ <ActivityFrame> no Portal (fixed, pointer-events: none)
                                  ├─ .oab-ring   → conic-gradient recortado por mask
                                  └─ .oab-bloom  → brilho suave por dentro
```

- `createEffect` acompanha a transcrição reativa; um intervalo de 500 ms é a
  rede de segurança caso o store não notifique.
- `prefers-reduced-motion`: o giro é desligado e fica um degradê estático.
- Nada de polling de rede: a leitura é só do store local do app.
- A camada não captura mouse (`pointer-events: none`) e usa prefixo `oab-`.

## Build

```powershell
cd C:\MyProjeto\.opencode\plugins\opencode-activity-border
npx vite build        # gera dist/gui-experimental.cjs
npx tsc --noEmit      # typecheck
```

Cada rebuild recarrega a GUI em todas as janelas (o servidor observa
`dist/gui-experimental.cjs`). O `node_modules` desta pasta é um **junction**
para o `node_modules` do `opencode-token-limits` (mesmas dependências); se a
pasta for copiada para outra máquina, rode `npm install` antes do build.

## Preview

Abra `preview.html` para ver o anel sem depender do app (ele já entra ligado).

## Se a borda não aparecer

1. Confirme que o plugin carregou: `Settings > Extensions > Plugins` deve listar
   **activity-border**.
2. Reinicie o OpenCode Desktop (a lista de GUIs é lida na inicialização do
   processo principal quando um plugin novo é adicionado).
3. Confira `%USERPROFILE%\.local\share\opencode\log\opencode.log` por
   `loading plugin ... opencode-activity-border`.
4. Lembre da regra: só acende com ferramenta de computador **em execução** no
   agente ativo. Uma resposta só de texto ou uma edição de arquivo não acende.
