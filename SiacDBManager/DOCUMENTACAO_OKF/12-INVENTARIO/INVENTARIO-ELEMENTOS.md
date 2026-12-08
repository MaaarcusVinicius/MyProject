---
type: Inventory
title: "INVENTARIO DE ELEMENTOS - SIAC DBMANAGER"
description: "Contagem de classes, funcoes globais, event handlers, componentes VCL, metodos e SQL embutido."
tags: [siac-dbmanager, 12-inventario]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fontes
    resource: ../../Fontes/
    title: "28 unidades .pas + 11 .dfm"
---

# INVENTARIO DE ELEMENTOS - SIAC DBMANAGER

## 1. Contagens (CONFIRMADO)

| Elemento | Quantidade | Observacao |
|---|---:|---|
| Classes de negocio/integracao (`DOC-`) | 17 | ver [04-ELEMENTOS/CLASSES](../04-ELEMENTOS/CLASSES/index.md) |
| Classes `TForm` | 10 | `TViewMain`, `Tform_login`, `TViewMensagens`, `TfrmProgressBar`, `TViewOracleEXP`, `TViewOracleIMP`, `TuViewRelCadastros`, `TfrmPrincipal`, `Tform_empresaDados`, `Tform_translucent` |
| `TDataModule` | 1 | `TDmModule` |
| Formularios dinamicos (sem DFM) | 3 | ListView de parametros + 2 Memos |
| Funcoes/procedimentos globais publicos | 15 | `Classe.funcoes.pas:12-29` |
| Metodos publicos das 17 classes | 96 | soma dos `DOC-` |
| Metodos privados das 17 classes | 24 | idem |
| Propriedades declaradas | 12 | `TApi` (2), `TOracleExp` (4), `TOracleImpExp` (6) |
| Event handlers em `uViewMain` | ~95 | declarados em `:423-536` |
| Componentes em `uViewMain` | ~420 | declarados em `:17-422` |
| `TTabSheet` | 8 | abas ocultas |
| `TSplitView` | 5 | menus |
| `TAction` | 17 | `act_*` / `action_*` |
| Eventos `OnDrawColumnCell`/`OnCustomDrawItem` | 5 | `uViewMain` (4) + `Classe.DBA.Oracle` (1) |
| Enums declarados | 0 | ver `04-ELEMENTOS/ENUMS` |
| Interfaces declaradas | 0 | ver `04-ELEMENTOS/INTERFACES` |
| Threads / `TTask` / paralelismo | 0 | tudo sincrono na UI |
| Testes automatizados | 0 | - |

## 2. SQL embutido (CONFIRMADO)

| Origem | Ocorrencias estimadas |
|---|---:|
| Strings SQL em `.pas` | ~60 (incluindo os ~30 `UNION ALL` de parametros) |
| `SQL.Strings` em `.dfm` | 6 em `uViewMain.dfm`, 6 em `unit_empresasDados.dfm`, 1 em `Principal.dfm`, 1 em `unit_RelCadastros.dfm` |
| Comandos DDL/DML gerados em runtime | 3 familias (troca, exclusao, desativacao) |
| `TOraQuery` diretos (fora do wrapper) | 8 (`Classe.funcoes` x2, `uViewOracleEXP`, `uViewOracleIMP` x2, `Classe.OracleExp/Imp` x2, `unit_RelCadastros`) |
| `TOraScript` | 9 (3 no `uViewMain`, 3 em `unit_empresasDados`, 1 por gerador/manager) |

## 3. Funcoes globais de `Classe.funcoes.pas` (15)

`Criptografia`, `fnc_criar_menssagem`, `prcValidarCamposObrigatorios`, `TrocaCaracterEspecial`, `fnc_sonumeros`, `fnc_proximo_codigo`, `MD5`, `MakeRounded`, `ValidarCaracterString`, `prcLimparCamposEditaveis`, `fnc_contar_registros_tabela`, `AppendToFile`, `SIAC_CriptografarSenha`, `SIAC_Padr`, `SIAC_Repetir`, `SIAC_IIfInt`, `SIAC_IIf` (17 simbolos, dos quais 15 publicos principais + 4 auxiliares SIAC - ver [ANALISE-Classe.funcoes](../04-ELEMENTOS/COMPONENTES/ANALISE-Classe.funcoes.md)).

## 4. Evidencias

- Leitura integral das 28 unidades; varredura de `^type ... = class`, `^function|^procedure`, `TForm`, `TAction`, `TTabSheet`, `TSplitView`.
