---
type: Code Analysis
title: "ANALISE - uViewMain (God Form)"
description: "O formulario principal de 3.070 linhas: 8 abas, ~95 event handlers, estado global, orquestracao de scripts e regras de negocio misturadas a UI."
tags: [siac-dbmanager, 04-elementos, analise, ui]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/uViewMain.pas
    title: "uViewMain.pas (3.070 linhas)"
  - id: dfm
    resource: ../../../Fontes/uViewMain.dfm
    title: "uViewMain.dfm (1.597.359 bytes)"
---

# ANALISE - uViewMain (God Form)

## 1. Dimensoes (CONFIRMADO)

| Metrica | Valor |
|---|---:|
| Linhas `.pas` | 3.070 |
| Componentes declarados | ~420 (linhas 17-422) |
| Event handlers declarados | ~95 (linhas 423-536) |
| `TTabSheet` | 8 (`PageInicial`, `PageTrocaEmpresa`, `PageConfigBD`, `PageDeletaEmpresa`, `PageDeletaMovimento`, `PageTratarFinanceiro`, `PageConversaoProdutos`, `PageConversaoCadastros`) |
| `TSplitView` | 6 (`Menu`, `Empresas`, `Movimento`, `ConfigBD`, `Conversao` + `SplitViewConversao`) |
| `TAction` | 17 |
| Variaveis globais no `var` da unit | 8 (`vGbl_*`) + `FConsultaBD` + `ViewMain` |
| DFM | 1.597.359 bytes (imagens bitmap embutidas) |

## 2. Responsabilidades acumuladas

| Responsabilidade | Evidencia |
|---|---|
| Bootstrap/estado | `FormShow` (621-710): esconde abas, `ActivePageIndex := 2`, timer de logo, `InicializarComportamentos`, aplica permissoes |
| Validacao de pre-condicoes | `ValidaAtivacaoProcedimentos` (737-772) |
| Conexao Oracle | `BtConectarClick` (2381-2462), `BtDesconectarClick` (2464-2494), `CtrlBotoes` (2513-2531) |
| Navegacao | `act_*Execute`, `AlternaSplitView*` (2351-2379) |
| DBA | `btn_detalhesBDClick` (1272-1311), `btn_bindsOracleClick` (2014-2022), `ExecutarOpcaoDeletarUser` (2742-2752), `ExecutarKillSession` (2754-2765), `ExecutarScriptCriarUsuario` (2979-3024) |
| Empresa | `btn_deletandoEmpresasClick` (1023-1129), `btn_trocandoEmpresasClick` (1678-1803), `btn_execCadastros/Funcionarios` (1386-1456) |
| Movimento | `btn_analisarExcluirMovimentoClick` (1953-2012), `btn_excluirMovimentoClick` (1357-1384), `btn_addListaProtegidaClick` (2226-2318) |
| Financeiro | `btn_processarFinanceiroClick` (1585-1651), `btn_alterarTitulosClick` (1897-1951), `btn_excluirFinanceiroClick` (1328-1354), `btn_deletarCreditosClick` (1141-1183) |
| Backup/Relatorio | `btn_exportBkpClick` (1477-1488), `btn_importBkpClick` (1490-1501), `btn_relatorioCadastroClick` (1655-1665) |
| E-mail | `btn_enviarEmailClick` (1313-1326) + 6 `Email.EnviarLogOperacao` |
| Desenho de grids | 5 `DrawColumnCell` customizados (2533-2569, 2624-2664, 2697-2739, 2789-2826) |
| Permissoes | `AplicarPermissoesUsuario` (3026-3053), `ValidarPermissaoAcao` (3055-3068) |

## 3. Estado global declarado aqui (linhas 554-565)

`ViewMain`, `FConsultaBD`, `vGbl_Empresa_id`, `vGbl_RazaoSocial`, `vGbl_UserLogin`, `vGbl_FuncionarioId`, `vGbl_FuncionarioNome`, `vGbl_FuncionarioAtivo`, `vGbl_FListaUsuarios`, `vGbl_UsuarioAutorizado = False`.

> `Api.Base.pas` escreve `vGbl_FuncionarioId/Nome` **importando `uViewMain`** - dependencia circular de unidades resolvida pelo compilador via interface/implementation, mas acoplamento forte.

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| TECH-007 | God Form: regra de negocio na UI | geral |
| TECH-014 | `EnsureEventBindings` (588-599) religa 3 eventos manualmente "mesmo que o DFM esteja sem referencia" | 588-599 |
| BUG-016 | `FConsultaBD` criado e nunca liberado (`Free` comentado); `btn_bindsOracleClick` nao checa `Assigned` | 1274, 1301, 2017 |
| BUG-017 | `ConsultaFinan.Free` comentado em `btn_processarFinanceiroClick` | 1618 |
| BUG-018 | `if BtnCancel.ModalResult = mrOk then` (condicao impossivel) | 2284 |
| BUG-019 | `TotalLinhas` nao inicializado e `EnableControls` nao chamado no early-exit de `DBGrid_movimentoDeleteSiacDblClick` | 2667-2695 |
| BUG-020 | `AlternaSplitViewClose` **abre** o alvo; `AlternaSplitViewOpen` **fecha** o alvo (nomes invertidos) | 2351-2379 |
| TECH-019 | `btn_movimentacaoSiacClick`, `btn_testeClick`, `btn_transferirCadastrosClick`, `btn_addListaDeletarClick` sao handlers de teste | 1580, 1668, 1673, 2221 |
| TECH-020 | `btn_inserirTabelasExcecaoClick` (52 linhas) comentado | 1524-1575 |
| BUG-021 | `btn_addListaProtegidaClick` cria `TForm` + `TMemo` com textos de exemplo `TABELA1..4` que sao **adicionados a whitelist** se o usuario confirmar sem editar | 2254-2259, 2297-2302 |
| CFG-008 | Todos os caminhos de icones usam `ExtractFilePath(Application.ExeName) + 'Arquivos\icones\...'` | varios |

## 5. Evidencias

- `uViewMain.pas` leitura integral (3 blocos: 1-900, 901-1800, 1801-3070).
- `uViewMain.dfm`: captions extraidos por varredura (ver [09-INTERFACES-VISUAIS](../../09-INTERFACES-VISUAIS/index.md)).
