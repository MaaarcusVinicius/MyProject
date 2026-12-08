---
type: Screen
title: "FORM-000007 - TuViewRelCadastros"
description: "Tela de relatorio de ficha de cadastro com FastReport: visualizar, editar layout e (potencialmente) exportar PDF/XLSX."
id: FORM-000007
tags: [siac-dbmanager, 09-interfaces-visuais, form, relatorio]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: pas
    resource: ../../../Fontes/unit_RelCadastros.pas
    title: "unit_RelCadastros.pas (87 linhas)"
  - id: dfm
    resource: ../../../Fontes/unit_RelCadastros.dfm
    title: "unit_RelCadastros.dfm (61.152 bytes)"
---

# FORM-000007 - TuViewRelCadastros

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TuViewRelCadastros = class(TForm)` |
| Caption | `Visualizar` |
| Criacao | `uViewMain.btn_relatorioCadastroClick` (`uViewMain.pas:1655-1665`), `ShowModal` |
| Componentes | `qry_relCadastros`, `ds_relCadastros`, `relatorioCadastro: TfrxReport`, `Frx_cadastro: TfrxDBDataset`, `frxPDFExport1`, `frxXLSXExport1`, `btn_confirma`, `btn_cancelar`, `edt_editRelCadastro` |

## 2. Eventos

| Evento | Comportamento |
|---|---|
| `FormCreate` | `qry_relCadastros.Session := DmModule.orsConexao`; `Close` + `Open`; `LoadFromFile('Relatorios\RelatorioFichaCadastro.fr3')` se existir |
| `btn_confirmaClick` | `relatorioCadastro.ShowReport()` |
| `btn_cancelarClick` | `Close` |
| `edt_editRelCadastroClick` | se `.fr3` nao existe, `SaveToFile`; `LoadFromFile`; `DesignReport` |

## 3. Achados

| ID | Achado |
|---|---|
| CFG-007 | Unico `.fr3` e `Old_RelatorioFichaCadastro.fr3` no build Debug; caminho esperado nao existe |
| BUG-042 | `FormCreate` abre query sem checar conexao |
| TECH-027 | Exports PDF/XLSX declarados mas nao acionados |
| NAO ACESSIVEL | Layout do relatorio |

## 4. Evidencias

- `unit_RelCadastros.pas:1-87`; `unit_RelCadastros.dfm:191+` (SQL); `uViewMain.pas:1655-1665`.
