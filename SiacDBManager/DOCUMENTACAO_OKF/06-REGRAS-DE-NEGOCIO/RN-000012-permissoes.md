---
type: Business Rule
title: "RN-000012 - Autorizacao por lista estatica de usuarios"
description: "vGbl_UsuarioAutorizado e true apenas para 9 logins hardcoded; ValidarPermissaoAcao protege somente 4 pontos."
id: RN-000012
tags: [siac-dbmanager, 06-regras-de-negocio, rn, seguranca]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: login
    resource: ../../Fontes/uViewlogin.pas
    title: "GerarListaUsuarios (70-91)"
  - id: main
    resource: ../../Fontes/uViewMain.pas
    title: "AplicarPermissoesUsuario / ValidarPermissaoAcao"
---

# RN-000012 - Autorizacao por lista estatica de usuarios

## 1. Definicao

`vGbl_FListaUsuarios` contem 9 entradas (verbatim): `marcus`, `EMILIO`, `wandersonb`, `FILEMON`, `ricardogomes`, `LUCASARAUJO`, `ALINE`, `victor`, `KLEYSON` (`uViewlogin.pas:81-90`).

`AplicarPermissoesUsuario(NomeUsuario)` (`uViewMain.pas:3026-3053`) compara com `LowerCase` e seta `vGbl_UsuarioAutorizado`. Inicializado como `False` no `var` da unit (`:565`).

## 2. Pontos protegidos

| Ponto | Mecanismo |
|---|---|
| `act_EmpresasExecute` (`:947`) | `ValidarPermissaoAcao('Menu: Empresas')` |
| `act_MovimentacaoExecute` (`:964`) | `ValidarPermissaoAcao('Menu: Movimentacao')` |
| `act_ConversaoExecute` (`:927`) | `ValidarPermissaoAcao('Menu: Conversao')` |
| `btn_deleteTriggersClick` (`:1195`) | `ValidarPermissaoAcao('Botao: Deletar Triggers')` |
| `img_logoEnableClick`/`img_logoDesableClick` | checagem direta da flag + `Abort` |

`ValidarPermissaoAcao` usa `MessageDlg('Acesso negado!')` + `Abort`.

## 3. Achados

| ID | Achado | Linha |
|---|---|---|
| SEG-003 | Lista hardcoded no cliente, sem consulta a servico de identidade | 81-90 |
| SEG-004 | 14 acoes destrutivas sem verificacao | ver [ANALISE-Permissoes](../04-ELEMENTOS/COMPONENTES/ANALISE-Permissoes.md) |
| TECH-021 | `UsuarioAutorizado()` e `GetFListaUsuarios()` nao sao usados; a comparacao e duplicada | `uViewlogin.pas:93-106, 211-214` |
| DERIVADO | Nao ha perfil/papel: autorizacao binaria | - |
| DERIVADO | `AplicarPermissoesUsuario` mantem `act_*.Enabled := True` explicitamente | 3049-3052 |

## 4. Evidencias

- `uViewlogin.pas:54-106`; `uViewMain.pas:705-708, 927, 947, 964, 1195, 2036-2052, 2326-2342, 3026-3068`.
