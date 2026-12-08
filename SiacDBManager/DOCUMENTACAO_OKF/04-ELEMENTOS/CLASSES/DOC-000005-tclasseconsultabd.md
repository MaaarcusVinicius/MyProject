---
type: Controller
title: "DOC-000005 - TClasseConsultaBD"
description: "Administracao Oracle: versao, startup, sessoes, tablespaces, usuarios, parametros criticos, DROP USER e KILL SESSION."
id: DOC-000005
tags: [siac-dbmanager, 04-elementos, doc, dba]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/Classe.DBA.Oracle.pas
    title: "Classe.DBA.Oracle.pas (598 linhas)"
---

# DOC-000005 - TClasseConsultaBD

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TClasseConsultaBD = class` |
| Unidade | `Classe.DBA.Oracle` |
| Arquivo | `Fontes\Classe.DBA.Oracle.pas` |
| Declaracao | linhas 14-44 |
| Campos | 9 `TClasseBancoDados` independentes (linhas 16-25) |
| Instancia global | `FConsultaBD: TClasseConsultaBD` declarada em `uViewMain.pas:556` |

## 2. Finalidade

Concentrar todas as consultas de dicionario/performance do Oracle e as acoes DBA destrutivas. E a classe com maior numero de SQLs distintos (12).

## 3. Membros

| Metodo | Decl./Impl. | Consulta / acao |
|---|---|---|
| `Create` | 31 / 53 | Cria 9 wrappers; `FBancoUpdate` **comentado** (linha 71); prepara (mas nao habilita) log |
| `Destroy` | 32 / 89 | Libera os 9 wrappers + `FBancoUpdate` (nil) |
| `CarregarVersaoOracle(ALabel)` | 34 / 469 | `V$VERSION` (`NVL(BANNER_FULL, BANNER)`) + `GLOBAL_NAME` |
| `CarregarStartOracle(ALabel)` | 35 / 483 | `v$instance.startup_time`, dias online |
| `CarregarSessoesAtivas(ADBGrid)` | 36 / 499 | `V$SESSION`: SID, SERIAL#, USERNAME, STATUS, OSUSER, MACHINE, TERMINAL, PROGRAM, MODULE, LOGON_TIME |
| `CarregarTablespace(ADBGrid)` | 37 / 535 | `DBA_DATA_FILES` x `DBA_FREE_SPACE`: total, usado, livre, % usado, % livre (MB) |
| `CarregarBancoTablespaceDiretorio(ADBGrid)` | 38 / 520 | `DBA_DATA_FILES`: nome, caminho fisico, GB, status, autoextensivel |
| `CarregarUsuarios(ADBGrid)` | 39 / 560 | `DBA_USERS` x `DBA_SEGMENTS`: username, criacao, ultimo login, dias sem login, GB, `DROP_USER` |
| `ExecutarBindsOracle(AQuery, ATitulo)` | 43 / 224 | ~30 `UNION ALL` sobre `v$parameter`, `gv$database`, `dba_directories`, `nls_database_parameters`, `all_directories`, `v$database`; abre `TForm` + `TListView` custom draw |
| `ExecutarDropUser(AUser)` | 41 / 445 | `DROP USER <USER> CASCADE` |
| `ExecutarKillSession(ASid, ASerial)` | 42 / 455 | `ALTER SYSTEM DISCONNECT SESSION` + `KILL SESSION ... IMMEDIATE` |
| `AtualizarEmpresaStatus(AEmpresaID: Integer, AStatus)` | 40 / 588 | `UPDATE EMPRESAS SET STATUS` (usa `FBancoUpdate` **nao instanciado**) |
| `ListViewCustomDrawItem` (privado) | 27 / 103 | Zebra + validacao de 10 parametros criticos (NLS, OPTIMIZER_MODE, LOG_MODE, FILESYSTEMIO_OPTIONS, DISK_ASYNCH_IO, versao 19.*) |

## 4. Parametros criticos avaliados (linhas 129-188)

| Parametro | Valor esperado |
|---|---|
| `NLS_CHARACTERSET` | `WE8ISO8859P15` ou `WE8ISO8859P1` |
| `NLS_DATE_LANGUAGE`, `NLS_LANGUAGE` | `AMERICAN` |
| `NLS_NCHAR_CHARACTERSET` | `UTF8` |
| `NLS_NUMERIC_CHARACTERS` | `.,` |
| `NLS_TERRITORY` | `AMERICA` |
| `NLS_RDBMS_VERSION` | comeca com `19.` |
| `OPTIMIZER_MODE` | `ALL_ROWS` |
| `LOG_MODE` | `NOARCHIVELOG` |
| `FILESYSTEMIO_OPTIONS` | `SETALL` |
| `DISK_ASYNCH_IO` | `TRUE` |

Correto => fundo azul pastel; incorreto => vermelho claro + negrito. Detalhe em [RN-000016](../../06-REGRAS-DE-NEGOCIO/RN-000016-parametros-e-logs.md).

## 5. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-005 | `FBancoUpdate` nunca criado (linha 71 comentada), mas usado em `AtualizarEmpresaStatus` -> violacao de acesso | 71, 590-594 |
| BUG-006 | `ExecutarKillSession` chama `SetSQL` duas vezes: o `DISCONNECT` e **sobrescrito**; usa `FExecutarDropUser` em vez de `FExecutarKillSession` | 462-466 |
| BUG-007 | `DROP USER` concatena nome sem validacao/escaping | 449 |
| BUG-016 | `FConsultaBD` e criado em `btn_detalhesBDClick` e nunca liberado; `btn_bindsOracleClick` usa sem checar `Assigned` | `uViewMain.pas:1274, 1301, 2017` |
| SEG-008 | DDL destrutivo sem restricao de owner | 445-467 |

## 6. Evidencias

- `Classe.DBA.Oracle.pas:53-86` (Create), `:103-220` (custom draw), `:224-441` (parametros), `:445-467` (DDL), `:469-586` (consultas), `:588-595` (update).
