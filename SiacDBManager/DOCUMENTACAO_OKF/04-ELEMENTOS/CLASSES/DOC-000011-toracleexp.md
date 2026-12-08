---
type: Integration
title: "DOC-000011 - TOracleExp"
description: "Localiza exp.exe/expdp.exe no PATH, escolhe destino do dump, le TNSNAMES.ORA e executa o comando de exportacao em console visivel."
id: DOC-000011
tags: [siac-dbmanager, 04-elementos, doc, backup]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/Classe.OracleExp.pas
    title: "Classe.OracleExp.pas (434 linhas)"
---

# DOC-000011 - TOracleExp

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TOracleExp = class` |
| Unidade | `Classe.OracleExp` |
| Arquivo | `Fontes\Classe.OracleExp.pas` |
| Declaracao | linhas 10-45 |
| Campos | `FDumpFile`, `FOraclePath`, `FUsuarioDB`, `FSenhaDB`, `FServidorDB`, `FFromUser`, `FLogPath`, `FFerramentaExp`, `FFerramentaExpDP` |
| Usada por | `uViewOracleEXP.pas:62, 82` |

## 2. Finalidade

Dar suporte a exportacao de dump: detectar ferramentas Oracle, localizar `tnsnames.ora`, sugerir nome de arquivo (`EXPORT_<USUARIO>.DMP`) e executar comandos `exp`/`expdp`.

## 3. Membros

| Metodo | Decl./Impl. | Comportamento |
|---|---|---|
| `Create` | 30 / 54 | `FLogPath := 'C:\SiacDBManagerLogs'`; copia usuario/senha/servidor de `DmModule.orsConexao` se conectado |
| `CriarDiretorioLog` (privado) | 24 / 68 | `ForceDirectories` (nao chamado por nenhum metodo publico) |
| `ExecutarComando(Cmd)` (privado) | 25 / 74 | `CreatePipe` + `CreateProcess('cmd.exe /C ' + Cmd, CREATE_NO_WINDOW)` e le stdout |
| `LocalizarFerramenta(Ferramenta)` (privado) | 23 / 140 | `ExecutarComando('where <ferramenta>')`, usa a primeira linha existente |
| `GetOracleBinPath` (privado) | 22 / 226 | `ExtractFilePath(ParamStr(0)) + 'OracleDB\bin'` (**nunca usado**) |
| `DetectarFerramentaOracle` | 32 / 174 | Localiza `exp.exe` e `expdp.exe`; **exige `exp.exe`** mesmo que so `expdp.exe` exista |
| `ExportarDados(Cmd)` | 33 / 183 | Apenas repassa para `ExecutarComando` (nao usado pela tela, que usa `ExecutarComandoVisivel`) |
| `SelecionarArquivoDestino(DiretorioInicial, UsarExpDP)` | 34 / 351 | EXPDP: consulta `dba_directories` (`DATA_PUMP_DIR`/`%PUMP%`) e monta caminho; EXP classico: `TFileSaveDialog` com filtro `*.DMP` |
| `ExecutarComandoVisivel(Cmd)` | 35 / 191 | `CreateProcess('cmd.exe /K ' + Cmd, CREATE_NEW_CONSOLE)` com `SW_SHOW` |
| `GetTnsAliases` | 37 / 241 | Le `tnsnames.ora` de `TNS_ADMIN`, `ORACLE_HOME` ou `all_directories.ORACLE_HOME`; extrai pares `ALIAS | HOST` |
| Propriedades | 39-44 | `DumpFile`, `FromUser`, `ServidorDB`, `FerramentaExp`, `FerramentaExpDP` |

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-034 | `DetectarFerramentaOracle` lanca excecao se `exp.exe` nao existir, mesmo com `expdp.exe` disponivel (mensagem cita ambos) | 179-180 |
| BUG-035 | `FOraclePath` atribuido? **Nao** - campo declarado e nunca usado; `GetOracleBinPath` e codigo morto | 13, 226-229 |
| SEG-002 | `CmdPreview` (com senha) e gravado em log e exibido em `MessageDlg` | `uViewOracleEXP.pas:673, 683` |
| TECH-015 | `FLogPath` absoluto; `CriarDiretorioLog` nunca chamado | 58, 68-71 |
| DERIVADO | Parser de TNS ingênua: uma linha por alias, depende de `(HOST = ...)` estar na mesma linha | 302-344 |

## 5. Evidencias

- `Classe.OracleExp.pas:54-66` (Create), `:74-138` (CreateProcess oculto), `:140-171` (where), `:174-189` (deteccao), `:191-224` (console visivel), `:241-349` (TNS), `:351-430` (destino).
