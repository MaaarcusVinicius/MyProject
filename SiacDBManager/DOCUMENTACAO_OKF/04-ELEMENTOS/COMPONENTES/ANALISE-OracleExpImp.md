---
type: Code Analysis
title: "ANALISE - OracleExp / OracleImp (subprocessos)"
description: "Duas unidades quase identicas que localizam ferramentas Oracle, leem TNSNAMES.ORA e executam cmd.exe por CreateProcess."
tags: [siac-dbmanager, 04-elementos, analise, integracao]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: exp
    resource: ../../../Fontes/Classe.OracleExp.pas
    title: "Classe.OracleExp.pas (434 linhas)"
  - id: imp
    resource: ../../../Fontes/Classe.OracleImp.pas
    title: "Classe.OracleImp.pas (436 linhas)"
---

# ANALISE - OracleExp / OracleImp (subprocessos)

## 1. Codigo duplicado (CONFIRMADO)

| Funcao | `Classe.OracleExp.pas` | `Classe.OracleImp.pas` | Identico? |
|---|---|---|---|
| `Create` | 54-66 | 59-72 | sim (so muda `FLogPath` igual) |
| `CriarDiretorioLog` | 68-71 | 74-78 | sim |
| `ExecutarComando` (CreatePipe + CreateProcess `/C`) | 74-138 | 80-144 | **sim (65 linhas)** |
| `LocalizarFerramenta` (`where`) | 140-171 | 151-182 | sim |
| `DetectarFerramentaOracle` | 174-181 | 253-265 | difere (exp exige `exp.exe`) |
| `ExportarDados`/`ImportarDados` | 183-189 | 267-274 | sim |
| `ExecutarComandoVisivel` (`/K`) | 191-224 | 387-423 | **sim (34 linhas)** |
| `GetOracleBinPath` (morto) | 226-229 | 146-149 | sim |
| `GetTnsAliases` | 241-349 | 277-385 | **sim (109 linhas)** |
| Selecionar arquivo | 351-430 (`TFileSaveDialog`) | 185-250 (`TFileOpenDialog`) | diferente |

Total duplicado: **~210 linhas**. Em Go, isso vira um unico pacote `internal/infra/oracle_cli.go` (ver [17-MIGRACAO-GO](../../17-MIGRACAO-GO/index.md)).

## 2. Dois modos de execucao

| Modo | Funcao | `cmd.exe` | Janela | Retorno |
|---|---|---|---|---|
| Oculto | `ExecutarComando` (privado) | `/C` | `CREATE_NO_WINDOW` + `SW_HIDE` | stdout via `ReadPipe` (usado para `where` e `ImportarDados`/`ExportarDados`) |
| Visivel | `ExecutarComandoVisivel` | `/K` | `CREATE_NEW_CONSOLE` + `SW_SHOW` | nenhum (handles fechados) |

A tela usa **sempre** o modo visivel (`uViewOracleEXP.pas:697`, `uViewOracleIMP.pas:619`), para que o tecnico acompanhe o `expdp`/`impdp`.

## 3. Comandos montados (CONFIRMADO)

**EXPDP** (`uViewOracleEXP.pas:615-626`):
```
expdp userid=<schema>/<senha>@<alias> DIRECTORY=DATA_PUMP_DIR DUMPFILE=EXPORT_<SCHEMA>.dmp LOGFILE=Export_<SCHEMA>.log <ParamTabelas> EXCLUDE=STATISTICS EXCLUDE=INDEX EXCLUDE=CONSTRAINT REUSE_DUMPFILES=Y
```

**EXP classico** (`:631-642`): `exp userid=... FILE=... LOG=... TABLES=(...) BUFFER=65536 COMPRESS=Y GRANTS=Y STATISTICS=NONE INDEXES=N CONSTRAINTS=N ROWS=Y`.

**IMPDP** (`uViewOracleIMP.pas:536-549`): `impdp userid=... DIRECTORY=DATA_PUMP_DIR DUMPFILE=... TABLE_EXISTS_ACTION=REPLACE LOGFILE=... REMAP_SCHEMA=<from>:<to> <ParamTabelas>`.

**IMP classico** (`:554-567`): `imp log=... file=... userid=... fromuser=... touser=... <ParamTabelas> buffer=30720 commit=no grants=yes ignore=yes indexes=no rows=yes show=no constraints=no`.

`ParamTabelas` = ` TABLES=(...)` ou ` EXCLUDE=TABLE:"IN('...')"` (somente Data Pump).

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-034 | `DetectarFerramentaOracle` de EXP exige `exp.exe`; o de IMP aceita `impdp` como fallback | `Exp:179-180` vs `Imp:259-264` |
| BUG-036 | `GetTnsAliases` duplicado | ambos |
| BUG-034b | `while PastaInicial.Contains('\\\\')` compara 4 barras | `Imp:210` |
| SEG-002 | Senha em texto claro no comando, no preview e no log `_SIAC.log` | `uViewOracleEXP.pas:673`, `uViewOracleIMP.pas:595` |
| SEG-015 | `cmd.exe /K` com concatenacao de entrada do usuario (schema, tabelas, aliases) sem escaping -> injecao de comando | `ExecutarComandoVisivel` |
| BUG-023 | `uViewOracleEXP` sobrescreve o caminho escolhido pelo seletor com `EXPORT_<USUARIO>.dmp` | `uViewOracleEXP.pas:610` |
| BUG-024 | A senha usada e sempre a da sessao logada, mesmo exportando outro schema | `uViewOracleEXP.pas:620,636` |

## 5. Evidencias

- Leitura integral de ambas as unidades.
- `uViewOracleEXP.pas:462-727` e `uViewOracleIMP.pas:414-644` (montagem de comando e logs).
