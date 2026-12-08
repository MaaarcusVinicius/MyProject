---
type: Integration
title: "INT-000006 - TNSNAMES.ORA / ORACLE_HOME / DBA_DIRECTORIES"
description: "Descoberta de aliases Oracle por TNS_ADMIN, ORACLE_HOME ou all_directories; usada para montar comandos exp/imp."
id: INT-000006
tags: [siac-dbmanager, 08-integracoes, int, oracle]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: exp
    resource: ../../Fontes/Classe.OracleExp.pas
    title: "GetTnsAliases (241-349)"
  - id: imp
    resource: ../../Fontes/Classe.OracleImp.pas
    title: "GetTnsAliases (277-385)"
---

# INT-000006 - TNSNAMES.ORA / ORACLE_HOME / DBA_DIRECTORIES

## 1. Resolucao do caminho (ordem, CONFIRMADO)

1. `%TNS_ADMIN%\tnsnames.ora`;
2. `%ORACLE_HOME%\network\admin\tnsnames.ora`;
3. `SELECT DIRECTORY_PATH FROM all_directories WHERE DIRECTORY_NAME = 'ORACLE_HOME'` + `\network\admin\tnsnames.ora`;
4. Se nao existir: `ShowMessage('Arquivo tnsnames.ora nao encontrado: ...')` e retorna lista vazia.

## 2. Parser (CONFIRMADO)

Le o arquivo com `TStringList.LoadFromFile(..., TEncoding.UTF8)` e, linha a linha:
- ignora linhas vazias ou iniciadas por `#`;
- detecta alias por `Pos('=', Line) > 0` e `Line[1] <> '('` -> `AliasName` (remove espacos);
- detecta `(HOST` -> extrai o valor entre `=` e `)`;
- adiciona `Format('%s | %s', [AliasName, Host])`.

Limitação: assume que alias e `(HOST = ...)` estao na mesma linha ou em linhas proximas, e que ha um HOST por alias.

## 3. Selecao automatica (`uViewOracleIMP.pas:699-764`, `uViewOracleEXP.pas:743-808`)

`LimparServidor` remove sufixos `:PORTA` e `/SERVICE_NAME` do servidor logado; compara com `UpperCase(AliasName)` ou `UpperCase(Host)` e seleciona o alias correspondente (senao o primeiro). O texto escolhido e truncado em `Pos('|', ...)` para obter o `ServicoOracle` usado no comando.

## 4. Diretorios Data Pump

`DBA_DIRECTORIES` / `dba_directories` com `DIRECTORY_NAME = 'DATA_PUMP_DIR' OR DIRECTORY_NAME LIKE '%PUMP%'` e usado para:
- sugerir a pasta do seletor de dump (`Classe.OracleImp.pas:299-353`);
- montar `DIRECTORY=DATA_PUMP_DIR` nos comandos `expdp`/`impdp`;
- sugerir nome `EXPORT_<USUARIO>.DMP` (`Classe.OracleExp.pas:376-386`).

## 5. Achados

| ID | Achado |
|---|---|
| BUG-036 | `GetTnsAliases` duplicado integralmente nas duas unidades (~109 linhas) |
| BUG-034b | Normalizacao de barras com `'\\\\'` (4 barras) no seletor de dump |
| CFG-011 | Dependencia de variaveis de ambiente e de permissoes sobre `all_directories` |
| NAO ACESSIVEL | Conteudo real de `tnsnames.ora` e `ORACLE_HOME` |
| DERIVADO | `CarregarAliasesOracle` usa `FOracleImpExp.ServidorDB`, que so e preenchido se `DmModule.StatusConectado` no `Create` |

## 6. Evidencias

- `Classe.OracleExp.pas:241-349, 351-430`; `Classe.OracleImp.pas:277-385, 185-250`; `uViewOracleIMP.pas:699-764`; `uViewOracleEXP.pas:743-808`.
