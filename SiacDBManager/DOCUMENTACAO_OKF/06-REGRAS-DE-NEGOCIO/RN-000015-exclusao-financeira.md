---
type: Business Rule
title: "RN-000015 - Exclusao de titulos e creditos"
description: "Titulos: DELETE em 2 passos (FINANCEIRO_FLUXO -> FINANCEIRO) por ROWID com transacao. Creditos: TRUNCATE total ou DELETE por CREDITO_ID."
id: RN-000015
tags: [siac-dbmanager, 06-regras-de-negocio, rn, financeiro]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/Classe.MovimentoFinanceiro.pas
    title: "ExcluirRegistrosFinanceiro (457-568) / ExcluirCreditosFinanceiro (571-678)"
---

# RN-000015 - Exclusao de titulos e creditos

## 1. Titulos (`ExcluirRegistrosFinanceiro`, 457-568)

Pre-condicao: dataset nao vazio; confirmacao modal (`fnc_criar_menssagem('EXCLUIR TITULOS', ... 'ERRO')`), `Abort` se negado.

Para cada registro com `ROWID`, `EMPRESA_ID` e `DOCUMENTO_ID` nao vazios:

```sql
DELETE FROM FINANCEIRO_FLUXO
 WHERE EMPRESA_ID = :PEMPRESA_ID AND DOCUMENTO_ID = :PDOCUMENTO_ID;
DELETE FROM FINANCEIRO WHERE ROWID = :AROWID;
```

Envolto em `IniciarTransacao`/`ConfirmarTransacao` (ou `CancelarTransacao` em excecao). `TProgressHelper` com `Contador`, `Elapsed`, `EstimatedTotalSecs`, `Percentual` e `UpdateCaption` (`:530-549`).

## 2. Creditos (`ExcluirCreditosFinanceiro`, 571-678)

| Modo | Comando |
|---|---|
| `FiltroData = False` | Confirmacao "excluir TODOS os creditos" -> `TRUNCATE TABLE CREDITOS_MOVIMENTOS` -> `TRUNCATE TABLE CREDITOS` (2 passos de progresso) |
| `FiltroData = True` | `CarregarCreditosFinanceiro` com `DATA_CADASTRO BETWEEN :pDataIni AND :pDataFim`; para cada `CREDITO_ID`: `DELETE FROM CREDITOS_MOVIMENTOS WHERE CREDITO_ID = :pCreditoID` -> `DELETE FROM CREDITOS WHERE CREDITO_ID = :pCreditoID` |

## 3. Achados

| ID | Achado | Linha |
|---|---|---|
| **BUG-032** | `TRUNCATE` dentro de transacao e illusorio (DDL com COMMIT implicito) | 597-607 |
| SEG-017 | Sem filtro, o TRUNCATE **ignora `vGbl_Empresa_id`** e apaga creditos de todas as empresas | 599-604 |
| BUG-033 | Loop de exclusao filtrada itera e deleta no mesmo `TOraQuery` | 626-670 |
| BUG-047 | `ExcluirCreditosFinanceiro` com filtro nao tem `try..except` externo: uma falha no `Progress.Start`/`Query.Open` cai no `finally` sem `CancelarTransacao` | 580-677 |
| DERIVADO | `FINANCEIRO_FLUXO` e deletado por `(EMPRESA_ID, DOCUMENTO_ID)`, nao por `ROWID` - pode remover fluxos de documento duplicado em outra empresa (**HIPOTESE**) | 512-519 |

## 4. Evidencias

- `Classe.MovimentoFinanceiro.pas:457-568, 571-678`; `uViewMain.pas:1141-1183, 1328-1354`.
