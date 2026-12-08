# opencode-token-limits

Plugin customizado para o **OpenCode Desktop** que reproduz a tela **"Limits"**
do print enviado e acrescenta dois medidores locais:

- **Tela:** card escuro idêntico ao print (`Limits` + `›`, subtítulo, 3 linhas
  `Rolling / Weekly / Monthly` com barras e `% used`) e um rodapé com
  `tokens/min` + mini-gráfico dos últimos 60 s.
- **Context by session (novo):** até **5 sessões**, ranqueadas pelo maior
  percentual de contexto já usado — verde ≤ 60%, laranja 61–90%, vermelho ≥ 91%.
  O botão **↓/↑** inverte a ordem e o ícone ganha um anel com a cor da sessão atual.
- **Ações por sessão:** dois botões minimalistas em cada linha —
  **`/compact`** compacta aquela sessão e **`/handoff`** roda o comando, espera o
  agente terminar e abre uma **nova sessão na mesma pasta com o prompt já colado**.
- **Posição:** canto superior direito, sobre a barra lateral direita. Também
  disponível como aba dockada na *side region* (barra lateral direita).
- **Estado:** **oculto por padrão**. Um ícone de gauge fica sempre visível;
  **passar o mouse** abre (peek) e **clicar** fixa o card aberto.
  `Esc` ou clique fora fecham. Atalho `mod+shift+u` e comando `Limits` na
  paleta / menu `+` do painel lateral.

---

## 1. Ver o visual sem instalar nada

Abra [`preview.html`](./preview.html) no navegador (duplo clique). Ele usa a
**mesma** `src/style.css` do plugin e a mesma marcação de `src/widget.tsx`, com
valores idênticos aos do print. Lá o card já vem aberto/fixado para comparação;
no plugin ele nasce oculto.

> O preview tem dados mockados. No plugin, as 3 linhas vêm da **API oficial**
> (`/api/experimental/usage/limits`), o rodapé `tokens/min` das sessões locais e
> a seção **Context by session** das transcrições reais de cada aba aberta.

---

## 2. Onde está instalado

| Cópia | Caminho | Função |
| --- | --- | --- |
| Fonte (repositório) | `C:\MyProjeto\.opencode\plugins\opencode-token-limits` | código-fonte + build |
| Cópia carregada | `%USERPROFILE%\.config\opencode\plugins\opencode-token-limits` | **junction** para a fonte; a GUI do Desktop lê **somente** plugins declarados na config global |

Registro já existente em `%USERPROFILE%\.config\opencode\opencode.jsonc`:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "plugins": [
    {
      "package": "./plugins/opencode-token-limits",
      "options": { "top": 52, "right": 16, "pollMs": 1000 }
    }
  ]
}
```

**Importante:** a cópia global é um *junction* para esta pasta, então basta
recompilar (`npm run build`) — não há cópia manual. Se em outra máquina a pasta
não for um junction, copie `src/`, `dist/`, `package.json`, `vite.config.ts` e
`tsconfig.json` para a cópia global; sem isso o Desktop continua com o bundle
antigo.

---

## 3. Build

```powershell
cd C:\MyProjeto\.opencode\plugins\opencode-token-limits
npm install
npm run typecheck
npm run build        # gera dist/gui-experimental.cjs
npm run watch        # opcional: recompila a cada alteração
```

O preset `@opencode/plugin/gui/vite` gera **um único arquivo CommonJS** e mantém
externos os módulos que o app fornece (`solid-js`, `@opencode/plugin/gui`, …).
Cada rebuild recarrega a GUI em todas as janelas; não é preciso reiniciar o
OpenCode.

Sincronizar com a cópia global — só necessário se ela **não** for um junction:

```powershell
$src = "C:\MyProjeto\.opencode\plugins\opencode-token-limits"
$dst = "$env:USERPROFILE\.config\opencode\plugins\opencode-token-limits"
if (-not (Test-Path $dst)) { New-Item -ItemType Junction -Path $dst -Target $src }
Copy-Item "$src\src\*" "$dst\src\" -Force -Recurse
Copy-Item "$src\dist\gui-experimental.cjs" "$dst\dist\" -Force
Copy-Item "$src\package.json","$src\vite.config.ts","$src\tsconfig.json","$src\preview.html","$src\README.md" "$dst\" -Force
```

---

## 4. Opções (`options` no `opencode.jsonc`)

| Opção | Padrão | Descrição |
| --- | --- | --- |
| `top` | `52` | Distância do topo, em px, do ícone/card flutuante |
| `right` | `16` | Distância da direita, em px |
| `pollMs` | `1000` | Intervalo de atualização do card (mín. 250) |
| `subtitle` | `"When your Go usage resets"` | Texto abaixo do título |
| `limitsTtlMs` | `10000` | Intervalo de releitura da API oficial (mín. 1000) |
| `workspace` | — | Opcional: `org_...` esperado; alerta se o Console devolver outro |
| `sessions` | `true` | Liga/desliga a seção **Context by session** (`false` esconde) |
| `sessionsMax` | `5` | Máximo de sessões exibidas no card (1–20) |
| `contextLimit` | — | Opcional: divisor fixo **apenas** quando o modelo não está no catálogo (marcado `estimated`) |
| `handoffPrompt` | `Continue o trabalho a partir de {handoff}. …` | Prompt colado na sessão nova; `{handoff}` vira o caminho do `HANDOFF.md` detectado |

### Fonte dos números (corrigido)

As 3 linhas **não são calculadas localmente**. A GUI chama
`client.experimental.usage.limits()` → `GET /api/experimental/usage/limits`,
que é a **mesma fonte do card "Limits" do Console** e retorna:

```json
{
  "workspace": { "id": "org_01M70…", "name": "Personal", "usageURL": "https://opencode.ai/console/…/activity/overview" },
  "go": {
    "rolling": { "percent": 5, "limited": false, "resetsAt": 1794509550000 },
    "weekly":  { "percent": 5, "limited": false, "resetsAt": 1794787200000 },
    "monthly": { "percent": 2, "limited": false, "resetsAt": 1796842328000 }
  }
}
```

`percent` e `resetsAt` são usados **diretamente**. A renovação é a data real da
assinatura (ex.: 9/12 → "27d 4h"), não o dia 1º do mês civil.

No rodapé, uma nota mostra **quando a assinatura será revalidada**, no formato
do Console: `✓ Renova em 26 dias e 5 horas.` Ela é derivada do **mesmo**
`go.monthly.resetsAt` já carregado — nenhum method/RPC extra é chamado. Texto em
pt-BR com plural correto (dia/dias, hora/horas, minuto/minutos).

Regras oficiais do plano Go (`/docs/console/go/#usage-limits`): limites são
**valores mensais em dólares por modelo**; a janela de 5 h equivale a 20% do
limite mensal, a semanal a 50% e a mensal a 100%. O `›` do cabeçalho abre o
Console oficial; o `↻` (visível quando o dado está desatualizado) força a
releitura. O tooltip do título mostra workspace + idade do dado.

> **Erro corrigido:** uma refatoração anterior havia trocado essa API por um
> cálculo local (`DEFAULT_CAPS` 5M/25M/100M + semana/mês civis), produzindo
> `100% / 31% / 8%` e `18d 9h` enquanto o site mostrava `5% / 5% / 2%` e
> `27d 4h`. O cálculo local foi removido; `src/windows.ts` ficou apenas como
> referência histórica e não é mais usado.

### Context by session (contexto por sessão)

Quando o card abre (hover no ícone, clique ou painel lateral), ele lista **todas
as sessões abertas** (abas da shell) + a sessão montada, cada uma com a mesma
barra do uso da assinatura. A sessão atual vem primeiro, marcada `atual`.

**De onde vem o número** (`src/context.ts`):

1. Lê a transcrição da sessão no store reativo do app
   (`server.data.session.message.list`), sincronizada uma única vez por sessão.
2. Escolhe a **última mensagem do assistente com `tokens`**, depois da última
   `compaction` concluída e antes da fronteira de revert — a mesma regra de
   `lastAssistantWithUsage` que o app usa no indicador de contexto.
3. Soma `input + cache.read + cache.write + output` (prompt + resposta do passo).
   `reasoning` não entra: é cobrado, mas não fica na janela do próximo turno.
4. Divide por `limit.context` do **modelo daquela mensagem**
   (`data.location.model.list`). Se o modelo não estiver no catálogo, a linha
   mostra os tokens com `janela do modelo desconhecida` e `—` em vez de um
   percentual inventado. `contextLimit` nas options fixa um divisor explícito
   para esse caso (a linha aparece como `estimated`).

**Cores (regra fixa):**

| Percentual (arredondado) | Cor |
| --- | --- |
| `<= 60%` | verde `#4ac98b` |
| `61% – 90%` | laranja `#e5a54b` |
| `>= 91%` | vermelho `#e5484d` |

**Ranking e limite:**

- O card mostra no máximo **5 sessões** (`sessionsMax`). O corte é sempre pelas
  **maiores taxas de uso** — as sessões mais críticas nunca ficam de fora.
- O cabeçalho mostra `5 of 7` quando existem mais sessões do que as exibidas.
- O botão minimalista **↓/↑** inverte a apresentação: ↓ = maior → menor
  (padrão), ↑ = menor → maior. Ele reordena **as mesmas sessões** exibidas, não
  troca o conjunto.
- Sessões sem percentual (`—`, ainda sem uso ou janela desconhecida) ficam
  sempre por último, nas duas ordens.
- A sessão atual **nunca é escondida**: se ficar fora do top 5, entra no lugar
  da última colocada e assume sua posição pelo percentual.
- Desempate: atividade mais recente (`time.updated`).

### Ações por sessão (`/compact` e `/handoff`)

Cada linha tem dois botões minimalistas (ícones com tooltip), que agem **naquela
sessão**, mesmo que ela não esteja aberta na tela:

**`/compact`** (ícone de setas convergindo)
- Chama `session.compact()` do próprio app (com fallback para o comando
  `compact` do servidor), enfileirado para o próximo turno.
- Mostra um toast de carregamento e um `↻` no botão até o pedido ser aceito.
- A barra de contexto se atualiza sozinha quando a compactação conclui.

**`/handoff`** (ícone de saída para uma nova caixa)
1. Roda o comando **`handoff`** na sessão (`POST /api/session/:id/command`,
   `delivery: "queue"`), com `$ARGUMENTS` vazio — o comando deduz o escopo.
2. Espera a mensagem de usuário do comando aparecer e o **último passo do
   assistente terminar com a sessão idle** (até 10 min). É esse passo que grava
   o `HANDOFF.md`; abrir antes copiaria um arquivo velho.
3. Procura o caminho do `HANDOFF.md` nos inputs/metadados das ferramentas
   concluídas (`findHandoffPath`). Se achar, usa o caminho absoluto.
4. Abre uma **nova sessão (draft) na mesma pasta** da sessão original via
   `ctx.layout.draft({ server, directory, prompt })` — a sessão nova já nasce
   com o prompt colado, pronta para revisar e enviar.

Prompt padrão:

```
Continue o trabalho a partir de {handoff}.

Leia o arquivo, confirme o estado atual e siga os próximos passos.
```

`{handoff}` é trocado pelo caminho detectado (ou por `HANDOFF.md` se o agente
não gravou o arquivo). Personalize com a opção `handoffPrompt`.

Enquanto roda, o botão daquela sessão fica em `↻` e os dois botões ficam
desabilitados; um toast persistente acompanha. Erros (comando ausente, tempo
esgotado, falha do agente) aparecem em toast vermelho e não abrem a sessão.

A partir de 91% na sessão atual, o card também mostra
`⚠ Contexto da sessão atual em N% — compacte para liberar espaço.`
O anel do ícone usa a cor da sessão atual, então dá para perceber o risco sem
abrir o card. Sessões sem nenhum passo com tokens aparecem com `—` e barra
cinza (`no usage yet`).

---

## 5. Arquitetura

```
FONTE OFICIAL (3 linhas do card)
GET /api/experimental/usage/limits ── client.experimental.usage.limits()
        │  go.rolling / go.weekly / go.monthly → percent + resetsAt
        ▼
src/gui.tsx ───────────────────────────────┐
                                           │
MEDIÇÃO LOCAL (rodapé tokens/min)          │
session.step.ended                         │
        │  data.tokens = TokenUsage.Info    │
        ▼                                  │
src/index.ts ── TokenMeter ── ctx.storage  │
        │         • soma dos últimos 60 s   │
        │         • 12 buckets de 5 s       │
        ▼                                  │
src/rpc.ts ── RPC "token-limits.snapshot" ──► src/widget.tsx ── src/style.css
                                           │
CONTEXTO POR SESSÃO (novo)                 │
ctx.sessions.list() + current()            │
        │  server.data.message.list(id)     │
        │  server.data.model.list(location) │
        ▼                                  │
src/context.ts ── sessionRow() ────────────┤  (tokens/limite/%/cor)
                                           ├─ Slot "window.bottom" + Portal → card flutuante
                                           ├─ Panel "side"                 → versão dockada
                                           ├─ Command / MenuItem
                                           └─ Style (CSS isolado, prefixo tl-)
```

**Duas fontes, sem mistura:** as 3 linhas são 100% oficiais; o rodapé é 100%
local. `session.usage.updated` é ignorado porque traz totais cumulativos e
causaria duplicidade. `TokenUsage.Info` é somado inteiro:
`input + output + reasoning + cache.read + cache.write`.

O bloco **Context by session** é uma terceira leitura, também sem mistura: usa
as transcrições já sincronizadas pelo app (`Data` reativo) e o catálogo de
modelos do mesmo servidor. Nada é enviado ao Console e nenhum teto é inventado:
o divisor é o `limit.context` do modelo que gerou a última resposta. Se o
catálogo ainda não carregou, a linha mostra os tokens e `—` (ou usa
`contextLimit`, se você configurou um).

Se a leitura oficial falhar, o card **não inventa números**: mostra `—`, marca
os valores existentes como desatualizados (âmbar), exibe o erro e oferece `↻`
para recarregar. `src/windows.ts` (janelas de calendário) não é mais usado —
ficou apenas como referência histórica do erro corrigido.

---

## 6. Limitações conhecidas

- A API de plugins GUI do OpenCode é **experimental** (`./gui-experimental`) e
  pode mudar entre versões; o plugin foi escrito contra `@opencode/plugin` 2.2.7.
- Funciona no **Desktop / web**, não no TUI (não há hover nem sidebar no terminal).
- Os `% used` e os `Resets in` vêm da **API oficial**; o servidor local pode
  devolver um snapshot cacheado do Console — por isso o card mostra a idade do
  dado e permite recarregar (`↻`) ou abrir o Console (`›`).
- O histórico do medidor de tokens/min é guardado por `ctx.storage`; ao trocar
  de servidor, aquele medidor começa do zero (o rodapé mostra `—`).
- `pollMs` atualiza o rodapé a cada 1 s; `limitsTtlMs` (10 s) evita abusar do
  proxy remoto do Console.
- **Context by session** lista as sessões abertas em abas da shell (+ a sessão
  montada). Sessões que nunca foram abertas nesta janela não aparecem; a
  transcrição de cada uma é sincronizada uma vez, com até 3 tentativas.
- O percentual é uma estimativa de janela: `input + cache.read + cache.write +
  output` do último passo. Provedores que não reportam cache separam os valores
  de forma diferente; nesses casos o número pode variar alguns pontos do
  indicador nativo. Sessões compactadas recomeçam do passo seguinte à
  compactação.
- **Ações por sessão** só aparecem nas sessões abertas (as mesmas linhas do
  card). O `/handoff` exige `.opencode/commands/handoff.md` no projeto; sem ele
  o botão mostra um erro. O tempo máximo de espera é de 10 minutos — se o agente
  falhar ou travar, nada é aberto.
- O prompt da nova sessão é **texto**, colado no composer: o app não envia
  sozinho (você revisa e envia). O caminho do `HANDOFF.md` vem do input da
  ferramenta de escrita; se o agente escrever por outro meio, o prompt cita
  apenas `HANDOFF.md`.
