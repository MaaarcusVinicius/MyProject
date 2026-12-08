---
type: Controller
title: "DOC-000009 - TManagerTrocaEmpresa"
description: "Troca de CNPJ: gera UPDATE dinamico em todas as colunas EMPRESA_ID/SIAC_EMPRESA_ID/EMPRESA_ALTERACAO e salva o script em arquivo."
id: DOC-000009
tags: [siac-dbmanager, 04-elementos, doc, empresas]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/classe.ManagerTrocaEmpresas.pas
    title: "classe.ManagerTrocaEmpresas.pas (124 linhas)"
---

# DOC-000009 - TManagerTrocaEmpresa

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TManagerTrocaEmpresa = class` |
| Unidade | `classe.ManagerTrocaEmpresas` |
| Arquivo | `Fontes\classe.ManagerTrocaEmpresas.pas` |
| Declaracao | linhas 14-27 |
| Campos | `qry_TrocaEmpresa: TOraQuery`, `OraScriptTrocaEmpresa: TOraScript` |
| Usada por | `uViewMain.pas:1680, 1709` (botao "Troca Empresa") |

## 2. Finalidade

Substituir o CNPJ (`EMPRESA_ID`) antigo pelo novo em **todas** as tabelas/colunas relevantes do schema, gerando um `UPDATE` por par (tabela, coluna) descoberto no dicionario Oracle.

## 3. Membros

| Metodo | Decl./Impl. | Comportamento |
|---|---|---|
| `Create(AConnection)` | 20 / 36 | Cria query/script e define SQL padrao (45-67) |
| `Destroy` | 21 / 71 | Libera os 2 objetos |
| `Gerar(OldEmpresa, NewEmpresa)` | 23 / 78 | Bind `:pEMPRESA_ID` (antigo) e `:vEMPRESA_ID` (novo), abre query, copia scripts, **salva** em `C:\SiacDBManagerLogs\sqlExportObjetos.txt` (UTF-8) |
| `GetScripts` | 24 / 109 | Retorna `SQL.Text` |
| `Executar` | 25 / 115 | `TOraScript.Execute` (nao usado pela tela principal) |

## 4. SQL de geracao (linhas 45-67)

Tres blocos `UNION ALL` com `GROUP BY C.TABLE_NAME, C.COLUMN_NAME` e `C.COLUMN_NAME IN ('EMPRESA_ID','SIAC_EMPRESA_ID','EMPRESA_ALTERACAO')`:
1. tabelas normais (`NOT IN ('EMPRESAS','PROMOCOES')`, `NOT LIKE '%PARAMETRO%'`);
2. tabelas `%PARAMETRO%`;
3. tabela `EMPRESAS`.

Cada linha gerada: `UPDATE <tab> SET <col> = <novo> WHERE <col> = <antigo>;`.

## 5. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-013 | `if ... then` sem `begin/end`: a atribuicao de `vEMPRESA_ID` (linha 88) fica fora da guarda; `ParamByName` lanca excecao se o parametro nao existir | 86-88 |
| BUG-014 | `Gerar` salva em `C:\SiacDBManagerLogs\sqlExportObjetos.txt` **sem** `ForceDirectories` (diferente de `uViewMain`/`uViewOracleIMP`, que criam a pasta) | 101 |
| SEG-011 | Novo e antigo CNPJ concatenados literalmente no SQL gerado | 46-67 |
| DERIVADO | O manager e quase identico a `TScriptGeneratorTrocaEmpresa` (DOC-000016), que grava em `C:\sqlExportObjetos.txt` - duplicacao de codigo | comparar com `classe.uScriptGeneratorTrocaEmpresas.pas:99` |

## 6. Evidencias

- `classe.ManagerTrocaEmpresas.pas:45-67` (SQL), `:78-107` (Gerar/salvar), `:115-121` (Executar).
- `uViewMain.pas:1688-1714` - validacao do CNPJ (14 digitos), geracao com aspas literais e envio de e-mail.
