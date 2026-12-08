---
type: Database Table
title: "DAD-000003 - FUNCIONARIOS"
description: "Funcionarios por empresa; protegido, contado na listagem e alvo de transferencia que nunca executa (BUG-012)."
id: DAD-000003
tags: [siac-dbmanager, 07-banco-de-dados, dad]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: mgr
    resource: ../../../Fontes/classe.ManagerDeleteEmpresa.pas
    title: "TransferirFuncionarios (134-157)"
  - id: dfm
    resource: ../../../Fontes/uViewMain.dfm
    title: "Contagem na query de empresas"
---

# DAD-000003 - FUNCIONARIOS

## 1. Identificacao

| Campo | Valor |
|---|---|
| Objeto | `FUNCIONARIOS` (alias `C`) |
| Colunas citadas | `EMPRESA_ID`, `ATIVO` |
| Protecao | whitelist RN-000002; excluida do DELETE do Manager (`NOT IN (..., 'FUNCIONARIOS')`) |

## 2. Operacoes

| Operacao | SQL | Origem |
|---|---|---|
| Contagem por empresa | `(SELECT COUNT(*) FROM FUNCIONARIOS C WHERE C.EMPRESA_ID = E.EMPRESA_ID) QTD_FUNCIONARIOS` | `uViewMain.dfm:12020` |
| Transferencia | `UPDATE FUNCIONARIOS C SET C.EMPRESA_ID = :vSetEmpresaID [, C.ATIVO = 'N'] WHERE C.EMPRESA_ID = :vEMPRESA_ID AND C.EMPRESA_ID IS NULL` | `classe.ManagerDeleteEmpresa.pas:139-148` |

## 3. Achado critico

**BUG-012:** a clausula `AND C.EMPRESA_ID IS NULL` contradiz `C.EMPRESA_ID = :vEMPRESA_ID`. Nenhuma linha satisfaz ambas as condicoes, portanto a transferencia de funcionarios **nunca ocorre**, embora a tela exiba "Transferencia de Funcionarios executada com sucesso" (`uViewMain.pas:1450`). A empresa excluida permanece com funcionarios orfaos (a menos que outra rotina externa os trate).

## 4. Lacunas

- `ATIVO = 'N'` e literal de dominio nao validado (**NAO IDENTIFICADO**).
- Nao ha `SELECT` de funcionarios alem da contagem.
- Tipos/PK/FK: **NAO ACESSIVEL**.

## 5. Evidencias

- `classe.ManagerDeleteEmpresa.pas:134-157`; `uViewMain.pas:1422-1456, 2904-2953`; `uViewMain.dfm:12020`.
