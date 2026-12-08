---
type: Integration
title: "INT-000003 - CLI Oracle (exp/imp/expdp/impdp via cmd.exe)"
description: "Ferramentas Oracle localizadas no PATH por 'where' e executadas por CreateProcess em dois modos: oculto (/C) e visivel (/K)."
id: INT-000003
tags: [siac-dbmanager, 08-integracoes, int, cli]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: exp
    resource: ../../Fontes/Classe.OracleExp.pas
    title: "ExecutarComando / ExecutarComandoVisivel"
  - id: imp
    resource: ../../Fontes/Classe.OracleImp.pas
    title: "Mesmos metodos duplicados"
---

# INT-000003 - CLI Oracle

## 1. Ferramentas

| Ferramenta | Localizacao | Uso |
|---|---|---|
| `exp.exe` | `where exp.exe` (stdout via pipe) | exportacao classica |
| `expdp.exe` | `where expdp.exe` | exportacao Data Pump |
| `imp.exe` | `where imp.exe` | importacao classica |
| `impdp.exe` | `where impdp.exe` | importacao Data Pump |

`DetectarFerramentaOracle`: `TOracleExp` exige `exp.exe` (BUG-034); `TOracleImpExp` aceita `imp.exe` ou `impdp.exe`.

## 2. Dois modos de CreateProcess (WinAPI)

| Modo | Comando | Flags | Janela | Retorno |
|---|---|---|---|---|
| Oculto | `cmd.exe /C <cmd>` | `CREATE_NO_WINDOW` + `SW_HIDE` + `STARTF_USESTDHANDLES` | nenhuma | stdout lido via `CreatePipe`/`ReadFile` |
| Visivel | `cmd.exe /K <cmd>` | `CREATE_NEW_CONSOLE` + `SW_SHOW` | console aberta e **mantida** | nenhum (handles fechados) |

A tela usa sempre o modo visivel para exp/imp. O modo oculto e usado para `where`, `ImportarDados`/`ExportarDados` (estes nao sao chamados pela UI).

## 3. Comandos (resumo)

| Comando | Parametros principais |
|---|---|
| `expdp` | `userid=`, `DIRECTORY=DATA_PUMP_DIR`, `DUMPFILE=EXPORT_<U>.dmp`, `LOGFILE=`, `EXCLUDE=STATISTICS/INDEX/CONSTRAINT`, `REUSE_DUMPFILES=Y`, `TABLES`/`EXCLUDE=TABLE` |
| `exp` | `userid=`, `FILE=`, `LOG=`, `BUFFER=65536`, `COMPRESS=Y`, `GRANTS=Y`, `STATISTICS=NONE`, `INDEXES=N`, `CONSTRAINTS=N`, `ROWS=Y` |
| `impdp` | `userid=`, `DIRECTORY=DATA_PUMP_DIR`, `DUMPFILE=`, `TABLE_EXISTS_ACTION=REPLACE`, `REMAP_SCHEMA=from:to`, `TABLES`/`EXCLUDE=TABLE` |
| `imp` | `log=`, `file=`, `userid=`, `fromuser=`, `touser=`, `buffer=30720`, `commit=no`, `grants=yes`, `ignore=yes`, `indexes=no`, `rows=yes`, `show=no`, `constraints=no` |

Detalhes em [ANALISE-OracleExpImp](../04-ELEMENTOS/COMPONENTES/ANALISE-OracleExpImp.md).

## 4. Achados

| ID | Achado |
|---|---|
| SEG-002 | Senha Oracle em texto claro no comando, no preview e no log `_SIAC.log` |
| SEG-015 | `cmd.exe /K` com concatenacao de entrada do usuario (schema/tabelas/alias) sem escaping -> injecao de comando |
| BUG-024 | Senha da sessao usada mesmo para outro schema |
| BUG-034 | `TOracleExp` exige `exp.exe` mesmo em modo EXPDP |
| BUG-036 | ~210 linhas duplicadas entre as duas unidades |
| NAO ACESSIVEL | Versao das ferramentas Oracle Client instaladas |

## 5. Evidencias

- `Classe.OracleExp.pas:74-138, 140-171, 191-224`; `Classe.OracleImp.pas:80-144, 151-182, 387-423`; `uViewOracleEXP.pas:615-642`; `uViewOracleIMP.pas:536-567`.
