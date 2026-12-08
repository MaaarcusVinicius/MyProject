---
type: Feature
title: "FUNC-000013 - Limpeza de movimento"
description: "Analisa USER_TABLES, exclui tabelas protegidas, conta linhas e executa TRUNCATE em lote nas tabelas com dados."
id: FUNC-000013
tags: [siac-dbmanager, 05-funcionalidades, func, limpeza]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/uViewMain.pas
    title: "btn_analisarExcluirMovimentoClick / btn_excluirMovimentoClick"
  - id: cls
    resource: ../../Fontes/Classe.LimparMovimento.pas
    title: "Classe.LimparMovimento.pas"
---

# FUNC-000013 - Limpeza de movimento

## 1. Identificacao

| Campo | Valor |
|---|---|
| Modulo | Limpeza de movimento |
| Pontos de entrada | `btn_analisarExcluirMovimentoClick` (`uViewMain.pas:1953`), `btn_excluirMovimentoClick` (`:1357`) |
| Classe | [DOC-000007](../04-ELEMENTOS/CLASSES/DOC-000007-tclasselimparmovimento.md), [DOC-000013](../04-ELEMENTOS/CLASSES/DOC-000013-tprogresshelper.md) |
| Regras | [RN-000002](../06-REGRAS-DE-NEGOCIO/RN-000002-tabelas-protegidas.md), [RN-000003](../06-REGRAS-DE-NEGOCIO/RN-000003-tabelas-deletaveis.md), [RN-000004](../06-REGRAS-DE-NEGOCIO/RN-000004-contagem-linhas.md), [RN-000005](../06-REGRAS-DE-NEGOCIO/RN-000005-confirmacao.md) |
| E-mail | `Email.EnviarLogOperacao('Limpeza da Base de Dados')` (`:1383`) |

## 2. Fase de analise (`btn_analisarExcluirMovimentoClick`, 1953-2012)

1. `DBGrid_movimentoDeleteSiac.DataSource := nil`.
2. Checa `DmModule.orsConexao.Connected`; `Screen.Cursor := crHourGlass`.
3. `FLimpar.ExecutarAnaliseTabelas` -> whitelist + `USER_TABLES` + diferenca.
4. `CarregarListaProtegidas(DBGrid_listaTabelasEssenciais)` (coluna `TIPO_ORIGEM`: `PERSONALIZADA` azul / `SISTEMA` verde).
5. `CarregarTabelasComDados(DBGrid_movimentoDeleteSiac)` -> `UNION ALL` de `COUNT(*)` filtrando `QTD_LINHAS > 0`, `ORDER BY QTD_LINHAS DESC`; `TIPO_ITEM = 'SISTEMA'`.
6. `AtualizarResumoLabels`; `Refresh`/`Repaint`; `Application.ProcessMessages`; habilita `btn_excluirMovimento`.

## 3. Fase de execucao (`btn_excluirMovimentoClick`, 1357-1384)

1. Copia **todas** as linhas do grid para `FBtnLimpar.GetListaDeletaveis`.
2. `FBtnLimpar.TruncarTabelasDeletaveis(DBGrid_movimentoDeleteSiac)`:
   - confirma `fnc_criar_menssagem('DESEJA REALMENTE EXCLUIR MOVIMENTO', 'FOI SELECIONADO, N TABELA(s)?', ..., 'ERRO')`;
   - `Abort` se negado;
   - recreia `FConsulta` se nil (comentario "Por algum motivo a classe do banco de dados esta sendo deletada", `:317-321`);
   - `TProgressHelper.Start(N)`;
   - para cada linha: `TRUNCATE TABLE <TABELA>`; excecoes sao apenas exibidas no `Progress.Step`, **nao interrompem** o loop.
3. Modal de sucesso + reanalise + e-mail.

## 4. Interacao com listas (duplo clique)

- `DBGrid_listaTabelasEssenciaisDblClick` (`:2571`): move tabela protegida para o grid de deletaveis, contando registros com `fnc_contar_registros_tabela`.
- `DBGrid_movimentoDeleteSiacDblClick` (`:2667`): move tabela para a lista de protegidas com `TIPO_ORIGEM = 'PERSONALIZADA'`.
- `btn_addListaProtegidaClick` (`:2226`): formulario dinamico com `TMemo` para digitar nomes; chama `AdicionarTabelasProtegidasPersonalizadas` e desabilita o botao de excluir ate nova analise.

## 5. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-008 | Whitelist com espacos a direita e duplicatas | `Classe.LimparMovimento.pas:109-172` |
| BUG-010 | Vazamento de `TClientDataSet`/`TDataSource` por analise | `:457-500` |
| BUG-019 | `TotalLinhas` nao inicializado no DblClick | `:2667-2695` |
| BUG-021 | Memo com `TABELA1..TABELA4` de exemplo e adicionado a whitelist se confirmado | `:2254-2259` |
| SEG-010 | `TRUNCATE TABLE %s` por concatenacao | `:339` |
| SEG-004 | Sem verificacao de permissao | `uViewMain.pas:1357` |
| DERIVADO | Duas instancias (`FLimpar` para analise, `FBtnLimpar` para execucao) compartilham o mesmo grid | `:609-610` |

## 6. Evidencias

- `uViewMain.pas:1357-1384`, `:1953-2012`, `:2226-2318`, `:2571-2621`, `:2667-2739`.
- `Classe.LimparMovimento.pas:104-518`.
