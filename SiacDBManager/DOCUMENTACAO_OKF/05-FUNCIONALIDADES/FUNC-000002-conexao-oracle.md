---
type: Feature
title: "FUNC-000002 - Conexao e desconexao Oracle"
description: "Conecta ao Oracle com usuario/senha/servidor informados na aba de configuracao, em modo ODAC Direct, e controla o estado visual."
id: FUNC-000002
tags: [siac-dbmanager, 05-funcionalidades, func]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/uViewMain.pas
    title: "BtConectarClick / BtDesconectarClick"
  - id: dm
    resource: ../../Fontes/uDataModule.pas
    title: "uDataModule.pas"
---

# FUNC-000002 - Conexao e desconexao Oracle

## 1. Identificacao

| Campo | Valor |
|---|---|
| Modulo | Conexao e empresas |
| Ponto de entrada | `BtConectarClick` (`uViewMain.pas:2381`), `BtDesconectarClick` (`:2464`) |
| Tela | [FORM-000001](../09-INTERFACES-VISUAIS/FORMULARIOS/FORM-000001-uviewmain.md), aba `PageConfigBD` (indice 2) |
| Classe | [DOC-000017](../04-ELEMENTOS/CLASSES/DOC-000017-tdmmodule.md) |
| Regra | [RN-000001](../06-REGRAS-DE-NEGOCIO/RN-000001-pre-condicoes.md) |

## 2. Entradas

`eUsuario` (`TEdit`), `eSenha` (`TEdit`, texto claro na UI), `eServidor` (`TEdit`). Os tres sao obrigatorios; a falta de qualquer um gera modal `fnc_criar_menssagem` + `SetFocus` + `Abort` (linhas 2384-2412).

## 3. Fluxo de conexao

1. `DmModule.ConectarBd(eUsuario.Text, eSenha.Text, eServidor.Text)`.
2. `TDmModule` seta `orsConexao.Username/Password/Server`, `Options.Direct := True`, `Connected := True`; excecao silenciosa -> `False` (`uDataModule.pas:36-54`).
3. Sucesso: `CtrlBotoes(True)` (desabilita campos e botao conectar, pinta shapes de `clTeal`), modal de sucesso, `qryEmpresas.Open`, `dbPrincipalEmpresas.Visible := True`, troca imagem de fundo, habilita `pnl_btnInfoOracle`.
4. Falha: `CtrlBotoes(False)` + modal "Verifique as configuracoes de conexao".

> `qryEmpresas` e uma `TOraQuery` do DFM com SQL de `EMPRESAS` + 5 subconsultas de contagem (`CADASTROS`, `FUNCIONARIOS`, `FINANCEIRO`, `PRODUTOS/PRODUTOS_EMPRESAS`, `ESTOQUES`) - ver [DAD-000001](../07-BANCO-DE-DADOS/TABELAS/DAD-000001-empresas.md).

## 4. Desconexao

`DesconectarBd` -> `CtrlBotoes(False)`, imagem de fundo opaca, esconde `pnl_btnInfoOracle`/`pnl_deleteTriggers`/`pnl_configBancoDados`, chama `AtualizarVariaveisGlobais` (que, com o dataset possivelmente fechado, zera as globais), esconde `dbPrincipalEmpresas` e `lbl_versaoOracle`.

## 5. Achados

| ID | Achado | Linha |
|---|---|---|
| TECH-016 | Excecao de conexao engolida sem detalhe tecnico | `uDataModule.pas:48-53` |
| CFG-002 | Nenhuma configuracao externa; credenciais so na UI | - |
| SEG-002 | Senha reutilizada em texto claro nos comandos exp/imp | `uViewOracleEXP.pas:620` |
| DERIVADO | `qryEmpresas` nao e fechada na desconexao | 2464-2494 |

## 6. Evidencias

- `uViewMain.pas:2381-2494`, `:2513-2531`; `uDataModule.pas:36-72`; `uViewMain.dfm:12016-12040` (SQL da query).
