---
type: Dependency Reference
title: "INICIALIZACAO - SIAC DBMANAGER"
description: "Bootstrap VCL linha a linha: login antes do form principal, DataModule por ultimo, ausencia de verificacao de ModalResult."
tags: [siac-dbmanager, 11-dependencias, inicializacao]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: dpr
    resource: ../../Fontes/SiacDBManager.dpr
    title: "SiacDBManager.dpr (51 linhas)"
---

# INICIALIZACAO - SIAC DBMANAGER

## 1. Sequencia (verbatim, `SiacDBManager.dpr:32-51`)

| Ordem | Linha | Instrucao | Observacao |
|---:|---|---|---|
| 1 | 33 | `Application.Initialize;` | bootstrap VCL |
| 2 | 34 | `Application.MainFormOnTaskbar := True;` | - |
| 3 | 37 | `form_login := Tform_login.Create(nil);` | **antes** de qualquer outro form |
| 4 | 38 | `form_login.ShowModal;` | bloqueia ate login/terminate |
| 5 | 39-40 | `form_login.Hide; form_login.Free;` | `ModalResult` **nao e verificado** |
| 6 | 43 | `Application.CreateForm(TViewMain, ViewMain);` | form principal |
| 7 | 44 | `Application.CreateForm(TViewMensagens, ViewMensagens);` | modal global |
| 8 | 45 | `//Application.CreateForm(TViewOracleIMP, ViewOracleIMP);` | comentado |
| 9 | 46 | `//Application.CreateForm(TfrmProgressBar, frmProgressBar);` | comentado |
| 10 | 47 | `Application.CreateForm(TFormTelaAguarde, FormTelaAguarde);` | unidade externa |
| 11 | 49 | `Application.CreateForm(TDmModule, DmModule);` | **por ultimo** |
| 12 | 50 | `Application.Run;` | loop de mensagens |

## 2. Consequencias da ordem

| Efeito | Evidencia |
|---|---|
| `uViewlogin.pas:169` protege `ViewMain.AplicarPermissoesUsuario` com `Assigned(ViewMain)` - sempre falso no login | permissoes aplicadas de fato em `uViewMain.FormShow:705-708` |
| `Api.Base.pas` escreve globais declaradas em `uViewMain` (`vGbl_FuncionarioId/Nome`) antes de `ViewMain` existir - variaveis de unit sao estaticas, funcionam, mas acoplam as unidades | `Api.Base.pas:7, 137-139` |
| `TViewMain.FormCreate` cria `TClasseLimparMovimento` x2 e `TClasseEmailLogs` **antes** da conexao Oracle | `uViewMain.pas:607-612` |
| `TfrmPrincipal` e `Tform_empresaDados` nunca sao instanciados | BUG-028 |
| `TfrmProgressBar` e criado sob demanda por `TProgressHelper` | `Classe.ProgressHelper.pas:28` |

## 3. Encerramento

`TViewMain.FormClose` chama `fnc_FecharSistema()` (`uViewMain.pas:601-604`), que exibe confirmacao e `Application.Terminate` (`:2496-2511`). `TViewMain.FormDestroy` libera `FLimpar`, `FBtnLimpar` e `Email` (`:614-619`).

## 4. Achados

| ID | Achado |
|---|---|
| TECH-011 | `ModalResult` do login ignorado |
| BUG-028 | Forms legados nao instanciados |
| TECH-016 | Conexao nao e testada na inicializacao (so no clique do usuario) |
| DERIVADO | Nao ha `try..finally` no bootstrap: excecao no login encerra o processo sem mensagem alem do `ShowMessage` interno |

## 5. Evidencias

- `SiacDBManager.dpr:1-51`; `uViewlogin.pas:109-180`; `uViewMain.pas:601-619, 621-710, 2496-2511`.
