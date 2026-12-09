# AGENTS.md — C:\MyProjeto

Convenções para qualquer agente (OpenCode Desktop 2.3.0) que trabalhe neste repositório.

## Plugin "Default-Marcus" — regra de escopo (espelhada do AGENTS.md global)

- **Antes de QUALQUER alteração visual ou nova funcionalidade**, pergunte ao
  usuário se ele deseja criá-la **incorporando no plugin `Default-Marcus`**
  (`~/.config/opencode/plugins/opencode-default-marcus`), em vez de criar um
  plugin novo ou mexer em outro lugar. Aguarde a resposta antes de editar.
- Só prossiga sem perguntar quando o próprio pedido já definir explicitamente
  o destino da alteração.
- `Default-Marcus` (ex-`Chat-Zoom`) é o plugin único de customizações de GUI
  do OpenCode Desktop: zoom da fonte da conversa + item **"Novo Projeto"**
  na sidebar/paleta (abre o seletor nativo de pasta direto em `C:\` via
  `options.pickerPath`; o usuário define o diretório e o app abre o draft
  nele, criando um separador de projeto novo).

## Handoff entre sessões

- **Ao encerrar/passar o bastão, use `/handoff [escopo]`** — não escreva
  `HANDOFF.md` à mão para fechar a sessão.
- Handoff é **por escopo**, não um arquivo global: cada área tem o seu
  `<escopo>/HANDOFF.md`.
- Se o escopo existente já tem `HANDOFF.md`, o comando **atualiza** esse arquivo;
  não crie um segundo.
- Handoff **documenta**, não corrige: não commita, não altera código.

### Índice de handoffs

| Escopo | Arquivo | Última atualização |
| --- | --- | --- |
| Comandos do projeto (`.opencode`) | `.opencode/HANDOFF.md` | 2026-11-17 |
| Plugin `opencode-activity-border` | `.opencode/plugins/opencode-activity-border/HANDOFF.md` | 2026-11-17 |
| Plugin `opencode-token-limits` | — (ainda sem handoff) | — |

## Comandos (`.opencode/commands/`)

- Todo `.md` em `.opencode/commands/` (plural) vira um comando `/nome`. O singular
  `command/` também é lido (legado).
- O nome do comando vem do caminho relativo: `commands/foo/bar.md` → `/foo/bar`.
- **Documentação não entra em `commands/`** — senão vira comando indesejado.
- O corpo do `.md` é o template; `$ARGUMENTS` é substituído pelos argumentos
  digitados e `$1`, `$2`… são posicionais (o maior índice consome o resto).
  Verificado no binário 2.3.0.
- Atenção: `` !`comando` `` dentro do template **executa shell** na hora do
  disparo. Não use crases com `!` em texto explicativo.

## Git neste repositório

- Há centenas de mudanças staged de sessões antigas (deleções em
  `DesenvolvimentoWEB/`, adições em `SiacDBManager/`, `ExportXML/`…). **Nunca**
  faça `git commit -a` nem `git add .` — selecione caminhos explícitos por sessão.
- `.opencode/` não está no `.gitignore`; os arquivos são versionáveis, mas hoje
  estão untracked.

- Resumo: pt-BR + Conventional Commits (tipo(escopo): descrição) + emoji pertinente + sem Co-Authored-By.
Iniciar a Descriação do Commit com `#NewSiacDBMAnager [Data DD-MM-YYY] - V1`

Vamos classificar a quantidade de commit por data e versão, cada commit diario adiciona mais um digito no final da escrita, exemplo abaixo ...
`#NewSiacDBMAnager 09-12-2026 - V1`
`#NewSiacDBMAnager 09-12-2026 - V2`