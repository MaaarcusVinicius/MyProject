---
type: Controller
title: "DOC-000016 - TScriptGeneratorTrocaEmpresa"
description: "Gerador legado de UPDATE de CNPJ via COLS/USER_TABLES, usado apenas pela tela unit_empresasDados."
id: DOC-000016
tags: [siac-dbmanager, 04-elementos, doc, legado]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/classe.uScriptGeneratorTrocaEmpresas.pas
    title: "classe.uScriptGeneratorTrocaEmpresas.pas (121 linhas)"
---

# DOC-000016 - TScriptGeneratorTrocaEmpresa

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TScriptGeneratorTrocaEmpresa = class` |
| Unidade | `classe.uScriptGeneratorTrocaEmpresas` |
| Arquivo | `Fontes\classe.uScriptGeneratorTrocaEmpresas.pas` |
| Declaracao | linhas 14-25 |
| Status no build | **Ausente do `.dproj`** (compilada por `uses` de `unit_empresasDados.pas:78`) |
| Usada por | `unit_empresasDados.pas:250, 266` |

## 2. Finalidade

Gerar `UPDATE <tabela> SET <col> = <novo> WHERE <col> = <antigo>;` para colunas `EMPRESA_ID`, `SIAC_EMPRESA_ID`, `EMPRESA_ALTERACAO`, excluindo `EMPRESAS`/`PROMOCOES` e `%PARAMETRO%`, com terceiro bloco especifico para `EMPRESAS`.

## 3. Membros

| Metodo | Decl./Impl. | Comportamento |
|---|---|---|
| `Create(AConnection)` | 19 / 34 | Cria query/script e define SQL (43-65) |
| `Destroy` | 20 / 69 | Libera objetos |
| `Gerar(OldEmpresa, NewEmpresa)` | 22 / 76 | Bind `:pEMPRESA_ID` (antigo), `:vEMPRESA_ID` (novo), copia scripts e **salva** em `C:\sqlExportObjetos.txt` (linha 99) |
| `GetScripts` | 23 / 107 | Retorna `SQL.Text` |
| `Executar` | 24 / 112 | `TOraScript.Execute` |

## 4. Diferencas para `TManagerTrocaEmpresa` (DOC-000009)

| Aspecto | Este gerador | Manager |
|---|---|---|
| Arquivo de script | `C:\sqlExportObjetos.txt` | `C:\SiacDBManagerLogs\sqlExportObjetos.txt` |
| Diretorio criado | nao (raiz `C:\` sempre existe) | nao (BUG-014) |
| Tela | `unit_empresasDados` | `uViewMain` |
| `uses` | `Principal`, `Classe.ConsultaEmpresa` | `Classe.ConsultaEmpresa`, `uDataModule` |

> SQL identico (comparar linhas 43-65 com `classe.ManagerTrocaEmpresas.pas:45-67`): **duplicacao integral de ~23 linhas**.

## 5. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-013 | `if ... then` sem `begin/end` - atribuicao de `vEMPRESA_ID` fora da guarda | 84-88 |
| BUG-014 | Caminho `C:\sqlExportObjetos.txt` difere do usado na tela principal | 99 |
| SEG-011 | CNPJs concatenados literalmente no SQL | 44-65 |
| DERIVADO | `uses Principal` (linha 30) cria dependencia com formulario legado nunca instanciado | 30 |

## 6. Evidencias

- `classe.uScriptGeneratorTrocaEmpresas.pas:34-67` (SQL), `:76-105` (Gerar + SaveToFile), `:107-118` (Get/Executar).
- `unit_empresasDados.pas:248-343` - fluxo da tela legada com validacao de 14 digitos.
