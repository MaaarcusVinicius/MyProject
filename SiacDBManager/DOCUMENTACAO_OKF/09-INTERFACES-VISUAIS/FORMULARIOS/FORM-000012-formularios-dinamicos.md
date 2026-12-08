---
type: Screen
title: "FORM-000012 - Formularios criados em runtime"
description: "Tres formularios sem .dfm: ListView de parametros Oracle, Memo de tabelas protegidas e Memo de lista de tabelas (EXP/IMP)."
id: FORM-000012
tags: [siac-dbmanager, 09-interfaces-visuais, form]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: dba
    resource: ../../../Fontes/Classe.DBA.Oracle.pas
    title: "ExecutarBindsOracle (224-441)"
  - id: main
    resource: ../../../Fontes/uViewMain.pas
    title: "btn_addListaProtegidaClick (2226-2318)"
  - id: exp
    resource: ../../../Fontes/uViewOracleEXP.pas
    title: "btn_addTabelasListaExpClick (276-378)"
---

# FORM-000012 - Formularios criados em runtime

## 1. Inventario

| # | Onde | Classe | Conteudo | Exibicao |
|---:|---|---|---|---|
| 1 | `Classe.DBA.Oracle.pas:392-440` | `TForm` + `TListView` | parametros Oracle (colunas "Parametro"/"Valor"), zebra + cores de conformidade, `CustomSort` | `ShowModal`, 700x500, fonte Segoe UI 10 |
| 2 | `uViewMain.pas:2233-2317` | `TForm` + `TMemo` + 2 `TButton` | "Adicionar Tabelas Protegidas" (textos de exemplo `TABELA1..4`) | `ShowModal`, 600x400, `Color = clTeal` |
| 3 | `uViewOracleEXP.pas:207-274` / `:276-378` e `uViewOracleIMP.pas:195-297` | `TForm` + `TMemo` + 2 `TButton` | "Adicionar Lista de Tabelas" (uma tabela por linha) | `ShowModal`, 600x400 |

## 2. Padrao comum

Todos sao criados com `TForm.Create(nil)`, configurados por codigo (`Caption`, `BorderStyle`, `Position`, `Width`, `Height`, `Font`), populados com controles `Create(...)` + `Parent`, exibidos com `ShowModal` e liberados no `finally` (`MemoForm.Free` / `ListViewForm.Free`). Botoes usam `ModalResult = mrOk/mrCancel`.

## 3. Achados

| ID | Achado |
|---|---|
| BUG-021 | O Memo de tabelas protegidas ja vem com `TABELA1..TABELA4`; se o usuario confirmar sem apagar, esses nomes entram na whitelist (`uViewMain.pas:2254-2259, 2297-2302`) |
| BUG-018 | `if BtnCancel.ModalResult = mrOk then` (condicao impossivel) em `:2284` |
| TECH-032 | `TListView.CustomSort(@ListCompare, 0)` com funcao local `stdcall` (`:231-246`) - padrao Win32 antigo |
| DERIVADO | Nenhum desses formularios tem DFM: nao aparecem no inventario de 11 `.dfm`, mas sao telas reais |

## 4. Evidencias

- `Classe.DBA.Oracle.pas:224-441`; `uViewMain.pas:2226-2318`; `uViewOracleEXP.pas:207-274, 276-378`; `uViewOracleIMP.pas:195-297`.
