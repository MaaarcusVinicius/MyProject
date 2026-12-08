---
type: Database Table
title: "DAD-000005 - FINANCEIRO_FLUXO"
description: "Movimentacoes de fluxo dos titulos; deletada antes do registro principal em FINANCEIRO."
id: DAD-000005
tags: [siac-dbmanager, 07-banco-de-dados, dad, financeiro]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/Classe.MovimentoFinanceiro.pas
    title: "ExcluirRegistrosFinanceiro (511-519)"
---

# DAD-000005 - FINANCEIRO_FLUXO

## 1. Identificacao

| Campo | Valor |
|---|---|
| Objeto | `FINANCEIRO_FLUXO` |
| Colunas citadas | `EMPRESA_ID`, `DOCUMENTO_ID` |
| Protecao | NAO listada na whitelist RN-000002 -> entra em `TRUNCATE` na limpeza de movimento |
| Chave inferida | `(EMPRESA_ID, DOCUMENTO_ID)` para localizar os fluxos de um titulo |

## 2. Unica operacao (CONFIRMADO)

```sql
DELETE FROM FINANCEIRO_FLUXO
 WHERE EMPRESA_ID = :PEMPRESA_ID
   AND DOCUMENTO_ID = :PDOCUMENTO_ID
```

Executada **antes** de `DELETE FROM FINANCEIRO WHERE ROWID = :AROWID` dentro da mesma transacao (`Classe.MovimentoFinanceiro.pas:511-526`). Comentario no codigo: "Primeiro: remove os registros vinculados na tabela FINANCEIRO_FLUXO".

## 3. Achados

| ID | Achado |
|---|---|
| DERIVADO | A exclusao usa `(EMPRESA_ID, DOCUMENTO_ID)` em vez de `ROWID`/FK: se houver documentos duplicados entre empresas, o filtro pode remover fluxos alem do titulo alvo (**HIPOTESE**) |
| NAO ACESSIVEL | Estrutura completa, FK para `FINANCEIRO`, indices |
| NAO IDENTIFICADO | Outras colunas (valores, datas, tipo de fluxo) |

## 4. Evidencias

- `Classe.MovimentoFinanceiro.pas:511-519`, `:522-526`.
