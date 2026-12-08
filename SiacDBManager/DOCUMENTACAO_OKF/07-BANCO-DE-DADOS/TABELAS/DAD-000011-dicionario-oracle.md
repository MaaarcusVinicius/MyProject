---
type: Database Table
title: "DAD-000011 - Dicionario Oracle (USER_/DBA_/ALL_/COLS)"
description: "Views de dicionario usadas para descobrir tabelas, colunas, usuarios, constraints, diretorios e parametros NLS em runtime."
id: DAD-000011
tags: [siac-dbmanager, 07-banco-de-dados, dad, dba]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: dba
    resource: ../../../Fontes/Classe.DBA.Oracle.pas
    title: "Classe.DBA.Oracle.pas"
  - id: gen
    resource: ../../../Fontes/classe.uScriptGeneratorTriggers.pas
    title: "Gerador de DDL"
---

# DAD-000011 - Dicionario Oracle

## 1. Objetos e uso

| Objeto | Colunas citadas | Finalidade | Origem |
|---|---|---|---|
| `USER_TABLES` | `TABLE_NAME` | listar tabelas do schema (limpeza e geradores) | `Classe.LimparMovimento.pas:200`, geradores |
| `COLS` | `TABLE_NAME`, `COLUMN_NAME` | descobrir colunas `EMPRESA_ID`/`SIAC_EMPRESA_ID`/`EMPRESA_ALTERACAO` | geradores |
| `USER_OBJECTS` | `OBJECT_NAME`, `OBJECT_TYPE` | listar triggers | `uScriptGeneratorTriggers.pas:36-38` |
| `DBA_CONSTRAINTS` | `OWNER`, `TABLE_NAME`, `CONSTRAINT_NAME` | listar constraints para DISABLE | `:40-43` |
| `DBA_USERS` | `USERNAME`, `CREATED`, `LAST_LOGIN`, `DEFAULT_TABLESPACE`, `USER_ID` | listar usuarios (painel DBA e exportacao) | `Classe.DBA.Oracle.pas:574-582`, `uViewOracleEXP.pas:827-832` |
| `DBA_SEGMENTS` | `OWNER`, `BYTES` | tamanho do schema em GB | `Classe.DBA.Oracle.pas:569-572` |
| `DBA_DATA_FILES` | `TABLESPACE_NAME`, `FILE_NAME`, `BYTES`, `ONLINE_STATUS`, `AUTOEXTENSIBLE` | tablespaces e arquivos fisicos | `:522-529, 544-550` |
| `DBA_FREE_SPACE` | `TABLESPACE_NAME`, `BYTES` | espaco livre | `:548-551` |
| `DBA_DIRECTORIES` / `ALL_DIRECTORIES` | `DIRECTORY_NAME`, `DIRECTORY_PATH` | `DATA_PUMP_DIR`, `ORACLE_HOME`, `%PUMP%` | `:351-360`, `uViewOracleEXP.pas:367-370` |
| `NLS_DATABASE_PARAMETERS` | `PARAMETER`, `VALUE` | parametros NLS | `Classe.DBA.Oracle.pas:356-357` |
| `GLOBAL_NAME` | `GLOBAL_NAME` | nome global na versao | `:473` |

## 2. Padrao de descoberta

O sistema **nao tem schema proprio**: toda operacao em massa e derivada do dicionario em runtime. Isso e a maior dependencia funcional da migracao: em Go, `USER_TABLES`/`COLS` continuara sendo a fonte, mas deve ser substituido por uma whitelist explicita e versionada (ver [17-MIGRACAO-GO/RISCOS-E-DECISOES.md](../../17-MIGRACAO-GO/RISCOS-E-DECISOES.md)).

## 3. Achados

| ID | Achado |
|---|---|
| BUG-037 | `DBA_CONSTRAINTS.OWNER = :vUSER` usa texto da UI |
| TECH-023 | Outer join legado `(+)` em `DBA_SEGMENTS` x `DBA_USERS` |
| SEG-010 | Nomes de tabela obtidos do dicionario sao concatenados em `TRUNCATE`/`DELETE` sem validacao |
| NAO ACESSIVEL | Privilegios necessarios para `DBA_*` (o sistema assume que o usuario logado os possui) |

## 4. Evidencias

- `Classe.DBA.Oracle.pas:250-379, 499-586`; `Classe.LimparMovimento.pas:199-203, 389`; os 3 geradores; `uViewOracleEXP.pas:827-832`.
