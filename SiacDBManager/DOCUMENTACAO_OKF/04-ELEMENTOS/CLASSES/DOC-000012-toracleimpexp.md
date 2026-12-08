---
type: Integration
title: "DOC-000012 - TOracleImpExp"
description: "Localiza imp.exe/impdp.exe, seleciona arquivo de dump, le TNSNAMES.ORA e executa a importacao em console visivel."
id: DOC-000012
tags: [siac-dbmanager, 04-elementos, doc, backup]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/Classe.OracleImp.pas
    title: "Classe.OracleImp.pas (436 linhas)"
---

# DOC-000012 - TOracleImpExp

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TOracleImpExp = class` (nome da classe difere do nome da unidade `Classe.OracleImp`) |
| Unidade | `Classe.OracleImp` |
| Arquivo | `Fontes\Classe.OracleImp.pas` |
| Declaracao | linhas 10-50 |
| Campos | `FDumpFile`, `FOraclePath`, `FUsuarioDB`, `FSenhaDB`, `FServidorDB`, `FFromUser`, `FToUser`, `FLogPath`, `FFerramentaImp`, `FFerramentaImpDP` |
| Usada por | `uViewOracleIMP.pas:63, 84` |

> **Convencao de nomenclatura (CONFIRMADO):** o arquivo `Classe.OracleImp.pas` declara `TOracleImpExp`, enquanto `Classe.OracleExp.pas` declara `TOracleExp`. A assimetria e real e deve ser preservada no mapa de migracao.

## 2. Finalidade

Suporte a importacao de dump: detectar `imp`/`impdp`, selecionar arquivo `.DMP`/`.DP`, listar aliases TNS e executar o comando.

## 3. Membros

| Metodo | Decl./Impl. | Comportamento |
|---|---|---|
| `Create` | 31 / 59 | `FLogPath := 'C:\SiacDBManagerLogs'`; copia credenciais da sessao |
| `CriarDiretorioLog` | 25 / 74 | `ForceDirectories` (nao chamado) |
| `ExecutarComando(Cmd)` | 26 / 80 | `CreatePipe` + `CreateProcess('cmd.exe /C ...')` oculto, le stdout |
| `GetOracleBinPath` | 23 / 146 | `EXE dir + 'OracleDB\bin'` (codigo morto) |
| `LocalizarFerramenta` | 24 / 151 | `where imp.exe` / `where impdp.exe` |
| `DetectarFerramentaOracle` | 33 / 253 | Prefere `imp.exe`, senao `impdp.exe`; lanca excecao se nenhum |
| `ImportarDados(Cmd)` | 34 / 267 | Repassa para `ExecutarComando` (nao usado pela tela) |
| `GetTnsAliases` | 45 / 277 | Mesmo algoritmo de `TOracleExp` (duplicado): `TNS_ADMIN`/`ORACLE_HOME`/`all_directories` |
| `SelecionarArquivoDump` | 49 / 185 | `TFileOpenDialog`; normaliza `/`->`\`, remove aspas, tenta remover `\\\\`; filtros `*.DP;*.DMP` ou `*.DMP` |
| `ExecutarComandoVisivel` | 48 / 387 | `cmd.exe /K` com `CREATE_NEW_CONSOLE` |

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-034 | `while PastaInicial.Contains('\\\\')` compara **4** barras literais; a intencao era remover barras duplicadas (2). Loop nunca executa para `\\` | 210-211 |
| BUG-035 | `FOraclePath`/`GetOracleBinPath` nunca usados | 13, 146-149 |
| BUG-036 | `GetTnsAliases` duplicado integralmente em `Classe.OracleExp.pas:241-349` (~110 linhas) | 277-385 |
| SEG-002 | Comando com senha em texto claro no preview e no log `_SIAC.log` | `uViewOracleIMP.pas:595, 604` |
| DERIVADO | `FUsuarioDB`/`FSenhaDB` sao copiados mas nunca usados pela classe (a tela usa `DmModule` diretamente) | 68-70 |

## 5. Evidencias

- `Classe.OracleImp.pas:59-72` (Create), `:80-144` (CreateProcess), `:146-182` (deteccao de ferramenta), `:185-250` (seletor), `:253-274` (detectar/importar), `:277-385` (TNS), `:387-423` (console).
