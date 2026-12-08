---
type: Feature
title: "FUNC-000018 - Controle de permissoes por usuario"
description: "Lista estatica de 9 usuarios define vGbl_UsuarioAutorizado; a verificacao protege apenas o acesso aos menus."
id: FUNC-000018
tags: [siac-dbmanager, 05-funcionalidades, func, seguranca]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: login
    resource: ../../Fontes/uViewlogin.pas
    title: "GerarListaUsuarios / UsuarioAutorizado"
  - id: main
    resource: ../../Fontes/uViewMain.pas
    title: "AplicarPermissoesUsuario / ValidarPermissaoAcao"
---

# FUNC-000018 - Controle de permissoes por usuario

## 1. Identificacao

| Campo | Valor |
|---|---|
| Modulo | Autenticacao e permissoes |
| Pontos de entrada | `uViewlogin.FormCreate` (`:54`), `uViewMain.FormShow` (`:705-708`), `AplicarPermissoesUsuario` (`:3026`), `ValidarPermissaoAcao` (`:3055`) |
| Regra | [RN-000012](../06-REGRAS-DE-NEGOCIO/RN-000012-permissoes.md) |
| Analise | [ANALISE-Permissoes](../04-ELEMENTOS/COMPONENTES/ANALISE-Permissoes.md) |

## 2. Comportamento

1. `GerarListaUsuarios` (`uViewlogin.pas:70-91`) popula `FListaUsuarios` com 9 nomes e copia para `vGbl_FListaUsuarios`.
2. `AplicarPermissoesUsuario(NomeUsuario)` compara (case-insensitive) e seta `vGbl_UsuarioAutorizado`.
3. O metodo **mantem todas as actions habilitadas** (`:3049-3052`): "Mantem tudo habilitado, mas a verificacao sera feita no clique".
4. `ValidarPermissaoAcao(NomeAcao)` exibe `MessageDlg('Acesso negado!')` e `Abort` se nao autorizado. Chamado em apenas 4 pontos: `act_ConversaoExecute` (`:927`), `act_MovimentacaoExecute` (`:964`), `act_EmpresasExecute` (`:947`), `btn_deleteTriggersClick` (`:1195`).
5. `img_logoEnableClick`/`img_logoDesableClick` verificam a flag diretamente para abrir o menu principal (`:2038`, `:2328`).

## 3. Lacuna (SEG-004)

| Acao destrutiva | Verificacao? |
|---|---|
| Exclusao de empresa, troca de CNPJ, transferencias | NAO |
| Limpeza de movimento (TRUNCATE), titulos, creditos | NAO |
| DROP USER, KILL SESSION, criar usuario, desativar objetos (parcial) | NAO / 1 SIM |
| Exportar/importar dump, e-mail de teste, relatorio | NAO |
| `act_ConfiguracaoExecute` (menu Config BD) | NAO |

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| SEG-003 | Lista de autorizados hardcoded no binario cliente | `uViewlogin.pas:81-90` |
| SEG-004 | Autorizacao nao cobre as acoes | ver tabela |
| BUG-002 | O login em si pode ser aceito/negado erroneamente pelo `<Ativo>` | `Api.Base.pas:151-154` |
| TECH-021 | `UsuarioAutorizado`/`GetFListaUsuarios` nao sao chamados (comparacao duplicada em `AplicarPermissoesUsuario`) | `uViewlogin.pas:93-106, 211-214` |
| DERIVADO | Nao ha papel/perfil: e binario (autorizado ou nao) | - |

## 5. Evidencias

- `uViewlogin.pas:54-106`, `uViewMain.pas:705-708, 927, 947, 964, 1195, 2036-2052, 2326-2342, 3026-3068`.
