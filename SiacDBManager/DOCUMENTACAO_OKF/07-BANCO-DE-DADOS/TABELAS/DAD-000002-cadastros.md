---
type: Database Table
title: "DAD-000002 - CADASTROS"
description: "Cadastro de clientes/fornecedores; protegido contra TRUNCATE, transferido entre empresas e usado no join de FINANCEIRO e no relatorio."
id: DAD-000002
tags: [siac-dbmanager, 07-banco-de-dados, dad]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fin
    resource: ../../../Fontes/Classe.MovimentoFinanceiro.pas
    title: "Join FINANCEIRO/CADASTROS (207-226)"
  - id: rel
    resource: ../../../Fontes/unit_RelCadastros.dfm
    title: "qry_relCadastros.SQL (191+)"
---

# DAD-000002 - CADASTROS

## 1. Identificacao

| Campo | Valor |
|---|---|
| Objeto | `CADASTROS` (aliases `C`, `CAD`) |
| Protecao | whitelist RN-000002; **excluida** dos scripts de DELETE (`NOT IN ('CADASTROS', ...)`) |
| Chave inferida | `CADASTRO_ID` + `COMPL_CADASTRO_ID` (join composto com `FINANCEIRO`) |

## 2. Colunas citadas

`CADASTRO_ID`, `COMPL_CADASTRO_ID`, `FANTASIA`, `RAZAO_SOCIAL`, `EMPRESA_ID`, `SITUACAO`, `CODIGO_CLIENTE`, `ENDERECO_FAT`, `BAIRRO_FAT`, `CIDADE_FAT_ID`, `CEP_FAT`, `DDD_FAT` (colunas de faturamento aparecem no SQL do relatorio, `unit_RelCadastros.dfm:191+`).

## 3. Operacoes

| Operacao | SQL | Origem |
|---|---|---|
| Contagem por empresa | `(SELECT COUNT(*) FROM CADASTROS C WHERE C.EMPRESA_ID = E.EMPRESA_ID)` | `uViewMain.dfm:12018` |
| Contagem global (legada) | `(SELECT COUNT(*) FROM CADASTROS C)` | `Principal.pas:118` (BUG-039) |
| Join com financeiro | `F.CADASTRO_ID = C.CADASTRO_ID (+) AND F.COMPL_CADASTRO_ID = C.COMPL_CADASTRO_ID (+)` | `Classe.MovimentoFinanceiro.pas:224-225` |
| Transferencia | `UPDATE CADASTROS C SET C.EMPRESA_ID = :vSetEmpresaID [, C.SITUACAO = 'Inativo'] WHERE C.EMPRESA_ID = :vEMPRESA_ID` | `classe.ManagerDeleteEmpresa.pas:115-124` |
| Relatorio | `SELECT CAD.CADASTRO_ID, ... CIF.NOME AS CIDADE_FAT_NOME ...` | `unit_RelCadastros.dfm:191+` |

## 4. Achados

| ID | Achado |
|---|---|
| BUG-039 | Contagem sem filtro de empresa na tela legada |
| SEG-011 | `EMPRESA_ID` e `SITUACAO` sao literais de dominio nao validados |
| NAO IDENTIFICADO | Valores possiveis de `SITUACAO` (apenas `'Inativo'` aparece no codigo) |
| NAO ACESSIVEL | FK reais, indices e volume |

## 5. Evidencias

- `Classe.MovimentoFinanceiro.pas:207-226`; `classe.ManagerDeleteEmpresa.pas:109-132`; `uViewMain.dfm:12018`; `unit_RelCadastros.dfm:191+`.
