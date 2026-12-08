---
type: Database Table
title: "DAD-000010 - PRODUTOS / PRODUTOS_EMPRESAS / ESTOQUES"
description: "Conjunto de objetos de produto e estoque usado apenas nas subconsultas de contagem da listagem de empresas."
id: DAD-000010
tags: [siac-dbmanager, 07-banco-de-dados, dad]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: dfm
    resource: ../../../Fontes/uViewMain.dfm
    title: "qryEmpresas.SQL.Strings (12016-12040)"
  - id: pr
    resource: ../../../Fontes/Principal.pas
    title: "Query legada (114-133)"
---

# DAD-000010 - PRODUTOS / PRODUTOS_EMPRESAS / ESTOQUES

## 1. Objetos e colunas

| Objeto | Colunas citadas |
|---|---|
| `PRODUTOS` | `PRODUTO_ID` |
| `PRODUTOS_EMPRESAS` | `PRODUTO_ID`, `EMPRESA_ID` |
| `ESTOQUES` | `EMPRESA_ID`, `ESTOQUE_ATUAL` |

Todos constam da whitelist RN-000002 (junto de `UNIDADES`, `CODIGO_BARRAS`, `LOTE_PRODUTO`, `SERIAIS`, `ITENS_GRADE`, `CORES`, `GRUPO_*`, etc.).

## 2. SQL de contagem (DFM, verbatim resumido)

```sql
(SELECT COUNT(*) FROM PRODUTOS PR, PRODUTOS_EMPRESAS PE
  WHERE PR.PRODUTO_ID = PE.PRODUTO_ID AND PE.EMPRESA_ID = E.EMPRESA_ID) QTD_PRODUTOS_EMPRESA,
(SELECT NVL(TRUNC(SUM(ESTOQUE_ATUAL),4),0) FROM ESTOQUES ET
  WHERE ET.EMPRESA_ID = E.EMPRESA_ID AND ET.ESTOQUE_ATUAL > 0) QTD_ESTOQUE_EMPRESA
```

`QTD_ESTOQUE_EMPRESA` e na verdade a **soma** das quantidades em estoque (TRUNC 4), nao uma contagem de registros - nome enganoso (**DERIVADO**).

## 3. Achados

| ID | Achado |
|---|---|
| BUG-039 | `Principal.pas:118-131` repete as subconsultas, mas `QTD_CADASTROS` sem filtro e sem `QTD_FUNCIONARIOS` |
| NAO IDENTIFICADO | Unidade de `ESTOQUE_ATUAL` e semantica de `TRUNC(...,4)` |
| NAO ACESSIVEL | Demais colunas e FKs |

## 4. Evidencias

- `uViewMain.dfm:12016-12040`; `Principal.pas:114-133`; `Classe.LimparMovimento.pas:121-136` (whitelist).
