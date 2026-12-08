---
type: Business Rule
title: "RN-000016 - Parametros Oracle criticos, logs e auditoria"
description: "Dez parametros Oracle com valores esperados e cores de conformidade; logs locais em C:\\SiacDBManagerLogs e e-mail de operacao."
id: RN-000016
tags: [siac-dbmanager, 06-regras-de-negocio, rn, dba]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: dba
    resource: ../../Fontes/Classe.DBA.Oracle.pas
    title: "ListViewCustomDrawItem (103-220)"
  - id: email
    resource: ../../Fontes/Classe.EmailLogs.pas
    title: "Classe.EmailLogs.pas"
---

# RN-000016 - Parametros Oracle criticos, logs e auditoria

## 1. Parametros criticos (CONFIRMADO)

`ListViewCustomDrawItem` (`Classe.DBA.Oracle.pas:129-188`) marca 10 parametros; conforme => `RGB(200,230,255)` (azul pastel), divergente => `RGB(255,200,200)` + negrito:

| Parametro | Valor esperado |
|---|---|
| `NLS_CHARACTERSET` | `WE8ISO8859P15` ou `WE8ISO8859P1` |
| `NLS_DATE_LANGUAGE` | `AMERICAN` |
| `NLS_NCHAR_CHARACTERSET` | `UTF8` |
| `NLS_NUMERIC_CHARACTERS` | `.,` |
| `NLS_LANGUAGE` | `AMERICAN` |
| `NLS_TERRITORY` | `AMERICA` |
| `NLS_RDBMS_VERSION` | `StartsWith('19.')` |
| `OPTIMIZER_MODE` | `ALL_ROWS` |
| `LOG_MODE` | `NOARCHIVELOG` |
| `FILESYSTEMIO_OPTIONS` | `SETALL` |
| `DISK_ASYNCH_IO` | `TRUE` |

A consulta de origem (`ExecutarBindsOracle`, `:250-379`) usa ~30 `UNION ALL` sobre `v$parameter`, `gv$database`, `dba_directories`, `nls_database_parameters`, `all_directories`, `v$database` (inclui `0_INSTALL_ORACLE`, `0_PLATAFORM`, `pasta DpDump` e tamanhos de memoria em GB).

## 2. Logs locais (CONFIRMADO)

| Arquivo | Produtor |
|---|---|
| `C:\SiacDBManagerLogs\Banco.log` | `TClasseBancoDados.Log` - **nunca habilitado** (TECH-006) |
| `C:\SiacDBManagerLogs\sqlExport_DeleteEmpresa.txt` | `btn_deletandoEmpresasClick` (`uViewMain.pas:1106`) |
| `C:\SiacDBManagerLogs\sqlExport_DesativarTriggers.txt` | `btn_deleteTriggersClick` (`:1259`) |
| `C:\SiacDBManagerLogs\sqlExport_TrocaEmpresa.txt` | `btn_trocandoEmpresasClick` (`:1769`) |
| `C:\SiacDBManagerLogs\sqlExportObjetos.txt` | `TManagerTrocaEmpresa.Gerar` (sem `ForceDirectories` - BUG-014) |
| `C:\SiacDBManagerLogs\Export_<user>.log` / `_SIAC.log` | `uViewOracleEXP.pas:507-508` |
| `C:\SiacDBManagerLogs\Import_<user>.log` / `_SIAC.log` | `uViewOracleIMP.pas:450-451` |
| `C:\sqlExport_*.txt` | Tela legada `unit_empresasDados.pas:149, 235, 322` |
| `Email_Debug.txt` / `Email_Erro.txt` | `Classe.EmailLogs.pas:75, 413` (no diretorio do EXE) |

`AppendToFile` (`Classe.funcoes.pas:396-413`) faz `Append` ou `Rewrite` + `Writeln`.

## 3. Auditoria por e-mail

6 operacoes disparam `Email.EnviarLogOperacao` (ver [FUNC-000017](../05-FUNCIONALIDADES/FUNC-000017-email-log.md)). Nao ha gravacao de auditoria em tabela do banco (**NAO IDENTIFICADO**).

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| SEG-002 | Comandos exp/imp (com senha) gravos nos logs `_SIAC.log` | `uViewOracleEXP.pas:673`, `uViewOracleIMP.pas:595` |
| CFG-001/005 | Caminhos absolutos e dois padroes de diretorio (`C:\` vs `C:\SiacDBManagerLogs`) | varios |
| TECH-006 | Log de SQL desabilitado | `Classe.DBA.Oracle.pas:76-85` |
| DERIVADO | `NLS_RDBMS_VERSION` exige 19.*, mas `V$VERSION.BANNER_FULL` pode vir de outra versao - regra de conformidade rustica | `:167` |

## 5. Evidencias

- `Classe.DBA.Oracle.pas:103-220, 250-379`; `Classe.EmailLogs.pas`; `Classe.funcoes.pas:396-413`; `uViewMain.pas:1106, 1259, 1769`.
