---
type: Screen
title: "FORM-000005 - TViewOracleEXP"
description: "Tela 'DBA Oracle - Exportar Banco de Dados': schema, arquivo, alias TNS, tabelas personalizadas e preview do comando."
id: FORM-000005
tags: [siac-dbmanager, 09-interfaces-visuais, form, backup]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: pas
    resource: ../../../Fontes/uViewOracleEXP.pas
    title: "uViewOracleEXP.pas (894 linhas)"
  - id: dfm
    resource: ../../../Fontes/uViewOracleEXP.dfm
    title: "uViewOracleEXP.dfm (12.902 bytes)"
---

# FORM-000005 - TViewOracleEXP

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TViewOracleEXP = class(TForm)` |
| Caption | `DBA Oracle - Exportar Banco de Dados` |
| Criacao | `uViewMain.btn_exportBkpClick` (`uViewMain.pas:1477-1488`) |
| Estado | `FOracleExp: TOracleExp`, `FTabelasPersonalizadas: TStringList` |

## 2. Controles principais

| Controle | Funcao |
|---|---|
| `edt_diretorioArquivoExp` | caminho do `.DMP` |
| `btn_salvarArquivo` | `TFileSaveDialog` / diretorio `DATA_PUMP_DIR` |
| `cbb_userExport` | schema a exportar (`DBA_USERS`) |
| `cbx_tnsAlias` | alias TNS (`ALIAS | HOST`) |
| `chk_UtilizarExpDP` | alterna EXP <-> EXPDP |
| `chk_tabelasPersonalizadaExp` | habilita lista de tabelas |
| `edt_inserirTabelasExp`, `btn_addTabelasExp`, `btn_addTabelasListaExp`, `btn_excluirItemExp` | manutencao da lista |
| `dbgrd_containerTabelasPersonalizadasExp` | `TClientDataSet` com `NOME_TABELA` |
| `cbb_addExcludeExp` | `TABLES` / `Exclude` (Exclude so com EXPDP) |
| `btn_exportar` | monta e executa o comando |
| `lbl_statusExp`, `lbl_status_pastaExp` | feedback |

## 3. Eventos

`FormCreate` (`:80-109`), `chk_*Click`, `btn_addTabelas*`, `btn_excluirItem*`, `btn_salvarArquivoClick` (`:380`), `btn_exportarClick` (`:462`), `CarregarAliasesOracleExp` (`:743`), `CarregarListaUsuariosExport` (`:810`), `FormDestroy`.

## 4. Achados

| ID | Achado |
|---|---|
| BUG-022 | Pares de handlers duplicados (`:145` vs `:173`, `:207` vs `:276`, `:417` vs `:425`) |
| BUG-023 | `btn_exportarClick` sobrescreve o arquivo escolhido com `EXPORT_<U>.dmp` (`:610`) |
| BUG-026 | `chk_UtilizarExpDPClick` remove `Exclude` sem checar `IndexOf >= 0` (`:139-140` - aqui **correto**, diferente do IMP) |
| SEG-002 | Senha no preview/log |
| TECH-025 | `AdicionarTabelaPersonalizada` (`:882`) sem chamada |
| NAO ACESSIVEL | Captura de tela |

## 5. Evidencias

- `uViewOracleEXP.pas:14-68` (declaracao), `:80-109`, `:462-727`; `uViewOracleEXP.dfm`.
