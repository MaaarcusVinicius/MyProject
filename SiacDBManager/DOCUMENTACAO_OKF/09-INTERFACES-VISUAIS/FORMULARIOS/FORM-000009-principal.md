---
type: Screen
title: "FORM-000009 - TfrmPrincipal (legado)"
description: "Tela 'Siac Clean Base' de conexao/lista de empresas, nao instanciada pelo .dpr; permanece compilada por uses."
id: FORM-000009
tags: [siac-dbmanager, 09-interfaces-visuais, form, legado]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: pas
    resource: ../../../Fontes/Principal.pas
    title: "Principal.pas (198 linhas)"
  - id: dfm
    resource: ../../../Fontes/Principal.dfm
    title: "Principal.dfm (1.769.145 bytes)"
---

# FORM-000009 - TfrmPrincipal (legado)

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TfrmPrincipal = class(TForm)` |
| Caption | `Siac Clean Base` |
| Criacao | **Nenhuma** - nao consta do `.dpr` nem e criada em outro ponto |
| Status no build | ausente do `.dproj` (compilada por `uses` de `classe.uScriptGeneratorTrocaEmpresas.pas:30` e `unit_empresasDados.pas:72`) |
| DFM | 1.769.145 bytes (maior do projeto, imagens embutidas) |

## 2. Componentes

`eUsuario`, `eSenha`, `eServidor`, `BtConectar`, `BtDesconectar`, `qryEmpresas`, `dbPrincipalEmpresas`, `OraData`, `pnl_editEmpresas`, `btn_editEmpresa`, `img_fundo`, `pnl_fundo_opacidade`, `acbr_tabEnter` (`TACBrEnterTab`).

## 3. Eventos (`Principal.pas`)

| Evento | Comportamento |
|---|---|
| `BtConectarClick` | `DmModule.ConectarBd(...)`, `CtrlBotoes(True)`, `qryEmpresas.Open` |
| `BtDesconectarClick` | `DesconectarBd`, `CtrlBotoes(False)` |
| `btn_editEmpresaClick` | cria `Tform_empresaDados`, monta SQL de empresa com contagens, centraliza e `ShowModal` |
| `dbPrincipalEmpresasDblClick` / `KeyDown(Enter)` | chama `btn_editEmpresaClick` |
| `FormShow` | esconde `pnl_editEmpresas` |

## 4. Achados

| ID | Achado |
|---|---|
| **BUG-028 / TECH-003** | `Principal.frmPrincipal` e um global **nunca instanciado**: `unit_empresasDados.FormClose` (`:350-351`) acessa `Principal.frmPrincipal.qryEmpresas` -> violacao de acesso |
| BUG-039 | Query de contagem diverge da tela principal (`CADASTROS` sem filtro, sem `QTD_FUNCIONARIOS`) |
| DERIVADO | Duplicata funcional de `FORM-000001` (conexao + lista de empresas) - codigo legado |
| NAO ACESSIVEL | Aparencia real |

## 5. Evidencias

- `Principal.pas:13-55, 67-195`; `Principal.dfm`; `SiacDBManager.dpr` (ausencia); `SiacDBManager.dproj` (ausencia).
