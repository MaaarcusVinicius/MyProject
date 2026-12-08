---
type: Business Rule
title: "RN-000004 - SQL dinamico de contagem de linhas"
description: "Constroi um UNION ALL de COUNT(*) por tabela nao protegida, filtra QTD_LINHAS > 0 e ordena por volume decrescente."
id: RN-000004
tags: [siac-dbmanager, 06-regras-de-negocio, rn, sql]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/Classe.LimparMovimento.pas
    title: "GerarSQLContagemTabelas (366-411) / CarregarTabelasComDados (414-518)"
---

# RN-000004 - SQL dinamico de contagem de linhas

## 1. Definicao

`GerarSQLContagemTabelas` executa `SELECT TABLE_NAME FROM USER_TABLES ORDER BY TABLE_NAME` e, para cada tabela cujo nome **nao** esteja em `FListaProtegidas`, acrescenta:

```sql
SELECT COUNT(*) AS QTD_LINHAS, '<TABELA>' AS TABELA FROM <TABELA> UNION ALL
```

O ultimo `UNION ALL` e removido por `Delete(Result, Length(Result) - 8, 9)` (`:406-407`). `CarregarTabelasComDados` embrulha o resultado:

```sql
SELECT TABELA, QTD_LINHAS FROM ( <UNION ALL> ) WHERE QTD_LINHAS > 0 ORDER BY QTD_LINHAS DESC
```

e popula um `TClientDataSet` com `TABELA` (string 200), `QTD_LINHAS` (integer) e `TIPO_ITEM` (`'SISTEMA'`).

## 2. Efeitos colaterais

- O SQL pode ficar **enorme** (uma linha por tabela do schema) e exige parse completo a cada analise.
- A consulta conta **todas as linhas da tabela**, sem filtro por `EMPRESA_ID`: a limpeza nao e por empresa, e da base inteira (**DERIVADO** de `:399-401`).
- `MaiorQtdLinhas`/`NomeMaiorTabela` (`:469-481`) localizam o maior volume e posicionam o grid nele (`:503-512`).

## 3. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-009 | `FListaProtegidas.IndexOf(Tabela)` sem `UpperCase/Trim`; lista personalizada ignorada nesta etapa | 398 |
| BUG-010 | `TClientDataSet`/`TDataSource` locais nunca liberados | 457, 458, 499-500 |
| BUG-043 | `Delete(Result, Length(Result) - 8, 9)` assume exatamente `'UNION ALL'` no fim, sem espaco/`sLineBreak`; `EndsWith('UNION ALL', True)` pode falhar por causa da quebra de linha | 406-407 |
| SEG-010 | Nome da tabela concatenado sem validacao | 400 |
| DERIVADO | `fnc_contar_registros_tabela` (`Classe.funcoes.pas:266-320`) e usada separadamente no duplo clique para recalcular uma tabela | `uViewMain.pas:2586` |

## 4. Evidencias

- `Classe.LimparMovimento.pas:366-411`, `:414-518`.
- `Classe.funcoes.pas:266-320`.
