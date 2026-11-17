# HANDOFF — comandos do projeto (`.opencode`)

Data: 2026-11-17 (atualizado na sessão de continuação)
Máquina: `C:\MyProjeto` (Windows 11), OpenCode Desktop 2.3.0, branch `main`.

## Objetivo

Ter uma ação explícita e sem ambiguidade para "passar o bastão" entre sessões:
`/handoff` deve sempre documentar o estado da sessão em um `HANDOFF.md` no
formato já usado pelo projeto, em vez de depender de interpretação da palavra
"handoff" digitada solta.

## Estado atual

**Feito (verificado nesta sessão):**

- Comando em `.opencode/commands/handoff.md` — continua registrado e visível no
  registry do OpenCode para `C:\MyProjeto` (API reconsultada hoje; ver
  "Verificação já feita").
- Substituição de argumentos confirmada **dentro do binário 2.3.0**: o template
  recebe `$ARGUMENTS` e `$1..$N`. Antes isso era suposição; agora é evidência.
- `AGENTS.md` na raiz criado (passos 3 e 4 do handoff anterior, unificados):
  convenção "handoff = `/handoff`" + **índice dos handoffs por escopo**, sem
  precisar transformar `.opencode/HANDOFF.md` em índice (o que conflitaria com
  este arquivo).
- Template em português, sem `agent` fixo e sem `subagent`, portanto roda na
  **sessão atual** (precisa do contexto dela).

- **Commit feito nesta sessão** (só local, sem push): `chore(opencode):
  adiciona comando /handoff, AGENTS.md e handoff dos comandos` — 3 arquivos,
  306 inserções (conferir com `git log -1`). Commit por
  pathspec: só esses arquivos entraram; o restante do index ficou intacto
  (765 entradas pendentes continuam como estavam).

**Pendente:**

- Execução real de `/handoff <escopo>` com argumento: **não é possível disparar
  um slash command de dentro de uma sessão de agente**, então o teste do
  caminho "atualiza em vez de criar" segue como verificação manual do usuário.
- Os plugins seguem fora deste commit: `opencode-activity-border/` todo
  untracked e `opencode-token-limits` staged **exceto** `src/context.ts`
  (ver Limitações).

## Descobertas importantes

1. O diretório correto nesta versão é **`.opencode/commands/`** (plural). O
   singular `command/` ainda é aceito: no binário, `MO=["command","commands"]` e
   o scan é `"{command,commands}/**/*.md"`.
2. **Todo `.md` em `.opencode/commands/` vira um comando.** Por isso este
   handoff fica em `.opencode/HANDOFF.md`, e **não** dentro de `commands/` —
   senão criaria um comando `/HANDOFF` indesejado.
3. O **nome** do comando é o caminho relativo sem o prefixo `command|commands/`
   e sem `.md` — logo subpastas geram comandos com namespace
   (`commands/foo/bar.md` → `/foo/bar`).
4. **Argumentos** (função `PO` do bundle): `$ARGUMENTS` → string de argumentos
   inteira; `$1`…`$N` → posicionais; o maior índice usado consome o resto; se o
   template **não** tiver placeholder, os argumentos são **anexados ao final**.
5. **Armadilha nova:** `` !`cmd` `` dentro do template executa shell no momento
   do disparo e substitui a saída. O template atual só usa crases de código
   inline (sem `!`), então nada é executado — mas edições futuras precisam
   evitar o padrão.
6. O fluxo do comando também trata `agent`, `model` e `subagent` (troca de
   agente/modelo e criação de sessão filha) — coerente com o fallback descrito
   em Limitações.
7. `opencode api ... --param` **ignora** o parâmetro (testado antes com
   `location[directory]` e `location.directory`). Para filtrar por diretório é
   preciso colocar a query string codificada no próprio path.
8. Sem `location`, `GET /api/command` resolve para `C:\Users\Requisito-pc`
   (home), não para o diretório do projeto — não serve para validar comando de
   projeto.
9. O CLI do Desktop não está no `PATH`; usar
   `%APPDATA%\ai.opencode.desktop\cli\2.3.0-x64\opencode-cli.exe`.
10. O precedente de formato é
    `.opencode/plugins/opencode-activity-border/HANDOFF.md` — handoff é **por
    escopo**, não um arquivo global único.

## Arquitetura / arquivos tocados

```
C:\MyProjeto\
├─ AGENTS.md              NOVO — convenção de handoff + índice por escopo
└─ .opencode\
   ├─ commands\
   │  └─ handoff.md       template do comando /handoff
   ├─ HANDOFF.md          este arquivo (escopo: comandos do projeto)
   └─ plugins\
      ├─ opencode-activity-border\HANDOFF.md   existente, escopo próprio (plugin)
      └─ opencode-token-limits\               existente, sem handoff
```

`handoff.md` — frontmatter só com `description`; corpo instrui: deduzir escopo,
reaproveitar `HANDOFF.md` existente, verificar (`git status` + build/teste)
antes de afirmar, seguir o formato de 9 seções, **não** commitar nem alterar
código, e reportar caminho + resumo + próximos passos.

`AGENTS.md` — só convenções (handoff, regras de `commands/`, uso de
`$ARGUMENTS`, aviso sobre crases com `!`, e a regra de commit seletivo neste
repositório). Não repete documentação técnica longa.

## Verificação já feita

```powershell
# 1) registro do comando no projeto (query string codificada no path)
$cli = "$env:APPDATA\ai.opencode.desktop\cli\2.3.0-x64\opencode-cli.exe"
& $cli api get "/api/command?location%5Bdirectory%5D=C%3A%2FMyProjeto"
```

Resultado (hoje): além de `init`, `review`, `goal`, retornou

```json
{"name":"handoff","description":"Salva o estado da sessão em HANDOFF.md para a próxima sessão continuar"}
```

```powershell
# 2) suporte a argumentos no binário (scan por bytes, via node)
node <script> "$env:LOCALAPPDATA\Programs\ai.opencode.desktop\resources\opencode-cli.exe"
```

Trecho encontrado (minificado, comportamento legível):

```js
MO=["command","commands"];              // pastas lidas
scan("{command,commands}/**/*.md")      // glob
e.replaceAll(/\$(?:ARGUMENTS|([1-9]\d*))/g, ...)  // substituição
if (sem placeholder && args) b = y + "  " + args;  // fallback: anexa
```

Também foi encontrado `ow=/!`([^`]+)`/g` (interpolação de shell no template) —
origem da armadilha 5.

```powershell
# 3) estado do repositório antes do commit
git status --short
git status --short .opencode
```

Resultado relevante (antes do commit):

```
?? AGENTS.md
?? .opencode/HANDOFF.md
?? .opencode/commands/
?? .opencode/plugins/opencode-activity-border/
A  .opencode/plugins/opencode-token-limits/...   (staged)
?? .opencode/plugins/opencode-token-limits/src/context.ts
```

```powershell
# 4) commit seletivo (pathspec: só estes 3 arquivos)
git commit -m "chore(opencode): ..." -- AGENTS.md `
  .opencode/commands/handoff.md .opencode/HANDOFF.md
git show --stat --oneline -1
```

Resultado: commit criado com 3 arquivos / 306 inserções; `git status` depois
ainda mostra 765 entradas pendentes (index antigo preservado).

`git check-ignore` não retornou nada: os arquivos de `.opencode/` e o
`AGENTS.md` **não** estão ignorados e foram versionados normalmente.

**Não verificado:**

- Execução real de `/handoff` com escopo explícito (ver Pendente).
- Aparição no menu `/` da UI do Desktop (só o registry via API foi conferido).
- Não há build/teste aplicável: o artefato é Markdown.

## Limitações / riscos conhecidos

- O repositório tem **centenas de mudanças staged** de sessões antigas
  (deleções em `DesenvolvimentoWEB/`, adições em `SiacDBManager/`, `ExportXML/`)
  que **não** fazem parte deste escopo. O commit desta sessão usou pathspec e
  não as tocou; elas continuam staged e precisam de revisão própria antes de
  qualquer commit amplo.
- `.opencode/plugins/opencode-token-limits/` está staged **sem**
  `src/context.ts` (untracked). Commitar o que está no index agora deixaria o
  plugin incompleto no repositório.
- O template depende de o agente seguir as regras; não há validação automática
  do conteúdo gerado (é prompt, não código).
- `/handoff` tem efeito colateral (escreve arquivo) e roda na sessão atual; com
  `subagent: true` no frontmatter haveria isolamento, ao custo de perder o
  contexto da sessão pai.
- Se o escopo deduzido for ambíguo, o template manda perguntar antes de
  escrever — mas dois escopos podem compartilhar o mesmo `HANDOFF.md` se o
  usuário apontar um diretório pai por engano.
- `AGENTS.md` na raiz é o mesmo arquivo que o comando `/init` regenera; usar
  `/init` depois pode sobrescrever a convenção. Mesclar, não substituir.
- Crases com `!` em qualquer comando futuro executam shell no disparo.
- `.opencode/HANDOFF.md` e o handoff do plugin são independentes; o índice em
  `AGENTS.md` é o que liga os dois (precisa ser mantido à mão).

## Próximos passos

1. Testar manualmente `/handoff .opencode/plugins/opencode-activity-border` e
   conferir que ele **atualiza** o `HANDOFF.md` existente do plugin em vez de
   criar outro (esse arquivo está intocado; é o caso ideal de teste).
2. Decidir se o commit desta sessão vai para o `origin/main` (há upstream
   configurado; o commit está só local até agora). Não foi feito push nesta
   sessão.
3. Se for commitar `opencode-token-limits` depois, incluir `src/context.ts`
   antes — senão o plugin vai incompleto.
4. Opcional: criar `.opencode/plugins/opencode-token-limits/HANDOFF.md` para
   completar o índice de `AGENTS.md`.
5. Separar/revisar as 765 mudanças staged pré-existentes antes de qualquer
   commit amplo neste repositório.

## Comandos úteis

```powershell
# listar comandos registrados para o projeto
$cli = "$env:APPDATA\ai.opencode.desktop\cli\2.3.0-x64\opencode-cli.exe"
& $cli api get "/api/command?location%5Bdirectory%5D=C%3A%2FMyProjeto"

# recarregar config/comandos sem reiniciar
& $cli reload

# uso do comando (na sessão)
/handoff
/handoff SiacDBManager

# conferir se o arquivo está ignorado
git check-ignore -v .opencode/commands/handoff.md AGENTS.md

# commit seletivo deste escopo (quando decidido)
git add AGENTS.md .opencode/commands/handoff.md .opencode/HANDOFF.md
git commit -m "chore(opencode): comando /handoff, AGENTS.md e handoff dos comandos"
```
