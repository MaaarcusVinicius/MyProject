---
type: Code Analysis
title: "ANALISE - Login e permissoes"
description: "Lista estatica de 9 usuários autorizados, flag vGbl_UsuarioAutorizado e os pontos onde ValidarPermissaoAcao e (ou nao e) chamado."
tags: [siac-dbmanager, 04-elementos, analise, seguranca]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: login
    resource: ../../../Fontes/uViewlogin.pas
    title: "uViewlogin.pas (217 linhas)"
  - id: main
    resource: ../../../Fontes/uViewMain.pas
    title: "uViewMain.pas (permissoes)"
---

# ANALISE - Login e permissoes

## 1. Fluxo de autenticacao (CONFIRMADO)

1. `.dpr:36-41` cria `Tform_login` e chama `ShowModal` **antes** de qualquer outro form.
2. `FormCreate` (`uViewlogin.pas:54-63`) cria `FListaUsuarios`, chama `GerarListaUsuarios` e copia para `vGbl_FListaUsuarios`.
3. `btn_confirmaLoginClick` (109-180): valida usuario/senha nao vazios, cifra a senha (`SIAC_CriptografarSenha`), monta envelope SOAP, `TApi.Post`, e se `Resposta` -> `vGbl_UserLogin := Trim(edt_userName.Text)`, `ModalResult := mrOk`.
4. `AplicarPermissoesUsuario` so e chamada se `Assigned(ViewMain)` (linha 169) - o que e **falso** neste momento. As permissoes sao aplicadas de fato em `uViewMain.FormShow:705-708`.
5. O `.dpr` **nao verifica** `ModalResult`: se o usuario fechar a tela de login com ESC/ALT+F4, `Application.Terminate` e chamado (`uViewlogin.pas:201-208`); mas `btn_fechar` tambem termina. Nao ha outro caminho de saida do modal sem `mrOk` alem de `Terminate`. **Classificacao:** DERIVADO.

## 2. Lista de autorizados (verbatim, `uViewlogin.pas:81-90`)

| # | Usuario | Papel (comentario) |
|---:|---|---|
| 1 | `marcus` | Analista de Sistemas |
| 2 | `EMILIO` | Analista de Sistemas - Teste |
| 3 | `wandersonb` | Analista Implantacao |
| 4 | `FILEMON` | Analista Implantacao |
| 5 | `ricardogomes` | Analista Implantacao |
| 6 | `LUCASARAUJO` | Analista Suporte |
| 7 | `ALINE` | Analista Suporte Fiscal |
| 8 | `victor` | Gerente de Suporte |
| 9 | `KLEYSON` | Gerente de Implantacao |

`UsuarioAutorizado(NomeUsuario)` (93-106) compara com `SameText`; `AplicarPermissoesUsuario` (3026-3053) compara com `LowerCase` e grava `vGbl_UsuarioAutorizado`.

## 3. Cobertura da verificacao (CONFIRMADO)

| Ponto | Chama `ValidarPermissaoAcao`? |
|---|---|
| `act_EmpresasExecute` (947) | SIM |
| `act_MovimentacaoExecute` (964) | SIM |
| `act_ConversaoExecute` (927) | SIM |
| `btn_deleteTriggersClick` (1195) | SIM |
| `img_logoEnableClick` / `img_logoDesableClick` (2038, 2328) | SIM (via flag direta) |
| `act_ConfiguracaoExecute` (916) | **NAO** |
| `act_HomeExecute` | **NAO** |
| Todos os botoes destrutivos (excluir empresa, trocar CNPJ, TRUNCATE, excluir titulos/creditos, DROP USER, KILL SESSION, criar usuario, exp/imp) | **NAO** |

> **SEG-004:** a autorizacao protege apenas o **acesso aos menus**, nao as acoes. Como `AplicarPermissoesUsuario` mantem `act_*.Enabled := True` e `btn_deleteTriggers.Enabled := True` (3049-3052), um usuario nao autorizado que chegue a uma aba (por `PageControl.ActivePageIndex`) executa rotinas destrutivas.

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| SEG-003 | Lista de autorizados hardcoded no cliente (burlavel) | 81-90 |
| SEG-004 | Verificacao de permissao ausente nas acoes destrutivas | ver tabela §3 |
| BUG-002 | Resultado real do login ignorado (ver ANALISE-Api.Base) | `Api.Base.pas:151-154` |
| TECH-011 | `Api.Free` fora do `try..finally` | 179 |
| TECH-021 | `lbl_teste`/`lbl_teste1`, `UsuarioAutorizado` e `GetFListaUsuarios` nao tem chamada identificada | 27-28, 93-106, 211-214 |
| DERIVADO | `vGbl_FuncionarioAtivo` e declarado mas nunca atribuido (o `<Ativo>` do SOAP so afeta o `Result`) | `uViewMain.pas:563` |

## 5. Evidencias

- `uViewlogin.pas:54-106` (lista), `:109-180` (login), `:183-216` (teclado/fechar).
- `uViewMain.pas:3026-3068` (permissoes), `:2036-2052`, `:2326-2342` (menu), `:705-708` (FormShow).
- `SiacDBManager.dpr:36-41`.
