---
type: Screen
title: "FORM-000001 - TViewMain (tela principal)"
description: "Formulario principal 'Siac DBManager': 8 abas ocultas, 6 SplitViews, ~420 componentes e ~95 event handlers."
id: FORM-000001
tags: [siac-dbmanager, 09-interfaces-visuais, form]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: pas
    resource: ../../../Fontes/uViewMain.pas
    title: "uViewMain.pas (3.070 linhas)"
  - id: dfm
    resource: ../../../Fontes/uViewMain.dfm
    title: "uViewMain.dfm (1.597.359 bytes)"
---

# FORM-000001 - TViewMain (tela principal)

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TViewMain = class(TForm)` |
| Caption | `Siac DBManager` |
| Criacao | `SiacDBManager.dpr:43` (`Application.CreateForm`) |
| DFM | 1.597.359 bytes (bitmaps embutidos) |
| Componentes | ~420 declarados (`uViewMain.pas:17-422`) |
| Event handlers | ~95 (`:423-536`) |
| Estado | 8 globais `vGbl_*` declaradas no `var` da unit (`:554-565`) |

## 2. Estrutura de navegacao

| Elemento | Detalhe |
|---|---|
| `PageControl` (8 `TTabSheet`, abas **invisiveis** no `FormShow`: `:626-630`) | 0 `PageInicial`, 1 `PageTrocaEmpresa`, 2 `PageConfigBD`, 3 `PageDeletaEmpresa`, 4 `PageDeletaMovimento`, 5 `PageTratarFinanceiro`, 6 `PageConversaoProdutos`, 7 `PageConversaoCadastros` |
| `TSplitView` | `SplitViewMenu` (principal), `SplitViewEmpresas`, `SplitViewMovimento`, `SplitViewConfigBD`, `SplitViewConversao` |
| `TCategoryButtons` | `CategoryButtonsGrupo` com actions `act_Empresas`, `act_Movimentacao`, `act_Configuracao`, `act_Home`, `act_Conversao` |
| Topo | logos (branco/azul alternando por `TTimer` de 1 s), `lbl_userLogin`, `lbl_nomeUsuario`, botao sair |

## 3. Abas e conteudo

| # | Aba | Conteudo principal | Funcionalidade |
|---:|---|---|---|
| 0 | `PageInicial` | `dbPrincipalEmpresas` (grid), `lbl_carregaEmpresa`, imagem de fundo | [FUNC-000003](../../05-FUNCIONALIDADES/FUNC-000003-empresas.md) |
| 1 | `PageTrocaEmpresa` | 18 edits de dados da empresa, `medt_cpf_cnpj`, `btn_trocandoEmpresas` | [FUNC-000004](../../05-FUNCIONALIDADES/FUNC-000004-troca-cnpj.md) |
| 2 | `PageConfigBD` | `eUsuario`/`eSenha`/`eServidor`, `BtConectar`/`BtDesconectar`, `pnl_btnInfoOracle`, `DBGrid_CarregarSession/Tablespace/Usuarios`, `lbl_versaoOracle`, `lbl_startOracle` | [FUNC-000002](../../05-FUNCIONALIDADES/FUNC-000002-conexao-oracle.md), [FUNC-000008](../../05-FUNCIONALIDADES/FUNC-000008-dba-oracle.md) |
| 3 | `PageDeletaEmpresa` | 18 edits `_d`, `btn_deletandoEmpresas`, `chk_saveScriptDeletando`, combos de transferencia | [FUNC-000005](../../05-FUNCIONALIDADES/FUNC-000005-exclusao-empresa.md), [FUNC-000006](../../05-FUNCIONALIDADES/FUNC-000006-transferencia.md) |
| 4 | `PageDeletaMovimento` | `DBGrid_movimentoDeleteSiac`, `DBGrid_listaTabelasEssenciais`, `btn_analisarExcluirMovimento`, `btn_excluirMovimento`, `btn_addListaProtegida` | [FUNC-000013](../../05-FUNCIONALIDADES/FUNC-000013-limpeza-movimento.md) |
| 5 | `PageTratarFinanceiro` | 4 checks + 8 masks de periodo, `rg_tipoCrCp`, `rg_selecionarStatusExcluir`, `dbgrd_movimentoFinanceiro`, botoes Processar/Alterar/Excluir, grupo de creditos | [FUNC-000014](../../05-FUNCIONALIDADES/FUNC-000014-titulos-financeiro.md), [FUNC-000015](../../05-FUNCIONALIDADES/FUNC-000015-creditos.md) |
| 6/7 | `PageConversaoProdutos` / `PageConversaoCadastros` | Paineis e `SpeedButton1..6`, `Memo3`/`Memo4`, `btn_relatorioCadastro` | **Sem logica implementada** (apenas navegacao + relatorio) |

## 4. Botoes do painel DBA (captions do DFM)

`Oracle DBA`, `Informacoes Oracle`, `Exportar Backup`, `Importar Backup`, `Criar Novo Usuario`, `Versao Sistema`, `Desativa Objetos`, `Enviar E-mail Teste`, `Gerar Relatorio`.

## 5. Achados

| ID | Achado | Linha |
|---|---|---|
| TECH-007 | God Form (ver [ANALISE-uViewMain](../../04-ELEMENTOS/COMPONENTES/ANALISE-uViewMain.md)) | geral |
| BUG-020 | `AlternaSplitViewClose` abre o alvo; `AlternaSplitViewOpen` fecha | 2351-2379 |
| BUG-018 | Condicao impossivel em `btn_addListaProtegidaClick` | 2284 |
| CFG-008 | Todos os icones por caminho relativo ao EXE | varios |
| NAO ACESSIVEL | Aparencia real (sem captura de tela) | B4 |

## 6. Evidencias

- `uViewMain.pas` (leitura integral); `uViewMain.dfm` (captions extraidos); `SiacDBManager.dpr:43`.
