---
type: Screen
title: "FORM-000006 - TViewOracleIMP"
description: "Tela 'DBA Oracle - Importar Banco de Dados': dump, FromUser/ToUser, alias TNS, tabelas e EXCLUDE."
id: FORM-000006
tags: [siac-dbmanager, 09-interfaces-visuais, form, backup]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: pas
    resource: ../../../Fontes/uViewOracleIMP.pas
    title: "uViewOracleIMP.pas (794 linhas)"
  - id: dfm
    resource: ../../../Fontes/uViewOracleIMP.dfm
    title: "uViewOracleIMP.dfm (13.168 bytes)"
---

# FORM-000006 - TViewOracleIMP

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TViewOracleIMP = class(TForm)` |
| Caption | `DBA Oracle - Importar Banco de Dados` |
| Criacao | `uViewMain.btn_importBkpClick` (`uViewMain.pas:1490-1501`) |
| Estado | `FOracleImpExp: TOracleImpExp`, `FTabelasPersonalizadas: TStringList` |

## 2. Controles principais

| Controle | Funcao |
|---|---|
| `edt_diretorioArquivo` | caminho do dump |
| `btn_carregarArquivo` | `TFileOpenDialog`; em IMPDP consulta `DBA_DIRECTORIES` |
| `edt_userExport` / `edt_userDestino` | `FromUser` / `ToUser` (REMAP_SCHEMA) |
| `cbx_tnsAlias` | alias TNS |
| `chk_UtilizarImpDP` | alterna IMP <-> IMPDP |
| `chk_tabelasPersonalizada` | habilita lista de tabelas |
| `edt_inserirTabelas`, `btn_addTabelas`, `btn_addTabelasLista`, `btn_excluirItem` | manutencao da lista |
| `cbb_addExclude` | `TABLES` / `Exclude` |
| `dbgrd_containerTabelasPersonalizadas` | `TClientDataSet` (`NOME_TABELA`) |
| `btn_importar` | monta e executa o comando |
| `lbl_status`, `lbl_status_pasta` | feedback |

## 3. Eventos

`FormCreate` (`:82-118`), `chk_UtilizarImpDPClick` (`:144`), `btn_addTabelasClick` (`:160`), `btn_addTabelasListaClick` (`:195`), `btn_carregarArquivoClick` (`:299`), `btn_excluirItemClick` (`:377`), `btn_importarClick` (`:414`), `CarregarAliasesOracle` (`:699`), `FormDestroy` (`:768`).

## 4. Achados

| ID | Achado |
|---|---|
| BUG-026 | `chk_UtilizarImpDPClick` faz `Items.Delete(IndexOf('Exclude'))` sem checar `-1` (`:155`) |
| BUG-021 | `btn_excluirItemClick` faz `FTabelasPersonalizadas.Delete(IndexOf(...))` sem checar `-1` (`:405`) |
| SEG-002 | Senha no comando/preview/log |
| TECH-026 | `StartTime` medido e nunca usado (`:618`) |
| NAO ACESSIVEL | Captura de tela |

## 5. Evidencias

- `uViewOracleIMP.pas:14-70` (declaracao), `:82-118`, `:414-644`; `uViewOracleIMP.dfm`.
