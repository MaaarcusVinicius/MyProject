---
type: Database Table
title: "DAD-000012 - Visoes dinamicas V$ / GV$"
description: "Visoes de performance e configuracao usadas no painel DBA e na validacao de parametros criticos."
id: DAD-000012
tags: [siac-dbmanager, 07-banco-de-dados, dad, dba]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/Classe.DBA.Oracle.pas
    title: "ExecutarBindsOracle (250-379) e consultas (469-497)"
---

# DAD-000012 - Visoes dinamicas V$ / GV$

## 1. Objetos e colunas

| Objeto | Colunas citadas | Uso |
|---|---|---|
| `V$VERSION` | `BANNER_FULL`, `BANNER` | versao do Oracle (`NVL`) |
| `V$INSTANCE` | `STARTUP_TIME` | data de start e "Dias Online" |
| `V$SESSION` | `SID`, `SERIAL#`, `USERNAME`, `STATUS`, `OSUSER`, `MACHINE`, `TERMINAL`, `PROGRAM`, `MODULE`, `LOGON_TIME` | sessoes ativas e KILL |
| `V$PARAMETER` | `NAME`, `VALUE` | ~25 parametros (open_cursors, processes, sessions, sga/pga, undo, compatible, etc.) |
| `V$DATABASE` | `CREATED`, `PLATFORM_NAME`, `LOG_MODE` | `0_INSTALL_ORACLE`, `0_PLATAFORM`, `log_mode` |
| `GV$DATABASE` | `LOG_MODE` | parametro `log_mode` |
| `GLOBAL_NAME` | `GLOBAL_NAME` | sufixo da versao exibida |
| `NLS_DATABASE_PARAMETERS` | `PARAMETER`, `VALUE` | ver DAD-000011 |

## 2. Consulta de parametros

`ExecutarBindsOracle` (`Classe.DBA.Oracle.pas:250-379`) Monta ~30 blocos `UNION ALL` com `upper(parameter), value`, incluindo:
- `open_cursors`, `processes`, `sessions`, `db_block_size`, `shared_pool_size`, `cursor_sharing`, `optimizer_mode`, `workarea_size_policy`, `db_cache_size`, `undo_tablespace`, `undo_management`, `nls_date_format`, `compatible`, `control_files`, `db_files`, `db_name`, `instance_name`, `service_names`, `log_buffer`, `archive_lag_target`, `audit_trail`, `remote_login_passwordfile`;
- `filesystemio_options`, `disk_asynch_io`;
- diretorios Data Pump (`pasta DpDump`);
- parametros NLS;
- tamanhos de memoria em GB (`memory_max_target`, `memory_target`, `sga_max_size`, `sga_target`, `pga_aggregate_limit`, `pga_aggregate_target`).

Resultado exibido em `TListView` com validacao de conformidade ([RN-000016](../../06-REGRAS-DE-NEGOCIO/RN-000016-parametros-e-logs.md)).

## 3. Achados

| ID | Achado |
|---|---|
| DERIVADO | `NLS_RDBMS_VERSION` e validado contra `19.` enquanto `V$VERSION` pode reportar outra versao - checagem fragil |
| NAO ACESSIVEL | Privilegios `SELECT_CATALOG_ROLE`/`V_$` necessarios |
| TECH-029 | SQL com ~30 `UNION ALL` e `order by` interno + externo (`:378-379`) |

## 4. Evidencias

- `Classe.DBA.Oracle.pas:250-379, 469-497, 499-518`.
