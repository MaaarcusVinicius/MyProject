---
type: Feature
title: "FUNC-000008 - Painel de administracao Oracle"
description: "Carrega versao, startup, sessoes, tablespaces, usuarios e parametros criticos; abre ListView com cores de conformidade."
id: FUNC-000008
tags: [siac-dbmanager, 05-funcionalidades, func]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/uViewMain.pas
    title: "btn_detalhesBDClick / btn_bindsOracleClick"
  - id: cls
    resource: ../../Fontes/Classe.DBA.Oracle.pas
    title: "Classe.DBA.Oracle.pas"
---

# FUNC-000008 - Painel de administracao Oracle

## 1. Identificacao

| Campo | Valor |
|---|---|
| Modulo | Administracao Oracle |
| Pontos de entrada | `btn_detalhesBDClick` (`uViewMain.pas:1272`, botao "Oracle DBA"), `btn_bindsOracleClick` (`:2014`, "Informacoes Oracle") |
| Classe | [DOC-000005](../04-ELEMENTOS/CLASSES/DOC-000005-tclasseconsultabd.md) |
| Regra | [RN-000016](../06-REGRAS-DE-NEGOCIO/RN-000016-parametros-e-logs.md) |
| Tela | [FORM-000001](../09-INTERFACES-VISUAIS/FORMULARIOS/FORM-000001-uviewmain.md), `pnl_configBancoDados` |

## 2. Cargas executadas por `btn_detalhesBDClick`

| # | Metodo | Objeto Oracle | Destino na UI |
|---:|---|---|---|
| 1 | `CarregarVersaoOracle` | `V$VERSION` + `GLOBAL_NAME` | `lbl_versaoOracle` |
| 2 | `CarregarStartOracle` | `v$instance.startup_time` | `lbl_startOracle` |
| 3 | `CarregarSessoesAtivas` | `V$SESSION` | `DBGrid_CarregarSession` |
| 4 | `CarregarTablespace` | `DBA_DATA_FILES` x `DBA_FREE_SPACE` | `DBGrid_CarregarTablespace` |
| 5 | `CarregarUsuarios` | `DBA_USERS` x `DBA_SEGMENTS` | `DBGrid_CarregarUsuarios` (coluna `DROP USER` desenhada como botao) |
| 6 | `CarregarBancoTablespaceDiretorio` | `DBA_DATA_FILES` | `DBGrid_CarregarTablespaceDiretorio` |
| 7 | `ExecutarBindsOracle(nil, 'Parametros e Configuracao do Oracle')` | ~30 `UNION ALL` em `v$parameter`, `gv$database`, `dba_directories`, `nls_database_parameters`, `all_directories`, `v$database` | `TForm` + `TListView` temporario |

## 3. Parametros criticos

`ListViewCustomDrawItem` (`Classe.DBA.Oracle.pas:103-220`) valida 10 parametros e pinta: azul pastel = conforme, vermelho + negrito = divergente. Lista completa em [RN-000016](../06-REGRAS-DE-NEGOCIO/RN-000016-parametros-e-logs.md).

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-016 | `FConsultaBD := TClasseConsultaBD.Create` sem liberacao (`Free` comentado na linha 1301); `btn_bindsOracleClick` usa `FConsultaBD` sem `Assigned` -> AV se clicado antes de "Oracle DBA" | 1274, 1301, 2017 |
| BUG-005 | `AtualizarEmpresaStatus` (metodo 8 da classe) usaria `FBancoUpdate` nunca instanciado - chamada esta comentada na tela (`:1295`) | `Classe.DBA.Oracle.pas:590` |
| TECH-023 | `CarregarUsuarios` usa outer join Oracle antigo `DBA_SEG.OWNER (+) = DBA_USER.USERNAME` | `:583` |
| DERIVADO | A ordenação do ListView usa `CustomSort` com `stdcall` e `CompareText` | `:231-246, 433-434` |

## 5. Evidencias

- `uViewMain.pas:1272-1311`, `:2014-2022`, `:2533-2569`, `:2789-2826`.
- `Classe.DBA.Oracle.pas:103-220`, `:224-441`, `:469-586`.
