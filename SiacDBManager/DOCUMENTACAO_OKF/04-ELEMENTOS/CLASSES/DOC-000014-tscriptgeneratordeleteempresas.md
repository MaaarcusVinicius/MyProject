---
type: Controller
title: "DOC-000014 - TScriptGeneratorDeleteEmpresas"
description: "Gerador legado de DELETE por empresa via COLS/USER_TABLES, usado apenas pela tela unit_empresasDados."
id: DOC-000014
tags: [siac-dbmanager, 04-elementos, doc, legado]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/classe.uScriptGeneratorDeleteEmpresas.pas
    title: "classe.uScriptGeneratorDeleteEmpresas.pas (95 linhas)"
---

# DOC-000014 - TScriptGeneratorDeleteEmpresas

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TScriptGeneratorDeleteEmpresas = class` |
| Unidade | `classe.uScriptGeneratorDeleteEmpresas` |
| Arquivo | `Fontes\classe.uScriptGeneratorDeleteEmpresas.pas` |
| Declaracao | linhas 10-21 |
| Status no build | **Ausente do `.dproj`** (compilada por `uses` de `unit_empresasDados.pas:76`) |
| Usada por | `unit_empresasDados.pas:82, 93` (tela legada "Editando dados da Empresa") |

## 2. Finalidade

Gerar `DELETE FROM <tabela> WHERE <coluna> = <empresa>;` para todas as tabelas com coluna `EMPRESA_ID`/`SIAC_EMPRESA_ID`, excluindo `CADASTROS`, `EMPRESAS`, `PROMOCOES` e `%PARAMETRO%` (bloco 1), mais `%PARAMETRO%` (bloco 2) e `EMPRESAS` (bloco 3).

## 3. Membros

| Metodo | Decl./Impl. | Comportamento |
|---|---|---|
| `Create(AConnection)` | 15 / 27 | Cria `TOraQuery` + `TOraScript` na conexao e define o SQL (35-53) |
| `Destroy` | 16 / 56 | Libera os 2 objetos |
| `Gerar(AEmpresaID)` | 18 / 63 | Bind `:pEMPRESA_ID` (se existir), abre query, copia `SCRIPT` para o `TOraScript` |
| `GetScripts` | 19 / 81 | Retorna `SQL.Text` |
| `Executar` | 20 / 86 | `TOraScript.Execute` se houver linhas |

## 4. Relacao com `TManagerDeleteEmpresa`

| Aspecto | Este gerador | `TManagerDeleteEmpresa` (DOC-000008) |
|---|---|---|
| Exclusoes | `CADASTROS`, `EMPRESAS`, `PROMOCOES` | + `FUNCIONARIOS` |
| Transferencias | nao | sim |
| `EMPRESA_PADRAO` | nao | sim |
| Tela | `unit_empresasDados` (legada) | `uViewMain` (principal) |
| Script salvo | `C:\sqlExport_DeleteEmpresa.txt` | `C:\SiacDBManagerLogs\sqlExport_DeleteEmpresa.txt` |

**Classificacao:** DERIVADO - trata-se de uma versao anterior mantida em paralelo; nao ha indicador de qual e a "oficial" alem do `.dpr` (que nao referencia a tela legada).

## 5. Achados

| ID | Achado | Linha |
|---|---|---|
| SEG-011 | `AEmpresaID` concatenado literalmente no SQL gerado (a tela passa com aspas: `'''' + id + ''''`) | 36-53 |
| TECH-003 | Unidade nao listada no `.dproj` | comparar `.dproj` |
| DERIVADO | `Gerar` nao limpa `OraScriptDeletandoEmpresa.SQL` antes de... **limpa** (linha 65) - correto | 65 |

## 6. Evidencias

- `classe.uScriptGeneratorDeleteEmpresas.pas:27-53` (SQL), `:63-79` (Gerar), `:86-92` (Executar).
- `unit_empresasDados.pas:90-159` - fluxo completo da tela legada.
