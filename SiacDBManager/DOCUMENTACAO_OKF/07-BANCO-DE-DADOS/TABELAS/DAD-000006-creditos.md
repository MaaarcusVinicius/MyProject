---
type: Database Table
title: "DAD-000006 - CREDITOS"
description: "Creditos de clientes; consultados por empresa/periodo e removidos por TRUNCATE total ou DELETE por CREDITO_ID."
id: DAD-000006
tags: [siac-dbmanager, 07-banco-de-dados, dad, financeiro]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/Classe.MovimentoFinanceiro.pas
    title: "CarregarCreditosFinanceiro / ExcluirCreditosFinanceiro"
---

# DAD-000006 - CREDITOS

## 1. Identificacao

| Campo | Valor |
|---|---|
| Objeto | `CREDITOS` (alias `C`) |
| Colunas citadas | `CREDITO_ID`, `EMPRESA_ID`, `DATA_CADASTRO` |
| Protecao | NAO listada na whitelist -> tambem sujeita a `TRUNCATE` generico da limpeza |

## 2. Operacoes

| SQL | Origem |
|---|---|
| `SELECT C.CREDITO_ID FROM CREDITOS C WHERE C.EMPRESA_ID = :vEMPRESA_ID [AND C.DATA_CADASTRO BETWEEN :pDataIni AND :pDataFim] ORDER BY C.DATA_CADASTRO DESC` | `Classe.MovimentoFinanceiro.pas:311-327` |
| `TRUNCATE TABLE CREDITOS` (sem filtro) | `:603` |
| `DELETE FROM CREDITOS WHERE CREDITO_ID = :pCreditoID` | `:656` |

## 3. Achados

| ID | Achado |
|---|---|
| SEG-017 | Sem filtro, `TRUNCATE` ignora `vGbl_Empresa_id` e apaga creditos de todas as empresas |
| BUG-032 | `TRUNCATE` dentro de `IniciarTransacao`: COMMIT implicito, rollback ineficaz |
| BUG-031 | Quando o filtro esta desativado, a query recebe `'-- Filtro de data desativado'` como linha de SQL (`:325`) |
| BUG-033 | O loop filtrado deleta enquanto itera o proprio dataset |
| NAO ACESSIVEL | FK para `CREDITOS_MOVIMENTOS`, tipos, indices |

## 4. Evidencias

- `Classe.MovimentoFinanceiro.pas:300-333, 571-678`; `uViewMain.pas:1141-1183`.
