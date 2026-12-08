---
type: Controller
title: "DOC-000010 - TClasseMovimentoFinanceiro"
description: "Consulta, altera em lote e exclui titulos FINANCEIRO/FINANCEIRO_FLUXO e creditos CREDITOS/CREDITOS_MOVIMENTOS, com transacoes e barra de progresso."
id: DOC-000010
tags: [siac-dbmanager, 04-elementos, doc, financeiro]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/Classe.MovimentoFinanceiro.pas
    title: "Classe.MovimentoFinanceiro.pas (681 linhas)"
---

# DOC-000010 - TClasseMovimentoFinanceiro

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TClasseMovimentoFinanceiro = class` |
| Unidade | `Classe.MovimentoFinanceiro` |
| Arquivo | `Fontes\Classe.MovimentoFinanceiro.pas` |
| Declaracao | linhas 15-60 |
| Estado | `FCarregarMovimentoFinanceiro`, `FCarregarCreditoFinanceiro`, `class var FInstance`, 4 `TCheckBox`, 8 `TMaskEdit` (matriz `[0..3,0..1]`), `FRgModo`, `FRgStatus` |
| Padrao | **Singleton parcial** via `class var FInstance` para comportamentos de UI |

## 2. Finalidade

Concentrar o caso de uso "Tratar Movimento Financeiro": montar a consulta conforme filtros, aplicar alteracoes em lote ou excluir titulos, e gerenciar creditos (TRUNCATE total ou DELETE por periodo).

## 3. Membros

| Metodo | Decl./Impl. | Comportamento |
|---|---|---|
| `Create` / `Destroy` | 31 / 69, 32 / 76 | Cria 2 `TClasseBancoDados` |
| `InicializarComportamentos` (class) | 34 / 145 | Exige 4 checks + 8 masks; recria `FInstance`, liga `OnClick`, atualiza masks |
| `FinalizarComportamentos` (class) | 38 / 177 | Desliga handlers e libera `FInstance` |
| `ObterPeriodoSelecionado` (class) | 39 / 188 | Retorna `'CADASTRAMENTO'`/`'EMISSAO'`/`'VENCIMENTO'`/`'BAIXA'` |
| `HandleCheckBoxClick` / `AtualizarMaskEdits` / `AssignCheckHandlers` (privados) | 27-29 / 83-143 | Mutua exclusividade dos 4 checks e habilitacao dos pares de datas |
| `CarregarMovimentoFinanceiro` | 41 / 199 | `SELECT FINANCEIRO F, CADASTROS C (+)` com `ROWID`; filtros por tipo conta, status e periodo (um unico tipo de data) |
| `CarregarCreditosFinanceiro` | 55 / 300 | `SELECT CREDITO_ID FROM CREDITOS WHERE EMPRESA_ID = :vEMPRESA_ID`, opcionalmente `DATA_CADASTRO BETWEEN` |
| `LimparPedidoTitulos` | 45 / 335 | `UPDATE FINANCEIRO SET PEDIDO_ID = '' WHERE ROWID = :AROWID` |
| `LimparNossoNumero` | 46 / 354 | `UPDATE FINANCEIRO SET NOSSO_NUMERO = '' WHERE ROWID = :AROWID` |
| `AlterarDocumentoID` | 47 / 373 | Prefixo (`doc + ' ' + texto`) ou sufixo (`texto + ' ' + doc`) |
| `AplicarAlteracoesEmLote` | 50 / 410 | Transacao + loop sobre o dataset, chamando os 3 metodos acima conforme flags |
| `ExcluirRegistrosFinanceiro` | 54 / 457 | Confirmacao, transacao, `DELETE FINANCEIRO_FLUXO` (empresa+documento) e `DELETE FINANCEIRO` (ROWID), progresso com estimativa de tempo |
| `ExcluirCreditosFinanceiro` | 59 / 571 | Sem filtro: `TRUNCATE CREDITOS_MOVIMENTOS` + `TRUNCATE CREDITOS`; com filtro: `DELETE` por `CREDITO_ID` |

## 4. Filtros (linhas 230-294)

| Filtro | Indices | SQL |
|---|---|---|
| Tipo conta | 0 = `IN ('CR','CP')`; 1 = `'CR'`; 2 = `'CP'` | `AND F.TIPO_CONTA ...` |
| Status | 1 = `'A'`; 2 = `IN ('B','C')`; 3 = `'D'`; 4 = `'P'`; 0 = todos | `AND F.STATUS ...` |
| Periodo | indice 1 habilita; 4 checks mutuamente exclusivos; `Break` apos o primeiro par de datas valido | `AND F.DT_<tipo> BETWEEN :pDataIni AND :pDataFim` |

## 5. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-031 | `CarregarCreditosFinanceiro` com filtro desativado acrescenta `'-- Filtro de data desativado'` ao SQL (comentario SQL dentro da query) | 325 |
| BUG-032 | `TRUNCATE` (DDL, COMMIT implicito no Oracle) dentro de `IniciarTransacao`; `CancelarTransacao` nao desfaz | 597-607 |
| BUG-033 | `ExcluirCreditosFinanceiro` com filtro faz `Query.Next` no mesmo dataset usado para DELETE - risco de comportamento indefinido | 642-670 |
| TECH-011 | Comportamento de UI acoplado por posicao de arrays (4 checks, 8 masks) | 145-175 |
| DERIVADO | `FRgModo` declarado e usado em `HandleRadioModoClick`, mas nunca atribuido em `InicializarComportamentos` (recebe `rgStatus`) | 21-22, 162 |

## 6. Evidencias

- `Classe.MovimentoFinanceiro.pas:199-297` (consulta), `:300-333` (creditos), `:335-408` (updates), `:410-455` (lote), `:457-568` (exclusao), `:571-678` (creditos).
- `uViewMain.pas:1585-1651, 1897-1951` - chamadas da tela.
