---
type: Screen
title: "FORM-000004 - TfrmProgressBar"
description: "Barra de progresso com overlay translucido sobre a janela principal durante operacoes em lote."
id: FORM-000004
tags: [siac-dbmanager, 09-interfaces-visuais, form]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: pas
    resource: ../../../Fontes/uViewProgressBar.pas
    title: "uViewProgressBar.pas (112 linhas)"
  - id: helper
    resource: ../../../Fontes/Classe.ProgressHelper.pas
    title: "Classe.ProgressHelper.pas"
---

# FORM-000004 - TfrmProgressBar

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TfrmProgressBar = class(TForm)` |
| Criacao | **Nao** auto-criada (`.dpr:46` comentado); instanciada por `TProgressHelper.Create` |
| Caption no DFM | `frmProgressBar` |
| Componentes | `pnl_fundo`, `ProgressBar1`, `lblStatus`, `lbl_statusProcesso`, `img_progressBar` |
| Estado privado | `FFormTranslucido: TForm` |

## 2. Overlay translucido (`CriarFormTranslucido`, `:39-63`)

Cria um `TForm` com `BorderStyle = bsNone`, `AlphaBlend = True`, `AlphaBlendValue = 125`, `Color = clBlack`, `FormStyle = fsStayOnTop`, `ShowInTaskbar = False`, dimensions copiadas de `ViewMain.Left/Top/Width/Height`, e `Show` + `BringToFront`.

## 3. Eventos

| Evento | Comportamento |
|---|---|
| `FormCreate` | cria overlay |
| `FormDestroy` | `Close` + `Free` do overlay |
| `IniciarProcesso` (publico) | `FFormTranslucido.Enabled := True`, `BringToFront`, `Self.Show` |
| `FinalizarProcesso` (publico) | `Enabled := False`, `Hide`, `Self.Hide` |

> `TProgressHelper` **nao chama** `IniciarProcesso`/`FinalizarProcesso`: usa `Show`/`Hide` diretos. Os metodos publicos sao codigo morto (TECH-030).

## 4. Achados

| ID | Achado |
|---|---|
| TECH-012 | Comentario "bloqueia interacao no fundo" mas `Enabled := True` nao bloqueia a janela principal |
| TECH-030 | `IniciarProcesso`/`FinalizarProcesso` sem chamada |
| TECH-015 | `lblStatus` declarado no DFM e nao usado (`Classe.ProgressHelper.pas:46` comentado) |
| DERIVADO | Overlay depende de `uViewMain.ViewMain` ja existir ( criado em `.dpr:43`) |

## 5. Evidencias

- `uViewProgressBar.pas:11-26, 39-109`; `Classe.ProgressHelper.pas:26-74`; `SiacDBManager.dpr:46`.
