---
type: Navigation Map
title: "NAVEGACAO DESKTOP - SIAC DBMANAGER"
description: "Mapa de navegacao do TViewMain: CategoryButtons, 5 SplitViews, 8 abas ocultas, atalhos e ordem de inicializacao."
tags: [siac-dbmanager, 09-interfaces-visuais, navegacao]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: pas
    resource: ../../../Fontes/uViewMain.pas
    title: "Actions e navegacao"
  - id: dfm
    resource: ../../../Fontes/uViewMain.dfm
    title: "Captions das actions"
---

# NAVEGACAO DESKTOP - SIAC DBMANAGER

## 1. Inicializacao

1. Login modal ([FUNC-000001](../../05-FUNCIONALIDADES/FUNC-000001-login-soap.md)).
2. `TViewMain.FormShow` (`uViewMain.pas:621-710`): esconde os nomes das 8 abas (`TabVisible := False`), `ActivePageIndex := 2` (tela de configuracao do banco), foco em `eUsuario`, timer de logo (1 s), `InicializarComportamentos` dos filtros financeiros, botoes destrutivos desabilitados, aplica permissoes.
3. Apos conectar ([FUNC-000002](../../05-FUNCIONALIDADES/FUNC-000002-conexao-oracle.md)), o usuario seleciona empresa na aba 0 e acessa os menus.

## 2. Menu principal (`CategoryButtonsGrupo` + `actlst1`)

| Action (caption) | Efeito |
|---|---|
| `act_Home` (Home) | `ActivePageIndex := 0` + fecha SplitViews |
| `act_Empresas` (Empresas) | `ValidarPermissaoAcao` + abre/fecha `SplitViewEmpresas` |
| `act_Movimentacao` (Movimentacao) | `ValidarPermissaoAcao` + checa conexao + abre/fecha `SplitViewMovimento` |
| `act_Configuracao` (Configuracao) | abre/fecha `SplitViewConfigBD` (**sem** validacao de permissao) |
| `act_Conversao` (Conversao) | `ValidarPermissaoAcao` + checa conexao + abre/fecha `SplitViewConversao` |

O menu so abre se `vGbl_UsuarioAutorizado` (`img_logoEnableClick`/`img_logoDesableClick`, `:2036-2052`, `:2326-2342`).

## 3. Submenus (SplitViews)

| SplitView | Botoes | Destino |
|---|---|---|
| `SplitViewEmpresas` | `btn_deletandoEmpresa` (Deleta Empresa), `btn_trocandoEmpresa`, `btn_fecharMenuEmpresas` | abas 3 e 1 |
| `SplitViewMovimento` | `btn_movimentacaoSiac` (Siac Movimento), `btn_movimentacaoFinanceiro`, `btn_fecharMenuMovimento` | abas 4 e 5 |
| `SplitViewConfigBD` | `btn_configBD` (Configuracao BD), `btn_FecharConfigMenu` | aba 2 |
| `SplitViewConversao` | `btn_ConversaoCadastros` (Cadastros), `btn_conversaoProdutos` (Produtos), `btn_fecharMenuConversao` | abas 7 e 6 |

> **BUG-020:** `AlternaSplitViewClose(Target)` fecha todos e **abre** o alvo; `AlternaSplitViewOpen(Target)` abre todos e **fecha** o alvo. Os nomes estao invertidos em relacao ao comportamento (`:2351-2379`).

## 4. Mapa de abas

```mermaid
flowchart LR
  Menu[Menu principal] --> Emp[SplitView Empresas]
  Menu --> Mov[SplitView Movimentacao]
  Menu --> Cfg[SplitView Config BD]
  Menu --> Conv[SplitView Conversao]
  Emp --> A1[1 Troca Empresa]
  Emp --> A3[3 Deleta Empresa]
  Mov --> A4[4 Deleta Movimento]
  Mov --> A5[5 Tratar Financeiro]
  Cfg --> A2[2 Config BD]
  Conv --> A6[6 Conversao Produtos]
  Conv --> A7[7 Conversao Cadastros]
  Menu --> A0[0 Inicial / Empresas]
```

## 5. Atalhos de teclado (CONFIRMADO)

| Tela | Tecla | Efeito |
|---|---|---|
| Login | Enter | confirma login / proximo campo |
| Login | ESC / ALT+F4 | `Application.Terminate` |
| `TViewMensagens` | Enter / ESC | Sim / Nao |
| Grid de empresas | Enter / duplo clique | seleciona empresa (`Principal.pas:185-190`, `uViewMain.pas:2883`) |
| `Tform_empresaDados` | ESC / ALT+F4 | `Close` |
| Lista de tabelas (IMP/EXP) | Delete | remove item; Ctrl+A limpa tudo |
| `edt_inserirTabelas*` / `edt_novoUsuario` | Enter | adiciona tabela / cria usuario |
| `TViewMain` (fechar) | - | `fnc_FecharSistema` com confirmacao |

## 6. Achados

| ID | Achado |
|---|---|
| SEG-004 | `act_Configuracao` e todos os botoes destrutivos nao verificam permissao |
| DERIVADO | Abas 6/7 ("Conversao") nao tem logica: apenas `PageControl.ActivePageIndex` e um botao de relatorio |
| NAO ACESSIVEL | Conferencia visual (0 capturas) |

## 7. Evidencias

- `uViewMain.pas:621-710, 774-981, 2351-2379, 2381-2494`; `uViewMain.dfm` (captions); `Principal.pas:180-195`; `unit_empresasDados.pas:363-370`.
