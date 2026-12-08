---
type: Feature
title: "FUNC-000005 - Exclusao de empresa"
description: "Gera DELETE dinamico em todas as tabelas com coluna de empresa, valida EMPRESA_PADRAO e executa com confirmacao irreversivel."
id: FUNC-000005
tags: [siac-dbmanager, 05-funcionalidades, func]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/uViewMain.pas
    title: "btn_deletandoEmpresasClick (1023-1129)"
  - id: mgr
    resource: ../../Fontes/classe.ManagerDeleteEmpresa.pas
    title: "classe.ManagerDeleteEmpresa.pas"
---

# FUNC-000005 - Exclusao de empresa

## 1. Identificacao

| Campo | Valor |
|---|---|
| Modulo | Manutencao de empresa |
| Ponto de entrada | `btn_deletandoEmpresasClick` (`uViewMain.pas:1023`) / aba 3 |
| Classe | [DOC-000008](../04-ELEMENTOS/CLASSES/DOC-000008-tmanagerdeleteempresa.md) (e [DOC-000014](../04-ELEMENTOS/CLASSES/DOC-000014-tscriptgeneratordeleteempresas.md) na tela legada) |
| Regras | [RN-000005](../06-REGRAS-DE-NEGOCIO/RN-000005-confirmacao.md), [RN-000007](../06-REGRAS-DE-NEGOCIO/RN-000007-exclusao-empresa.md) |
| E-mail | `Email.EnviarLogOperacao('Deleta Empresa')` (`:1098`) |

## 2. Pre-condicoes

`ValidaAtivacaoProcedimentos` (`:1034`): empresa selecionada (`vGbl_Empresa_id`) e `DmModule.StatusConectado`.

## 3. Fluxo

1. `TManagerDeleteEmpresa.Create(DmModule.orsConexao)` + `Gerar('''' + vGbl_Empresa_id + '''')`.
2. Scripts = `DELETE FROM <tab> WHERE <col> = '<id>';` para `EMPRESA_ID`/`SIAC_EMPRESA_ID`, excluindo `CADASTROS`, `EMPRESAS`, `PROMOCOES`, `FUNCIONARIOS` e `%PARAMETRO%` (mais blocos para `%PARAMETRO%` e `EMPRESAS`).
3. Preview em `TProgressHelper`.
4. Confirmacao modal "DESEJA REALMENTE EXCLUIR ESTA EMPRESA? ESTA ACAO NAO PODERA SER REVERTIDA."
5. **`ValidarEmpresaPadrao(vGbl_Empresa_id)`** - se a empresa excluida for a padrao, escolhe outra com `ROWNUM = 1`.
6. Loop de `OraScriptDeletandoEmpresa.Execute` linha a linha.
7. Mensagem de sucesso + e-mail + salvamento opcional `C:\SiacDBManagerLogs\sqlExport_DeleteEmpresa.txt`.
8. `AtualizarTelaEmpresas`, `LimparVariaveisGlobais`, limpa edits da aba e volta para aba 0.

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-038 | Sem transacao (falha parcial irreversivel) | 1081-1087 |
| SEG-011 | SQL final com literal concatenado | `ManagerDeleteEmpresa.pas:56-73` |
| BUG-028 | Fluxo equivalente na tela legada usa `Principal.frmPrincipal` nao instanciado | `unit_empresasDados.pas:180, 350` |
| DERIVADO | `CADASTROS` e `FUNCIONARIOS` nao sao deletados: dependem de [FUNC-000006](FUNC-000006-transferencia.md) | `ManagerDeleteEmpresa.pas:60` |
| SEG-004 | Sem verificacao de permissao | 1023-1129 |

## 5. Evidencias

- `uViewMain.pas:1023-1129` (com comentario explicito sobre `EMPRESA_PADRAO` em 1070-1075).
- `classe.ManagerDeleteEmpresa.pas:55-73, 86-102, 159-190`.
- `unit_empresasDados.pas:80-160` (fluxo legado).
