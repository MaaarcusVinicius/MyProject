---
type: Controller
title: "DOC-000013 - TProgressHelper"
description: "Wrapper de TfrmProgressBar: Start/Step/Finish/UpdateCaption para operacoes longas com overlay translucido."
id: DOC-000013
tags: [siac-dbmanager, 04-elementos, doc, ui]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/Classe.ProgressHelper.pas
    title: "Classe.ProgressHelper.pas (78 linhas)"
---

# DOC-000013 - TProgressHelper

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TProgressHelper = class` |
| Unidade | `Classe.ProgressHelper` |
| Arquivo | `Fontes\Classe.ProgressHelper.pas` |
| Declaracao | linhas 10-20 |
| Campo | `FProgressForm: TfrmProgressBar` |
| Usada por | `Classe.LimparMovimento.pas:272,326`, `Classe.MovimentoFinanceiro.pas:461,490`, `unit_empresasDados.pas:86,95,170,175,254,268`, `uViewMain.pas:1029,1199,1684,1711` |

## 2. Finalidade

Padronizar a barra de progresso das operacoes em lote (geracao/execucao de scripts, TRUNCATE, exclusao de titulos/creditos).

## 3. Membros

| Metodo | Decl./Impl. | Comportamento |
|---|---|---|
| `Create` | 14 / 26 | `TfrmProgressBar.Create(nil)` (dispara `FormCreate` -> overlay translucido) |
| `Destroy` | 15 / 31 | Libera o form |
| `Start(AMax, ACaption)` | 16 / 37 | `Min=0`, `Max=AMax`, `Position=0`, limpa `lbl_statusProcesso`, `Show` + `Update` |
| `Step(AMessage)` | 17 / 53 | `StepBy(1)` e atualiza `lbl_statusProcesso` |
| `Finish` | 18 / 62 | `Hide` (nao libera) |
| `UpdateCaption(ACaption)` | 19 / 67 | Atualiza `Caption` do form |

## 4. Relacao com `TfrmProgressBar`

`uViewProgressBar.pas:39-63` cria um `TForm` overlay com `AlphaBlendValue := 125`, `fsStayOnTop`, dimensions copiadas de `ViewMain`. O comentario da linha 46 diz "bloqueia interacao no fundo", mas o codigo usa `Enabled := True` (form ativo) - **nao bloqueia** a janela principal. `IniciarProcesso`/`FinalizarProcesso` (linhas 89-109) nao sao chamados por `TProgressHelper`.

## 5. Achados

| ID | Achado | Linha |
|---|---|---|
| TECH-012 | Overlay com `Enabled := True` nao bloqueia cliques; comentario contradiz codigo | `uViewProgressBar.pas:46` |
| TECH-015 | `//FProgressForm.lblStatus.Caption := ''` (linha 46) - `lblStatus` existe no DFM mas nao e usado | 46 |
| DERIVADO | `Start` pode ser chamado duas vezes no mesmo helper (ex.: `unit_empresasDados.pas:104` e `:125`), reiniciando `Position` | 37-51 |
| NAO APLICAVEL | Nao ha thread: o progresso e atualizado na mesma thread da UI com `Update()` | 59 |

## 6. Evidencias

- `Classe.ProgressHelper.pas:26-74` (integral).
- `uViewProgressBar.pas:39-109` (overlay).
