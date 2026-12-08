---
type: Feature
title: "FUNC-000016 - Relatorio de cadastros (FastReport)"
description: "Abre a tela de relatorio de ficha de cadastro, carrega RelatorioFichaCadastro.fr3 e permite visualizar, editar o layout e exportar PDF/XLSX."
id: FUNC-000016
tags: [siac-dbmanager, 05-funcionalidades, func, relatorio]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/unit_RelCadastros.pas
    title: "unit_RelCadastros.pas (87 linhas)"
  - id: main
    resource: ../../Fontes/uViewMain.pas
    title: "btn_relatorioCadastroClick (1655-1665)"
---

# FUNC-000016 - Relatorio de cadastros (FastReport)

## 1. Identificacao

| Campo | Valor |
|---|---|
| Modulo | Relatorios e auditoria |
| Ponto de entrada | `btn_relatorioCadastroClick` (`uViewMain.pas:1655`) -> `TuViewRelCadastros.ShowModal` |
| Tela | [FORM-000007](../09-INTERFACES-VISUAIS/FORMULARIOS/FORM-000007-unit-relcadastros.md) |
| Integracao | [INT-000005](../08-INTEGRACOES/INT-000005-fastreport.md) |
| Componentes | `TfrxReport`, `TfrxDBDataset`, `TfrxPDFExport`, `TfrxXLSXExport`, `TOraQuery qry_relCadastros` |

## 2. Fluxo

1. `FormCreate` (`unit_RelCadastros.pas:74-85`): `qry_relCadastros.Session := DmModule.orsConexao`, `Close` + `Open` (SQL embutido no DFM, `:191+`, sobre `CADASTROS` + `CIDADES`); se existir `Relatorios\RelatorioFichaCadastro.fr3`, faz `LoadFromFile`.
2. `btn_confirmaClick` (`:55-58`): `relatorioCadastro.ShowReport()`.
3. `edt_editRelCadastroClick` (`:60-72`): se o `.fr3` nao existe, `SaveToFile`; depois `LoadFromFile` + `DesignReport` (abre o designer FastReport em runtime).
4. `btn_cancelarClick`: `Close`.

## 3. Achados

| ID | Achado | Linha |
|---|---|---|
| CFG-007 | O unico `.fr3` no repositorio e `Win32\Debug\Relatorios\Old_RelatorioFichaCadastro.fr3` (nome com prefixo `Old_`), mas o codigo espera `Relatorios\RelatorioFichaCadastro.fr3` - **arquivo ausente** | `unit_RelCadastros.pas:63,69,80` |
| BUG-042 | `FormCreate` abre `qry_relCadastros` sem checar `DmModule.StatusConectado` -> excecao se a tela for aberta sem conexao | `:76-78` |
| TECH-027 | Exports PDF/XLSX declarados no DFM mas **nenhum codigo** chama `Export` - apenas `ShowReport`/`DesignReport` | DFM |
| NAO ACESSIVEL | Conteudo/layout do `.fr3` real | - |
| DERIVADO | `qry_relCadastros` usa `SELECT CAD.*, CIF.NOME ...` com colunas de endereco de faturamento (ver DFM:191+) | DFM |

## 4. Evidencias

- `unit_RelCadastros.pas:1-87` (integral); `unit_RelCadastros.dfm:191+` (SQL); `uViewMain.pas:1655-1665`.
