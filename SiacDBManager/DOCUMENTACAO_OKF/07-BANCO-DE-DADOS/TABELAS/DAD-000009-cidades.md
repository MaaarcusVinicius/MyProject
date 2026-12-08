---
type: Database Table
title: "DAD-000009 - CIDADES"
description: "Join com EMPRESAS e CADASTROS para nome da cidade e estado; usado no detalhe da empresa e no relatorio."
id: DAD-000009
tags: [siac-dbmanager, 07-banco-de-dados, dad]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/Classe.ConsultaEmpresa.pas
    title: "SELECT EMPRESAS E, CIDADES CI (93-113)"
  - id: rel
    resource: ../../../Fontes/unit_RelCadastros.dfm
    title: "qry_relCadastros (191+)"
---

# DAD-000009 - CIDADES

## 1. Identificacao

| Campo | Valor |
|---|---|
| Objeto | `CIDADES` (aliases `CI`, `CIF`) |
| Colunas citadas | `CIDADE_ID`, `NOME`, `ESTADO_ID` |
| Protecao | whitelist RN-000002 |

## 2. Joins

| SQL | Origem |
|---|---|
| `FROM EMPRESAS E, CIDADES CI WHERE E.CIDADE_ID = CI.CIDADE_ID AND E.EMPRESA_ID = :vEMPRESA_ID` | `Classe.ConsultaEmpresa.pas:111-113` |
| `CIF.NOME AS CIDADE_FAT_NOME, CIF.ESTADO_ID AS ESTADO_FAT_ID` (join com `CADASTROS.CIDADE_FAT_ID`) | `unit_RelCadastros.dfm:191+` |

O valor de `CI.NOME` preenche `edt_NOME_CIDADE` e `CI.ESTADO_ID` preenche `edt_ESTADO_ID` (`:156-157`).

## 3. Achados

| ID | Achado |
|---|---|
| DERIVADO | Join **inner** em `Classe.ConsultaEmpresa`: se `CIDADE_ID` nao existir em `CIDADES`, a empresa nao e exibida no detalhe (sem outer join) |
| NAO ACESSIVEL | PK, FK para `ESTADOS`, volume |

## 4. Evidencias

- `Classe.ConsultaEmpresa.pas:103, 111-113, 156-157`; `unit_RelCadastros.dfm:191+`.
