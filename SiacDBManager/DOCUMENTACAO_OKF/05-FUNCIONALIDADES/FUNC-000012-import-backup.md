---
type: Feature
title: "FUNC-000012 - Importacao de backup Oracle (imp/impdp)"
description: "Seleciona dump, FromUser/ToUser, alias TNS e tabelas; monta e executa imp/impdp em console visivel com REMAP_SCHEMA."
id: FUNC-000012
tags: [siac-dbmanager, 05-funcionalidades, func, backup]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/uViewOracleIMP.pas
    title: "uViewOracleIMP.pas (794 linhas)"
  - id: cls
    resource: ../../Fontes/Classe.OracleImp.pas
    title: "Classe.OracleImp.pas"
---

# FUNC-000012 - Importacao de backup Oracle (imp/impdp)

## 1. Identificacao

| Campo | Valor |
|---|---|
| Modulo | Backup Oracle |
| Ponto de entrada | `btn_importBkpClick` (`uViewMain.pas:1490`) -> `TViewOracleIMP.ShowModal` |
| Tela | [FORM-000006](../09-INTERFACES-VISUAIS/FORMULARIOS/FORM-000006-uvieworacleimp.md) "DBA Oracle - Importar Banco de Dados" |
| Classe | [DOC-000012](../04-ELEMENTOS/CLASSES/DOC-000012-toracleimpexp.md) |
| Integracoes | [INT-000003](../08-INTEGRACOES/INT-000003-cli-oracle.md), [INT-000006](../08-INTEGRACOES/INT-000006-tnsnames.md) |

## 2. Preparacao (`FormCreate`, 82-118)

`TOracleImpExp.Create`, `TClientDataSet` (`NOME_TABELA`), `DetectarFerramentaOracle` (`imp.exe`/`impdp.exe`), `CarregarAliasesOracle` com selecao automatica do alias cujo nome/host casa com o servidor logado (`:699-764`).

## 3. Fluxo (`btn_importarClick`, 414-644)

1. Valida `edt_diretorioArquivo` (dump selecionado por `btn_carregarArquivoClick`, que em modo IMPDP consulta `dba_directories` para achar `DATA_PUMP_DIR`).
2. Define `FromUser` (`edt_userExport`), `ToUser` (`edt_userDestino`), `ServicoOracle` (alias TNS).
3. Define `Import_<ToUser>.log` e `Import_<ToUser>_SIAC.log`; cria `C:\SiacDBManagerLogs`.
4. Se `chk_tabelasPersonalizada`: `TABLES=(...)` (IMP/IMPDP) ou `EXCLUDE=TABLE:"IN('...')"` (somente IMPDP, com `cbb_addExclude.ItemIndex = 1`).
5. Monta `CmdPreview`:
   - IMPDP: `TABLE_EXISTS_ACTION=REPLACE`, `REMAP_SCHEMA=from:to`, `DIRECTORY=DATA_PUMP_DIR`;
   - IMP: `fromuser/touser`, `commit=no grants=yes ignore=yes indexes=no rows=yes show=no constraints=no`, `buffer=30720`.
6. `AppendToFile` do cabecalho + comando (SEG-002); `MessageDlg` de preview; `ExecutarComandoVisivel`; rodape no log; `ShowMessage`.

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| SEG-002 | Senha em texto claro no comando/preview/log | 541, 561, 595, 604 |
| SEG-015 | `cmd.exe /K` com concatenacao (schema/tabelas/alias) | `Classe.OracleImp.pas:401` |
| BUG-021 | `btn_excluirItemClick` chama `FTabelasPersonalizadas.Delete(IndexOf(...))` sem checar `-1` | 405 |
| BUG-034b | `while PastaInicial.Contains('\\\\')` compara 4 barras | `Classe.OracleImp.pas:210` |
| BUG-026 | `chk_UtilizarImpDPClick` remove `Exclude` com `Items.Delete(IndexOf('Exclude'))` sem checar `-1` | 155 |
| TECH-026 | `FOracleImpExp.DumpFile` recebe caminho completo, mas o IMPDP usa apenas `ExtractFileName` (correto para `DIRECTORY`), enquanto o IMP usa o caminho completo | 543, 559 |
| DERIVADO | `StartTime := Now` (linha 618) e medido mas nunca usado | 618 |

## 5. Evidencias

- `uViewOracleIMP.pas:414-644` (importacao), `:299-375` (selecao de dump), `:699-764` (aliases).
- `uViewMain.pas:1490-1501`.
