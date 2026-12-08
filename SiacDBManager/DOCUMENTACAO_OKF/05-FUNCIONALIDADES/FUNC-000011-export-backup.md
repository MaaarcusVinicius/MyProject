---
type: Feature
title: "FUNC-000011 - Exportacao de backup Oracle (exp/expdp)"
description: "Seleciona schema, alias TNS e tabelas; monta e executa o comando exp/expdp em console visivel, com log SIAC e preview."
id: FUNC-000011
tags: [siac-dbmanager, 05-funcionalidades, func, backup]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/uViewOracleEXP.pas
    title: "uViewOracleEXP.pas (894 linhas)"
  - id: cls
    resource: ../../Fontes/Classe.OracleExp.pas
    title: "Classe.OracleExp.pas"
---

# FUNC-000011 - Exportacao de backup Oracle (exp/expdp)

## 1. Identificacao

| Campo | Valor |
|---|---|
| Modulo | Backup Oracle |
| Ponto de entrada | `btn_exportBkpClick` (`uViewMain.pas:1477`) -> `TViewOracleEXP.ShowModal` |
| Tela | [FORM-000005](../09-INTERFACES-VISUAIS/FORMULARIOS/FORM-000005-uvieworacleexp.md) "DBA Oracle - Exportar Banco de Dados" |
| Classes | [DOC-000011](../04-ELEMENTOS/CLASSES/DOC-000011-toracleexp.md) |
| Integracoes | [INT-000003](../08-INTEGRACOES/INT-000003-cli-oracle.md), [INT-000006](../08-INTEGRACOES/INT-000006-tnsnames.md) |

## 2. Preparacao (`FormCreate`, linhas 80-109)

- `TOracleExp.Create`, `CarregarListaUsuariosExport` (`DBA_USERS` com `DEFAULT_TABLESPACE NOT IN ('SYSTEM','SYSAUX')` e `USER_ID BETWEEN 100 AND 700`), usuario logado como primeiro item.
- `TClientDataSet` com campo `NOME_TABELA` para lista de tabelas personalizadas.
- `DetectarFerramentaOracle` (`where exp.exe`, `where expdp.exe`) + `CarregarAliasesOracleExp` (TNSNAMES).

## 3. Fluxo de exportacao (`btn_exportarClick`, 462-727)

1. Valida caminho do arquivo e usuario selecionado em `cbb_userExport`.
2. Determina `ServicoOracle` a partir do alias TNS selecionado.
3. Cria `C:\SiacDBManagerLogs` (`ForceDirectories`), define `Export_<schema>.log` e `Export_<schema>_SIAC.log`.
4. Se `chk_tabelasPersonalizadaExp`: monta `TABLES=(...)` ou `EXCLUDE=TABLE:"IN('...')"` (somente EXPDP).
5. **Sobrescreve** `FOracleExp.DumpFile` com `EXPORT_<USUARIO>.dmp` (BUG-023).
6. Monta `CmdPreview` (EXPDP ou EXP) com `userid=<schema>/<senha da sessao>@<alias>`.
7. `AppendToFile(LogFileSIAC, cabecalho + CmdPreview)` - **senha em texto claro no log** (SEG-002).
8. `MessageDlg` com preview + confirmacao; `FOracleExp.ExecutarComandoVisivel(CmdPreview)` (`cmd.exe /K`, nova console).
9. `AppendToFile` do rodape + `ShowMessage` de sucesso.

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-023 | Caminho escolhido no seletor e substituido por `EXPORT_<USUARIO>.dmp` | 610 |
| BUG-024 | Senha usada e a da sessao logada, mesmo para outro schema | 620, 636 |
| BUG-034 | `DetectarFerramentaOracle` exige `exp.exe` mesmo no modo EXPDP | `Classe.OracleExp.pas:179` |
| BUG-022 | Pares de handlers duplicados (`btn_addTabelas*` x2, `btn_excluirItem*` x2) | 145-206, 207-274, 417-460 |
| SEG-002 | Senha no comando, no preview e no log | 595, 673, 683 |
| SEG-015 | `cmd.exe /K` com concatenacao sem escaping | `Classe.OracleExp.pas:204` |
| TECH-025 | `AdicionarTabelaPersonalizada` (882-891) nao e chamada | - |

## 5. Evidencias

- `uViewOracleEXP.pas:462-727` (exportacao), `:80-109` (FormCreate), `:743-808` (aliases), `:810-879` (usuarios).
- `uViewMain.pas:1477-1488` (abertura da tela).
