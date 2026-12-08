---
type: Feature
title: "FUNC-000009 - KILL SESSION e DROP USER"
description: "Encerra sessoes Oracle e remove usuarios a partir de cliques nas colunas KILL e DROP USER dos grids."
id: FUNC-000009
tags: [siac-dbmanager, 05-funcionalidades, func]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/uViewMain.pas
    title: "DBGrid_CarregarSessionCellClick / DBGrid_CarregarUsuariosCellClick"
  - id: cls
    resource: ../../Fontes/Classe.DBA.Oracle.pas
    title: "ExecutarKillSession / ExecutarDropUser"
---

# FUNC-000009 - KILL SESSION e DROP USER

## 1. Identificacao

| Campo | Valor |
|---|---|
| Modulo | Administracao Oracle |
| Pontos de entrada | `DBGrid_CarregarSessionCellClick` (`uViewMain.pas:2767`), `DBGrid_CarregarUsuariosCellClick` (`:2827`) |
| Classe | [DOC-000005](../04-ELEMENTOS/CLASSES/DOC-000005-tclasseconsultabd.md) |
| Tela | [FORM-000001](../09-INTERFACES-VISUAIS/FORMULARIOS/FORM-000001-uviewmain.md) |

## 2. Fluxo KILL SESSION

1. Usuario clica na coluna com `Title.Caption = 'KILL'` (desenhada como botao "Remover", `:2789-2826`).
2. `InicioTelaAguarde()` -> `ExecutarKillSession()` -> `FimTelaAguarde()`.
3. `ExecutarKillSession` (`:2754`) cria **nova** `TClasseConsultaBD` e chama `ExecutarKillSession(SID, SERIAL)`.
4. `Classe.DBA.Oracle.pas:455-467` monta:
   - `ALTER SYSTEM DISCONNECT SESSION '<sid>,<serial>' IMMEDIATE`
   - `ALTER SYSTEM KILL SESSION '<sid>,<serial>' IMMEDIATE`
5. Modal de sucesso com `USERNAME`, `PROGRAM`, `TERMINAL`; recarrega sessoes com `FConsultaBD.CarregarSessoesAtivas`.

## 3. Fluxo DROP USER

1. Clique na coluna `DROP USER` (desenhada como botao vermelho, `:2533-2569`).
2. Confirmacao "DESEJA REALMENTE DELETAR ESTE USUARIO? ESTA ACAO NAO PODERA SER REVERTIDA."
3. `InicioTelaAguarde` -> `ExecutarOpcaoDeletarUser` -> `DROP USER <USERNAME> CASCADE`.
4. Em excecao: modal "Nao foi possivel excluir o usuario selecionado, existem sessoes ativas".
5. Recarrega tablespace e usuarios.

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| **BUG-006** | `ExecutarKillSession` chama `SetSQL` **duas vezes**: o `DISCONNECT` e sobrescrito pelo `KILL`; alem disso usa `FExecutarDropUser` em vez de `FExecutarKillSession` | `Classe.DBA.Oracle.pas:462-466` |
| BUG-007 | `DROP USER` concatena `USERNAME` diretamente, sem validacao | `:449` |
| SEG-008 | DDL destrutivo irreversivel sem restricao de schema/sistema | `:445-467` |
| SEG-004 | Sem `ValidarPermissaoAcao` | `uViewMain.pas:2767, 2827` |
| TECH-024 | Cada acao cria e destroi uma `TClasseConsultaBD` nova (9 wrappers), alem da instancia global `FConsultaBD` | 2746, 2758 |
| DERIVADO | A coluna `DROP_USER` ja vem pronta do SQL (`'DROP USER ' || USERNAME || ' CASCADE; '`), mas a acao usa `USERNAME` e monta o comando na classe | `Classe.DBA.Oracle.pas:578` |

## 5. Evidencias

- `uViewMain.pas:2742-2765`, `:2767-2787`, `:2827-2880`.
- `Classe.DBA.Oracle.pas:445-467`.
