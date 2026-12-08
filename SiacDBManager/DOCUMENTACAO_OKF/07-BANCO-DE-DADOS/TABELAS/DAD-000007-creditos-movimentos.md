---
type: Database Table
title: "DAD-000007 - CREDITOS_MOVIMENTOS"
description: "Movimentacoes dos creditos; sempre removida antes de CREDITOS (TRUNCATE ou DELETE por CREDITO_ID)."
id: DAD-000007
tags: [siac-dbmanager, 07-banco-de-dados, dad, financeiro]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/Classe.MovimentoFinanceiro.pas
    title: "ExcluirCreditosFinanceiro (599-607, 650-658)"
---

# DAD-000007 - CREDITOS_MOVIMENTOS

## 1. Identificacao

| Campo | Valor |
|---|---|
| Objeto | `CREDITOS_MOVIMENTOS` |
| Coluna citada | `CREDITO_ID` |
| Protecao | NAO listada na whitelist RN-000002 |

## 2. Operacoes

| Modo | SQL | Origem |
|---|---|---|
| Sem filtro de data | `TRUNCATE TABLE CREDITOS_MOVIMENTOS` (executado primeiro, depois `TRUNCATE TABLE CREDITOS`) | `:599-604` |
| Com filtro | `DELETE FROM CREDITOS_MOVIMENTOS WHERE CREDITO_ID = :pCreditoID` (depois `DELETE FROM CREDITOS ...`) | `:650-658` |

Ordem explicita no codigo: primeiro a tabela de movimentos, depois a tabela mestre - compatível com uma FK `CREDITOS_MOVIMENTOS.CREDITO_ID -> CREDITOS.CREDITO_ID` (**DERIVADO**, nao confirmada).

## 3. Achados

| ID | Achado |
|---|---|
| BUG-032 | DDL (`TRUNCATE`) dentro de transacao |
| SEG-017 | Sem filtro, apaga movimentos de todas as empresas |
| NAO ACESSIVEL | Estrutura, FK, indices, volume |

## 4. Evidencias

- `Classe.MovimentoFinanceiro.pas:599-607`, `:650-658`.
