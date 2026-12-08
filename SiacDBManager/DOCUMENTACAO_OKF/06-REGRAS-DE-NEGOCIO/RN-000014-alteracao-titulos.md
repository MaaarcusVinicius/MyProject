---
type: Business Rule
title: "RN-000014 - Alteracao em lote de titulos"
description: "Dentro de uma transacao, limpa PEDIDO_ID/NOSSO_NUMERO e/ou aplica prefixo/sufixo ao DOCUMENTO_ID de todos os registros exibidos."
id: RN-000014
tags: [siac-dbmanager, 06-regras-de-negocio, rn, financeiro]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/Classe.MovimentoFinanceiro.pas
    title: "LimparPedidoTitulos / LimparNossoNumero / AlterarDocumentoID / AplicarAlteracoesEmLote"
---

# RN-000014 - Alteracao em lote de titulos

## 1. Operacoes elementares

| Metodo | SQL | Validacao |
|---|---|---|
| `LimparPedidoTitulos(ARowID)` | `UPDATE FINANCEIRO F SET F.PEDIDO_ID = '' WHERE F.ROWID = :AROWID` | `Trim(ARowID) = ''` -> aviso |
| `LimparNossoNumero(ARowID)` | `UPDATE FINANCEIRO F SET F.NOSSO_NUMERO = '' WHERE F.ROWID = :AROWID` | idem |
| `AlterarDocumentoID(ARowID, ADocumentoAtual, ATextoAdicional, AModoTexto)` | `UPDATE FINANCEIRO F SET F.DOCUMENTO_ID = :PDOCUMENTO_ID WHERE F.ROWID = :AROWID` | `ARowID` e `ATextoAdicional` nao vazios |

`AModoTexto`: `0` => `ADocumentoAtual + ' ' + ATextoAdicional` (sufixo); `1` => `ATextoAdicional + ' ' + ADocumentoAtual` (prefixo); outro => mantem o original (`:391-396`).

> **Divergencia de rotulo (DERIVADO):** `btn_exemploDocumentoClick` (`uViewMain.pas:1466-1471`) chama indice `0` de "Prefixo" e `1` de "Sufixo", enquanto a classe faz o contrario. Ver TECH-028.

## 2. Orquestracao (`AplicarAlteracoesEmLote`, `:410-455`)

1. `IniciarTransacao()`; `ADataset.DisableControls`; `First`.
2. Para cada registro: le `ROWID` e `DOCUMENTO_ID`, e chama os 3 metodos conforme `ALimparPedido`, `ALimparNossoNumero`, `AAlterarDoc`.
3. `ConfirmarTransacao()` + `MessageDlg('Alteracoes aplicadas com sucesso a todos os registros exibidos.')`.
4. Em excecao: `CancelarTransacao()` + mensagem de erro.
5. `ADataset.EnableControls` ao final.

## 3. Validacoes na tela (`uViewMain.pas:1897-1951`)

- Dataset nao vazio;
- se `chk_alterarDocumentoID.Checked`, `edt_textDocumento.Text` obrigatorio;
- `MessageDlg('Aplicar as alteracoes definidas a todos os registros exibidos?', mtConfirmation, [mbYes, mbNo])`.
- Apos: `btn_processarFinanceiro.Click` (recarrega) + `Email.EnviarLogOperacao('Alteracao de Titulos Financeiro')`.

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| TECH-028 | Rotulos de prefixo/sufixo invertidos entre tela e classe | `uViewMain.pas:1467-1468` vs `:392-393` |
| BUG-046 | As 3 operacoes elementares capturam suas proprias excecoes com `MessageDlg` e **nao relancam**: a transacao externa confirma mesmo com UPDATEs que falharam | `:348-350, 367-369, 404-406` |
| DERIVADO | `SET ... = ''` em Oracle grava `NULL` (string vazia = NULL) - semantica a confirmar no banco real (**NAO ACESSIVEL**) | `:345, 364` |

## 5. Evidencias

- `Classe.MovimentoFinanceiro.pas:335-455`; `uViewMain.pas:1458-1475, 1897-1951`.
