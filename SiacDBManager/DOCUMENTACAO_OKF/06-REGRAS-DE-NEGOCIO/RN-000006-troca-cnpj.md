---
type: Business Rule
title: "RN-000006 - Troca de CNPJ da empresa"
description: "Novo CNPJ deve ter 14 digitos e ser diferente do atual; UPDATE dinamico atinge EMPRESA_ID, SIAC_EMPRESA_ID e EMPRESA_ALTERACAO."
id: RN-000006
tags: [siac-dbmanager, 06-regras-de-negocio, rn, empresas]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/uViewMain.pas
    title: "btn_trocandoEmpresasClick (1678-1803)"
  - id: mgr
    resource: ../../Fontes/classe.ManagerTrocaEmpresas.pas
    title: "SQL de geracao (45-67)"
---

# RN-000006 - Troca de CNPJ da empresa

## 1. Validacoes (CONFIRMADO)

| # | Condicao | Codigo | Resultado |
|---:|---|---|---|
| 1 | `fnc_sonumeros(medt_cpf_cnpj.Text) <> ''` e `Length = 14` | `uViewMain.pas:1688-1690` | Caso contrario: modal "O NOVO CNPJ ESTA VAZIO OU INCOMPLETO" + `SetFocus` |
| 2 | `newEmpresa_id <> vEmpresa_id` | `:1696-1707` | Caso contrario: modal "O CNPJ INSERIDO E IGUAL AO SELECIONADO" + `Exit` |
| 3 | Empresa selecionada + conexao | RN-000001 (via action) | redirecionamento |

> Nao ha validacao de **digito verificador** de CNPJ: apenas contagem de digitos (`fnc_sonumeros`, `Classe.funcoes.pas:165-180`). **Classificacao:** CONFIRMADO.

## 2. Colunas e tabelas alvo

`COLS C, USER_TABLES T` com `C.COLUMN_NAME IN ('EMPRESA_ID','SIAC_EMPRESA_ID','EMPRESA_ALTERACAO')`, `GROUP BY C.TABLE_NAME, C.COLUMN_NAME`, em 3 blocos:
1. `NOT IN ('EMPRESAS','PROMOCOES')` e `NOT LIKE '%PARAMETRO%'`;
2. `LIKE '%PARAMETRO%'`;
3. `IN ('EMPRESAS')`.

Comando gerado: `UPDATE <tab> SET <col> = <novo> WHERE <col> = <antigo>;`.

## 3. Pos-condicoes

`vGbl_Empresa_id := newEmpresa_id` (`uViewMain.pas:1751`), atualizacao do grid, limpeza de globais/edits, e-mail de log e retorno a aba 0.

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| **BUG-040** | Valida os **digitos** (`fnc_sonumeros`), mas grava `medt_cpf_cnpj.Text` **com mascara** | 1688, 1694, 1714 |
| SEG-011 | Literais (antigo/novo) concatenados no SQL final, entre aspas fornecidas pela tela | `ManagerTrocaEmpresas.pas:46-67` |
| BUG-038 | Sem transacao | `uViewMain.pas:1741-1748` |
| DERIVADO | `EMPRESA_ALTERACAO` e atualizada com o novo CNPJ onde o valor era o antigo - semantica desconhecida (**NAO IDENTIFICADO**) | `ManagerTrocaEmpresas.pas:47` |
| DERIVADO | `EMPRESAS` e atualizada no bloco 3 (troca a propria PK da empresa) | `:64-65` |

## 5. Evidencias

- `uViewMain.pas:1678-1803`; `classe.ManagerTrocaEmpresas.pas:45-67, 78-107`; `classe.uScriptGeneratorTrocaEmpresas.pas:43-65` (fluxo legado identico).
