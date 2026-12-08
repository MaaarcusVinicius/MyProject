---
type: Screen
title: "FORM-000002 - Tform_login"
description: "Tela de login do tecnico com usuario/senha, lista de autorizados e chamada SOAP; exibida antes de qualquer outro form."
id: FORM-000002
tags: [siac-dbmanager, 09-interfaces-visuais, form]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: pas
    resource: ../../../Fontes/uViewlogin.pas
    title: "uViewlogin.pas (217 linhas)"
  - id: dfm
    resource: ../../../Fontes/uViewlogin.dfm
    title: "uViewlogin.dfm (129.299 bytes)"
---

# FORM-000002 - Tform_login

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `Tform_login = class(TForm)` |
| Criacao | `SiacDBManager.dpr:37` (`Create(nil)` + `ShowModal`), **antes** de `ViewMain`/`DmModule` |
| Caption no DFM | `X` (valor residual) |
| Componentes | `pnl_fundo`, `img_login`, `pnl_uLogin`, `edt_userName`, `edt_userSenha`, `pnl_botaoLogin`, `btn_confirmaLogin`, `btn_fechar`, `lbl_teste`, `lbl_teste1` |
| Estado | `FListaUsuarios: TStringList` (privado) |

## 2. Eventos

| Evento | Comportamento |
|---|---|
| `FormCreate` | cria lista, chama `GerarListaUsuarios`, copia para `vGbl_FListaUsuarios` |
| `btn_confirmaLoginClick` | valida campos, cifra senha, `TApi.Post`, seta `vGbl_UserLogin`, `ModalResult := mrOk` |
| `btn_fecharClick` | `Application.Terminate` |
| `edt_userSenhaKeyDown` | Enter -> confirma login |
| `FormKeyDown` | Enter -> `Perform(40,0,0)` (Tab), ESC/ALT+F4 -> `Application.Terminate` |
| `FormDestroy` | libera `FListaUsuarios` |

## 3. Achados

| ID | Achado |
|---|---|
| SEG-003 | Lista de 9 usuarios autorizados hardcoded |
| BUG-002 | Resultado do SOAP ignorado |
| TECH-011 | `Api.Free` fora do `finally` |
| TECH-021 | `lbl_teste`/`lbl_teste1` e `UsuarioAutorizado()` sem uso |
| DERIVADO | `ModalResult` nao e verificado pelo `.dpr`: a unica saida sem `mrOk` e `Application.Terminate` |

## 4. Evidencias

- `uViewlogin.pas:12-42` (declaracao), `:54-216` (implementacao); `SiacDBManager.dpr:36-41`.
