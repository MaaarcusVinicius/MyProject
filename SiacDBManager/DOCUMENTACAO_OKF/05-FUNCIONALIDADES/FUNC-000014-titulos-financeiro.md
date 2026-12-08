---
type: Feature
title: "FUNC-000014 - Tratamento de titulos financeiros"
description: "Consulta FINANCEIRO por tipo/status/periodo e aplica alteracoes em lote ou exclusao com transacao e barra de progresso."
id: FUNC-000014
tags: [siac-dbmanager, 05-funcionalidades, func, financeiro]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/uViewMain.pas
    title: "btn_processarFinanceiroClick / btn_alterarTitulosClick / btn_excluirFinanceiroClick"
  - id: cls
    resource: ../../Fontes/Classe.MovimentoFinanceiro.pas
    title: "Classe.MovimentoFinanceiro.pas"
---

# FUNC-000014 - Tratamento de titulos financeiros

## 1. Identificacao

| Campo | Valor |
|---|---|
| Modulo | Financeiro e creditos |
| Pontos de entrada | `btn_processarFinanceiroClick` (`uViewMain.pas:1585`), `btn_alterarTitulosClick` (`:1897`), `btn_excluirFinanceiroClick` (`:1328`) |
| Classe | [DOC-000010](../04-ELEMENTOS/CLASSES/DOC-000010-tclassemovimentofinanceiro.md) |
| Regras | [RN-000013](../06-REGRAS-DE-NEGOCIO/RN-000013-filtros-financeiro.md), [RN-000014](../06-REGRAS-DE-NEGOCIO/RN-000014-alteracao-titulos.md), [RN-000015](../06-REGRAS-DE-NEGOCIO/RN-000015-exclusao-financeira.md) |
| Tela | [FORM-000001](../09-INTERFACES-VISUAIS/FORMULARIOS/FORM-000001-uviewmain.md), aba 5 `PageTratarFinanceiro` |
| E-mail | `Email.EnviarLogOperacao('Exclusao de titulos Financeiro')` / `'Alteracao de Titulos Financeiro'` |

## 2. Consulta (`CarregarMovimentoFinanceiro`, 199-297)

`SELECT` em `FINANCEIRO F, CADASTROS C` com outer join antigo `(+)`; colunas: `EMPRESA_ID`, `TIPO_CONTA`, `TIPO_DOC`, `CADASTRO_ID`, `COMPL`, `CLIENTE` (`NVL(NVL(C.FANTASIA,C.RAZAO_SOCIAL),'CADASTRO NAO ENCONTRADO')`), `DOCUMENTO_ID`, `PEDIDO_ID`, `VLR_TITULO`, `STATUS`, 4 datas, `ROWID`. Filtros: `EMPRESA_ID = :vEMPRESA_ID`, tipo conta, status e periodo (um unico tipo de data, veja RN-000013). `ORDER BY F.DT_VENCTO`.

## 3. Modos de operacao

`rg_filtroDeletarAlterar`:
- **0 = Deletar Movimento** -> habilita `btn_excluirFinanceiro` (vermelho), desabilita `btn_alterarTitulos`.
- **1 = Alterar Movimento** -> habilita `btn_alterarTitulos` (verde) e `grp_alterarTitulos`.

### Alterar em lote
`AplicarAlteracoesEmLote` (`:410`): transacao + loop sobre o dataset; conforme checkboxes:
- `LimparPedidoTitulos` -> `UPDATE FINANCEIRO SET PEDIDO_ID = '' WHERE ROWID = :AROWID`;
- `LimparNossoNumero` -> `UPDATE ... NOSSO_NUMERO = ''`;
- `AlterarDocumentoID` -> prefixo/sufixo de `edt_textDocumento.Text` no `DOCUMENTO_ID`.
Validacao: texto adicional obrigatorio; confirmacao `MessageDlg`. Exemplo visual em `btn_exemploDocumentoClick` (`:1458`) com `doc_original = '1234/01E'`.

### Excluir
`ExcluirRegistrosFinanceiro` (`:457`): confirmacao modal, transacao, para cada registro `DELETE FROM FINANCEIRO_FLUXO WHERE EMPRESA_ID = ... AND DOCUMENTO_ID = ...` e `DELETE FROM FINANCEIRO WHERE ROWID = ...`; progresso com estimativa de tempo restante (`Elapsed/Contador * Total`).

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-017 | `ConsultaFinan.Free` comentado (vazamento por clique em "Processar") | `:1618` |
| BUG-031 | Comentario SQL `'-- Filtro de data desativado'` inserido na query de creditos | `Classe.MovimentoFinanceiro.pas:325` |
| TECH-011 | Filtros de periodo dependem de `FInstance` e de arrays posicionais | `:248-291` |
| DERIVADO | `btn_infTelaClick` (`:1514`) apenas mostra aviso de irreversibilidade | - |
| SEG-004 | Sem verificacao de permissao | - |

## 5. Evidencias

- `uViewMain.pas:1328-1354`, `:1458-1475`, `:1585-1651`, `:1897-1951`, `:2173-2218`.
- `Classe.MovimentoFinanceiro.pas:199-297, 335-455, 457-568`.
