# HANDOFF — opencode-activity-border

Data: 2026-11-17
Máquina: `C:\MyProjeto` (Windows 11), OpenCode Desktop 2.3.0, plugin SDK `@opencode/plugin` 2.2.7.

## Objetivo

Criar a borda azul (2–4 px) com degradê até a transparência que o usuário
lembrava existir: ela deve aparecer **apenas enquanto o code agent ATIVO está
usando o computador** (navegador, terminal/comandos, automação de tela, apps) —
não durante resposta de texto, raciocínio ou edição de arquivos.

## Estado atual

Implementado, compilado, registrado e carregado pelo Desktop.

- `opencode plugin list` mostra `activity-border` (duas linhas: fonte do projeto
  e cópia global via junction — igual ao `token-limits`; inofensivo).
- Logs do servidor (`%USERPROFILE%\.local\share\opencode\log\opencode.log`)
  mostram `loading plugin … opencode-activity-border`.
- `tsc --noEmit` e `vite build` passam; bundle em `dist/gui-experimental.cjs`.
- Funções puras de detecção testadas com um harness temporário (ver
  “Verificação”).
- **Pendente de confirmação visual pelo usuário** na janela do app. A captura de
  tela não foi possível (janela não estava visível para o browser tool e o
  Electron não expõe CDP em `127.0.0.1:9222`).

## Descobertas importantes

1. **Não existia plugin de borda antes.** Só `opencode-token-limits` e
   `opencode-chat-zoom` estavam carregados. Nada desenhava a moldura.
2. O app **não tem** borda/“aura” embutida. A pasta `Aura` dentro do
   `app.asar` é só um *tema* (`out/renderer/assets/aura-*.js`).
3. O browser embutido é uma ferramenta de GUI do próprio app; quando o harness
   expõe Code Mode, as ações aparecem na transcrição com o nome de ferramenta
   **`execute`** (não `browser.*`). Por isso `execute` está na lista padrão.
4. O estado de execução está na transcrição: itens `type: "tool"` dentro de
   `assistant.content` com `state.status` `streaming | running | completed |
   error`. Só `running` acende a borda.
5. APIs usadas (confirmadas pelos tipos 2.2.7 e pelo `tsc`):
   - `ctx.sessions.current()` / `ctx.sessions.list()`
   - `ref.server.data.session.family(id)` (sessão + subagentes)
   - `ref.server.data.session.message.list(id)` (store reativo)
   - `ctx.add(Slot | Style | Command, …)`, `Portal`, `ctx.t`

## Arquitetura / arquivos

```
C:\MyProjeto\.opencode\plugins\opencode-activity-border\
├─ package.json            exports "." → src/index.ts, "./gui-experimental" → dist/gui-experimental.cjs
├─ tsconfig.json           strict, JSX preserve/solid
├─ vite.config.ts          preset @opencode/plugin/gui/vite (gera 1 CJS)
├─ preview.html            preview visual (abre já ligado)
├─ README.md               doc de uso/opções
├─ HANDOFF.md              este arquivo
├─ node_modules            JUNCTION → ..\opencode-token-limits\node_modules
├─ src/
│  ├─ index.ts             parte server mínima (Plugin.define id "activity-border")
│  ├─ gui.tsx              setup: lê sessão ativa + transcrição, sinal `visible`, Slot/Style/Command
│  ├─ computer.ts          funções puras: tokens de ferramenta e runningComputerTool()
│  ├─ frame.tsx            componente da moldura (anel + bloom)
│  └─ style.css            anel conic-gradient com mask, @property, prefers-reduced-motion
└─ dist/gui-experimental.cjs   build carregado pelo Desktop
```

### Registro global

`%USERPROFILE%\.config\opencode\opencode.jsonc`:

```jsonc
{
  "package": "./plugins/opencode-activity-border",
  "options": { "width": 3, "color": "#2f7bff", "speed": 4.5, "lingerMs": 700 }
}
```

Junction (necessária para a GUI carregar):

```
%USERPROFILE%\.config\opencode\plugins\opencode-activity-border
  → C:\MyProjeto\.opencode\plugins\opencode-activity-border
```

O Desktop só carrega GUI de plugins declarados na **config global**; a pasta do
projeto `.opencode/plugins/*` é auto-carregada apenas pelo servidor (por isso a
linha duplicada no `plugin list`).

## Regras de disparo (comportamento final)

```ts
// gui.tsx
scope = "current" | "any"       // padrão "current" (agente roteado)
tokens = options.tools ?? DEFAULT_TOOL_TOKENS
busy = runningComputerTool(messages_da_familia_da_sessao_ativa, tokens) !== undefined
visible = busy, com linger de 0,7 s ao ficar false
```

Lista padrão de tokens (quebra do nome por `[^a-z0-9]+`):

```
browser, playwright, puppeteer, selenium,
shell, bash, zsh, pwsh, powershell, cmd, terminal, exec, execute, process, pty,
computer, desktop, screen, mouse, keyboard, clipboard, app, window, screenshot
```

Acendem: `browser.tabs.open`, `computer_use`, `mcp__playwright__browser_click`,
`shell`, `execute`, `desktop-commander`.
Não acendem: `edit`, `write`, `read`, `grep`, `glob`, `skill`, `websearch`,
`webfetch`, `apply_patch`; ferramenta `completed`/`error`.

Detalhes:
- Só a **última** mensagem `assistant` é inspecionada (cada passo é uma mensagem;
  a ferramenta em execução pertence ao passo mais recente).
- `createEffect` reativo + `setInterval(sync, 500)` como rede de segurança caso o
  store não notifique (não há polling de rede).
- Camada `position: fixed; inset: 0; pointer-events: none; z-index: 2147483000`,
  CSS com prefixo `oab-`, `mask-composite: exclude` para deixar só o anel,
  `@property --oab-angle` para animar o `conic-gradient`.
- Atalho `mod+shift+b` liga/desliga (`enabled`); comando na paleta em pt-BR/en.

## Opções

| Opção | Padrão | Observação |
| --- | --- | --- |
| `width` | 3 | clamp 1–8 |
| `color` | `#2f7bff` | aceita `#rgb` / `#rrggbb` |
| `speed` | 4.5 | segundos por volta |
| `lingerMs` | 700 | 0–10000 |
| `scope` | `"current"` | `"any"` para qualquer aba |
| `tools` | lista padrão | substitui a lista de tokens |
| `enabled` | true | |

## Verificação já feita

```powershell
cd C:\MyProjeto\.opencode\plugins\opencode-activity-border
npx tsc --noEmit
npx vite build
node --check dist\gui-experimental.cjs
& "$env:APPDATA\ai.opencode.desktop\cli\2.3.0-x64\opencode-cli.exe" plugin list
```

- Teste das funções puras (ad-hoc, via `npx esbuild src/computer.ts` em CJS):
  casos de nomes que devem/não devem acender + `completed` + `edit` — todos
  passaram.
- CSS validado no browser tool: `padding: 3px`, `mask-composite: exclude`,
  `animationName: oab-sweep`, e ao mover `currentTime` para 1000 ms o
  `--oab-angle` vira `80deg` (o degradê gira de fato).
- Limitação encontrada: animações ficam com `currentTime = 0` enquanto a aba do
  Review pane não está visível — no app real a janela ativa anima normalmente.

## Limitações / riscos conhecidos

- `family(id)` inclui a árvore inteira: se a sessão roteada for um subagente,
  um irmão também pode acender a borda. Cenário raro.
- O plugin é carregado 2× quando existe também em `.opencode/plugins` do
  projeto (servidor + config global). Duas instâncias da moldura desenham o mesmo
  anel; sem efeito visual perceptível.
- Adicionar um plugin novo exige **reiniciar o Desktop** para o processo
  principal reler a lista de GUIs (rebuilds de plugin já carregado recarregam
  sozinhos).
- `webfetch`/`websearch` ficaram de fora de propósito (não manipulam a máquina);
  se o usuário quiser, basta adicionar em `tools`.
- Sem testes automatizados no repositório; a validação das funções puras foi
  manual/temporária.

## Próximos passos sugeridos

1. Confirmar visualmente com o usuário que a borda acende ao rodar um comando/
   navegar e apaga ao terminar; ajustar `width`/`color`/`speed` se pedido.
2. Se ele quiser controle pela UI, adicionar um `SettingsPage` com switch
   (hoje só atalho + comando).
3. Opcional: mover as checagens puras para um teste real (`node:test` ou vitest)
   se o plugin for versionado.
4. Opcional: incluir `webfetch`/`websearch` se “navegar” também significar busca
   web para ele.

## Comandos úteis

```powershell
# rebuild + reload automático da GUI
cd C:\MyProjeto\.opencode\plugins\opencode-activity-border
npx vite build --watch

# ver se o plugin carregou
Select-String -Path "$env:USERPROFILE\.local\share\opencode\log\opencode.log" -Pattern "activity-border" | Select-Object -Last 5

# desligar/ligar no app
mod+shift+b
```
