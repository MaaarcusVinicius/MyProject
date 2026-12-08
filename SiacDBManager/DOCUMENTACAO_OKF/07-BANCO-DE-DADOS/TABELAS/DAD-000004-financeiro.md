---
type: Database Table
title: "DAD-000004 - FINANCEIRO"
description: "Titulos a receber/pagar; base da consulta filtrada, das alteracoes em lote e da exclusao por ROWID."
id: DAD-000004
tags: [siac-dbmanager, 07-banco-de-dados, dad, financeiro]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/Classe.MovimentoFinanceiro.pas
    title: "Consultas e updates (199-455, 457-568)"
---

# DAD-000004 - FINANCEIRO

## 1. Identificacao

| Campo | Valor |
|---|---|
| Objeto | `FINANCEIRO` (alias `F`) |
| Chave operacional | `ROWID` (usado em UPDATE/DELETE) |
| Protecao | **NAO** esta na whitelist: entra na limpeza de movimento (TRUNCATE) |

## 2. Colunas citadas

| Coluna | Uso |
|---|---|
| `EMPRESA_ID` | filtro obrigatorio `:vEMPRESA_ID` |
| `TIPO_CONTA` | `'CR'`/`'CP'` (RN-000013) |
| `TIPO_DOC` | exibido no grid |
| `CADASTRO_ID`, `COMPL_CADASTRO_ID` | outer join com `CADASTROS` |
| `DOCUMENTO_ID` | alteracao por prefixo/sufixo; chave de `FINANCEIRO_FLUXO` |
| `PEDIDO_ID` | limpo em lote (`SET = ''`) |
| `NOSSO_NUMERO` | limpo em lote (`SET = ''`) |
| `VLR_TITULO` | exibido |
| `STATUS` | `'A'`, `'B'`, `'C'`, `'D'`, `'P'` (semantica NAO IDENTIFICADA) |
| `DT_CADASTRAMENTO`, `DT_EMISSAO`, `DT_VENCTO`, `DT_BAIXA` | 4 tipos de periodo mutuamente exclusivos |
| `ROWID` | pseudocoluna usada como chave |

## 3. SQL principal (`Classe.MovimentoFinanceiro.pas:207-226`)

```sql
SELECT F.EMPRESA_ID, F.TIPO_CONTA, F.TIPO_DOC, F.CADASTRO_ID,
       F.COMPL_CADASTRO_ID AS COMPL,
       NVL(NVL(C.FANTASIA,C.RAZAO_SOCIAL),'CADASTRO NÃO ENCONTRADO') AS CLIENTE,
       F.DOCUMENTO_ID, F.PEDIDO_ID, F.VLR_TITULO, F.STATUS,
       trunc(F.DT_CADASTRAMENTO) as DT_CADASTRAMENTO,
       F.DT_EMISSAO, F.DT_VENCTO, F.DT_BAIXA, F.ROWID
  FROM FINANCEIRO F, CADASTROS C
 WHERE F.CADASTRO_ID = C.CADASTRO_ID (+)
   AND F.COMPL_CADASTRO_ID = C.COMPL_CADASTRO_ID (+)
   AND F.EMPRESA_ID = :vEMPRESA_ID
```

Acrescido dinamicamente de `AND F.TIPO_CONTA ...`, `AND F.STATUS ...`, `AND F.DT_<tipo> BETWEEN :pDataIni AND :pDataFim`, `ORDER BY F.DT_VENCTO`.

## 4. Operacoes de escrita

| SQL | Origem |
|---|---|
| `UPDATE FINANCEIRO F SET F.PEDIDO_ID = '' WHERE F.ROWID = :AROWID` | `:345` |
| `UPDATE FINANCEIRO F SET F.NOSSO_NUMERO = '' WHERE F.ROWID = :AROWID` | `:364` |
| `UPDATE FINANCEIRO F SET F.DOCUMENTO_ID = :PDOCUMENTO_ID WHERE F.ROWID = :AROWID` | `:400` |
| `DELETE FROM FINANCEIRO WHERE ROWID = :AROWID` | `:523` |

## 5. Achados

| ID | Achado |
|---|---|
| BUG-046 | Excecoes dos updates engolidas; transacao confirma mesmo com falha |
| BUG-038 | `SET = ''` em Oracle grava NULL (semantica NAO ACESSIVEL) |
| NAO IDENTIFICADO | Dominio de `STATUS` |

## 6. Evidencias

- `Classe.MovimentoFinanceiro.pas:199-297, 335-455, 457-568`.
