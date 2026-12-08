# Instalar o plugin `opencode-token-limits` — guia para agente OpenCode

Você é um agente rodando no OpenCode Desktop. Siga os passos na ordem.
**Não precisa compilar nada**: o bundle `dist/gui-experimental.cjs` já vem pronto.

## O que é

Plugin de interface do OpenCode Desktop:

- Card **Limits** (Rolling / Weekly / Monthly), lido da API oficial
  `/api/experimental/usage/limits` — a mesma fonte do Console.
- Rodapé **tokens/min** medido localmente.
- **Context by session**: até 5 sessões com % de contexto usado (verde/laranja/vermelho).
- Botões por sessão: **`/compact`** e **`/handoff`** (este abre uma nova sessão na
  mesma pasta com o prompt já colado).

## Conteúdo do pacote

```text
opencode-token-limits/   -> o plugin (copiar a pasta inteira)
commands/handoff.md      -> o comando /handoff que o botão do card dispara
```

## Passo 1 — copiar o plugin

Windows (PowerShell):

```powershell
$dst = "$env:USERPROFILE\.config\opencode\plugins\opencode-token-limits"
New-Item -ItemType Directory -Force -Path $dst | Out-Null
Copy-Item ".\opencode-token-limits\*" $dst -Recurse -Force
```

macOS / Linux:

```bash
mkdir -p ~/.config/opencode/plugins/opencode-token-limits
cp -R ./opencode-token-limits/. ~/.config/opencode/plugins/opencode-token-limits/
```

## Passo 2 — instalar a dependência (sem compilar)

```powershell
cd "$env:USERPROFILE\.config\opencode\plugins\opencode-token-limits"
npm install --omit=dev
```

Só o pacote `@opencode/plugin` precisa existir. `npm run build` **não** é necessário.

## Passo 3 — registrar na config GLOBAL

A GUI do Desktop **só carrega plugins declarados na config global**
(`%USERPROFILE%\.config\opencode\opencode.jsonc` ou `~/.config/opencode/opencode.jsonc`).
Adicione a entrada em `plugins` (mantendo as que já existirem):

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

## Passo 4 — instalar o comando `/handoff` no projeto

Copie `commands/handoff.md` para a pasta de comandos do projeto que vai usar o card:

```powershell
$proj = "C:\caminho\do\projeto"
New-Item -ItemType Directory -Force -Path "$proj\.opencode\commands" | Out-Null
Copy-Item ".\commands\handoff.md" "$proj\.opencode\commands\handoff.md" -Force
```

O `/compact` funciona sem esse arquivo; o botão **`/handoff`** mostra erro se ele
não existir.

## Passo 5 — verificar

1. Reinicie o OpenCode Desktop.
2. Rode:

   ```powershell
   opencode api get /api/plugin
   ```

   Deve listar `token-limits` com `server`, `rpc` e `gui` ativos.
3. Na janela: ícone de **gauge** no canto superior direito.
   Passe o mouse para abrir, clique para fixar, `Esc` fecha.
   Atalho: `mod+shift+u`. Também aparece como **Limits** na paleta de comandos.

## Erros comuns

| Sintoma | Causa | Correção |
| --- | --- | --- |
| Plugin não aparece em `/api/plugin` | Entrada só no config do projeto | Mova para `~/.config/opencode/opencode.jsonc` |
| Card não abre / GUI antiga | `dist/gui-experimental.cjs` ausente | Recopie a pasta `dist/` |
| Botão `/handoff` dá erro | Comando não existe no projeto | Passo 4 |
| Erro de versão em `@opencode/plugin` | App mais novo que o bundle | `npm install @opencode/plugin@<versão do app> && npm run build` |
| Números do card errados | Snapshot cacheado do Console | Clique em `↻` no card |

## Opções (todas opcionais)

| Opção | Padrão | Efeito |
| --- | --- | --- |
| `top` / `right` | `52` / `16` | Posição do ícone/card (px) |
| `pollMs` | `1000` | Atualização do rodapé (mín. 250) |
| `limitsTtlMs` | `10000` | Releitura da API oficial (mín. 1000) |
| `subtitle` | `"When your Go usage resets"` | Texto sob o título |
| `sessions` | `true` | Liga/desliga **Context by session** |
| `sessionsMax` | `5` | Máximo de sessões no card (1–20) |
| `contextLimit` | — | Divisor fixo só quando o modelo não está no catálogo |
| `handoffPrompt` | `Continue o trabalho a partir de {handoff}. …` | Prompt da sessão nova |

## Requisitos

- OpenCode Desktop **2.2.7+** (a API de plugins GUI é experimental).
- **Não** funciona no TUI (não há hover nem sidebar no terminal).
- Node 18+ apenas se for recompilar.
