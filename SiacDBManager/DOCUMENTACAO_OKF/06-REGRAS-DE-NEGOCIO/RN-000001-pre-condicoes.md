---
type: Business Rule
title: "RN-000001 - Empresa selecionada e conexao ativa"
description: "Antes de qualquer procedimento destrutivo exige vGbl_Empresa_id preenchido e DmModule.StatusConectado; falhas redirecionam para abas especificas."
id: RN-000001
tags: [siac-dbmanager, 06-regras-de-negocio, rn]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/uViewMain.pas
    title: "ValidaAtivacaoProcedimentos (737-772)"
---

# RN-000001 - Empresa selecionada e conexao ativa

## 1. Definicao

`TViewMain.ValidaAtivacaoProcedimentos` retorna `True` somente quando:

1. `vGbl_Empresa_id <> ''` (empresa selecionada no grid); e
2. `DmModule.StatusConectado = True` (sessao Oracle ativa).

## 2. Comportamento em falha

| Falha | Mensagem | Destino |
|---|---|---|
| Sem empresa | "Nenhuma empresa foi selecionada para o procedimento! ... Voce sera direcionado para tela Inicial." | `PageControl.ActivePageIndex := 0` |
| Sem conexao | "Uma conexao com banco de dados nao foi estabelecida! ... Voce sera direcionado para tela de configuracao." | `PageControl.ActivePageIndex := 2` |

Ambas usam `fnc_criar_menssagem(..., 'OK')` e retornam `False`.

## 3. Onde e aplicada (CONFIRMADO)

`action_TrocandoEmpresaExecute` (`:785`), `action_deletandoEmpresaExecute` (`:834`), `action_MovimentoFinanceiroExecute` (`:875`), `btn_deletandoEmpresasClick` (`:1034`), `act_MovimentacaoExecute` (`:930-937`, checagem propria), `act_ConversaoExecute` (`:930-937`, checagem propria).

> **Lacuna (SEG-004):** `btn_trocandoEmpresasClick` (`:1678`), `btn_excluirMovimentoClick` (`:1357`), `btn_excluirFinanceiroClick` (`:1328`), `btn_deletarCreditosClick` (`:1141`), `btn_deleteTriggersClick` (`:1186`) **nao chamam** a validacao. A analise de movimento faz sua propria checagem de conexao (`:1961-1967`), mas nao de empresa.

## 4. Estado global envolvido

`vGbl_Empresa_id` e `vGbl_RazaoSocial` sao gravados por [DOC-000002](../04-ELEMENTOS/CLASSES/DOC-000002-tclasseatualizacomponentestela.md) e lidos por praticamente todas as classes de dominio.

## 5. Evidencias

- `uViewMain.pas:737-772` (integral), `:2381-2412` (validacao dos campos de conexao).
- `uDataModule.pas:69-72` (`StatusConectado`).
