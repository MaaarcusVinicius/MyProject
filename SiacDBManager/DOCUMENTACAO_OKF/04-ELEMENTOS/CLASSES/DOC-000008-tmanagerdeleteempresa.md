---
type: Controller
title: "DOC-000008 - TManagerDeleteEmpresa"
description: "Exclusao de empresa: gera DELETE dinamico por dicionario, valida EMPRESA_PADRAO e transfere cadastros/funcionarios."
id: DOC-000008
tags: [siac-dbmanager, 04-elementos, doc, empresas]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/classe.ManagerDeleteEmpresa.pas
    title: "classe.ManagerDeleteEmpresa.pas (202 linhas)"
---

# DOC-000008 - TManagerDeleteEmpresa

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TManagerDeleteEmpresa = class` |
| Unidade | `classe.ManagerDeleteEmpresa` |
| Arquivo | `Fontes\classe.ManagerDeleteEmpresa.pas` |
| Declaracao | linhas 10-36 |
| Campos | `qry_deletandoEmpresas: TOraQuery`, `OraScriptDeletandoEmpresa: TOraScript`, 3 `TClasseBancoDados` |
| Usada por | `uViewMain.pas:1025, 1039` (exclusao), `:1388, 1402` (transferencia de cadastros), `:1424, 1438` (funcionarios) |

## 2. Finalidade

Versao "manager" (usada pela tela principal) do gerador de exclusao de empresa: alem do `DELETE` dinamico, oferece validacao da empresa padrao e transferencia de cadastros/funcionarios para outra empresa antes da exclusao.

## 3. Membros

| Metodo | Decl./Impl. | Comportamento |
|---|---|---|
| `Create(AConnection)` | 20 / 42 | Cria 3 wrappers (usando `DmModule.orsConexao` **global**, nao o parametro) e define SQL de geracao (55-73) |
| `Destroy` | 21 / 76 | Libera 5 objetos |
| `Gerar(AEmpresaID)` | 23 / 86 | Bind `:pEMPRESA_ID`, abre query, copia cada `SCRIPT` para `OraScriptDeletandoEmpresa.SQL` |
| `GetScripts` | 24 / 104 | Retorna `SQL.Text` |
| `Executar` | 25 / 193 | `TOraScript.Execute` (nao usado pela tela principal, que executa linha a linha) |
| `TransferirCadastros(SetEmpresaId, AEmpresaID, DesativarCadastros)` | 29 / 109 | `UPDATE CADASTROS SET EMPRESA_ID = :vSetEmpresaID [, SITUACAO = 'Inativo'] WHERE EMPRESA_ID = :vEMPRESA_ID` |
| `TransferirFuncionarios(...)` | 32 / 134 | `UPDATE FUNCIONARIOS SET EMPRESA_ID = :vSetEmpresaID [, ATIVO = 'N'] WHERE EMPRESA_ID = :vEMPRESA_ID AND C.EMPRESA_ID IS NULL` |
| `ValidarEmpresaPadrao(AEmpresaID)` | 27 / 159 | Se `EMPRESA_PADRAO.EMPRESA_ID` = empresa excluida, seta para `SELECT EMPRESA_ID FROM EMPRESAS WHERE <> :pEMPRESA_ID AND ROWNUM = 1` |

## 4. SQL de geracao (linhas 55-73)

Tres blocos `UNION ALL` sobre `COLS C, USER_TABLES T` com `COLUMN_NAME IN ('EMPRESA_ID','SIAC_EMPRESA_ID')`:
1. tabelas normais, excluindo `CADASTROS`, `EMPRESAS`, `PROMOCOES`, `FUNCIONARIOS` e `%PARAMETRO%`;
2. tabelas `%PARAMETRO%`;
3. tabela `EMPRESAS`.

O valor de `:pEMPRESA_ID` e concatenado **dentro do texto SQL** (a tela passa `'''' + vEmpresa_id + ''''`), nao como bind no comando final - ver SEG-011.

## 5. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-012 | `TransferirFuncionarios` tem `WHERE ... AND C.EMPRESA_ID IS NULL` - condicao contraditoria, nunca atualiza nenhuma linha | 148 |
| BUG-013 | `Create` ignora `AConnection` e usa `DmModule.orsConexao` global | 45-47 |
| BUG-027 | `Executar` nao e usado pela tela (que executa cada script com `OraScriptDeletandoEmpresa` do form) | 193-199 |
| SEG-011 | Concatenacao de `EMPRESA_ID` literal no SQL gerado | 56-73 |
| DERIVADO | `ValidarEmpresaPadrao` escolhe "a primeira empresa" sem criterio (comentario explicito em `uViewMain.pas:1070-1075`) | 177-188 |

## 6. Evidencias

- `classe.ManagerDeleteEmpresa.pas:55-73` (SQL), `:86-102` (Gerar), `:109-157` (transferencias), `:159-190` (empresa padrao).
- `uViewMain.pas:1077` - chamada de `ValidarEmpresaPadrao` antes do loop de execucao.
