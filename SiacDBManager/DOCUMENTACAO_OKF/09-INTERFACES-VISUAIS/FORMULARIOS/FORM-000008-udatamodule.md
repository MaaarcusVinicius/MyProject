---
type: Screen
title: "FORM-000008 - TDmModule (DataModule)"
description: "DataModule sem superficie visual: TOraSession + TOraTransaction; documentado aqui para completar o inventario de 11 .dfm."
id: FORM-000008
tags: [siac-dbmanager, 09-interfaces-visuais, form]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: pas
    resource: ../../../Fontes/uDataModule.pas
    title: "uDataModule.pas (74 linhas)"
  - id: dfm
    resource: ../../../Fontes/uDataModule.dfm
    title: "uDataModule.dfm (271 bytes)"
---

# FORM-000008 - TDmModule (DataModule)

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TDmModule = class(TDataModule)` |
| DFM | 271 bytes (sem controles visuais) |
| Criacao | `SiacDBManager.dpr:49` - **ultimo** form criado |
| Componentes | `orsConexao: TOraSession`, `ortConexao: TOraTransaction` |
| Conceito principal | [DOC-000017](../../04-ELEMENTOS/CLASSES/DOC-000017-tdmmodule.md) |

## 2. Observacao de escopo

Este conceito existe para manter a correspondencia **1 `.dfm` = 1 `FORM-`**. O conteudo funcional (conexao, `ConectarBd`, `DesconectarBd`, `StatusConectado`) esta documentado em `DOC-000017`, na pasta `CLASSES/`, por ser um `TDataModule` e nao um formulario.

## 3. Achados

| ID | Achado |
|---|---|
| DERIVADO | `ortConexao` (`TOraTransaction`) declarado mas nunca referenciado |
| TECH-016 | Excecoes de conexao silenciosas |
| CFG-002 | Sem configuracao externa de conexao |

## 4. Evidencias

- `uDataModule.pas:10-20, 36-72`; `uDataModule.dfm`; `SiacDBManager.dpr:49`.
