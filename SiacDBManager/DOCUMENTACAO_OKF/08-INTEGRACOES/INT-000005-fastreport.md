---
type: Integration
title: "INT-000005 - FastReport (RelatorioFichaCadastro.fr3)"
description: "Relatorio de ficha de cadastro via TfrxReport/TfrxDBDataset, com designer em runtime e exports PDF/XLSX declarados."
id: INT-000005
tags: [siac-dbmanager, 08-integracoes, int, relatorio]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/unit_RelCadastros.pas
    title: "unit_RelCadastros.pas (1-87)"
  - id: dproj
    resource: ../../Fontes/SiacDBManager.dproj
    title: "Pacotes frx29 / frxDB29 / frxODAC29"
---

# INT-000005 - FastReport

## 1. Componentes (`unit_RelCadastros.pas:12-28`)

| Componente | Funcao |
|---|---|
| `relatorioCadastro: TfrxReport` | relatorio principal |
| `Frx_cadastro: TfrxDBDataset` | ligacao com `qry_relCadastros` (ODAC) |
| `frxPDFExport1: TfrxPDFExport` | export PDF (declarado, **nao usado no codigo**) |
| `frxXLSXExport1: TfrxXLSXExport` | export XLSX (declarado, **nao usado no codigo**) |
| `qry_relCadastros: TOraQuery` | dados (`CADASTROS` + `CIDADES`) |

Pacotes no `.dproj`: `frx29`, `frxDB29`, `frxDAC29`, `frxODAC29`, `frxe29`, `fs29`, `fsDB29`.

## 2. Arquivo de layout

| Item | Valor |
|---|---|
| Caminho esperado | `ExtractFilePath(Application.ExeName) + 'Relatorios\RelatorioFichaCadastro.fr3'` |
| Arquivo presente | `Fontes\Win32\Debug\Relatorios\Old_RelatorioFichaCadastro.fr3` (27,6 KB) - **nome diferente** |
| Comportamento | `FormCreate`: se existe, `LoadFromFile`; `edt_editRelCadastroClick`: se nao existe, `SaveToFile` e depois `LoadFromFile` + `DesignReport` |

## 3. Achados

| ID | Achado |
|---|---|
| CFG-007 | O `.fr3` esperado nao existe no caminho esperado (apenas `Old_...` no build Debug) |
| TECH-027 | Exports PDF/XLSX declarados mas nunca acionados por codigo |
| BUG-042 | `FormCreate` abre a query sem verificar conexao |
| NAO ACESSIVEL | Conteudo do layout `.fr3` |
| DERIVADO | `SaveToFile` de um relatorio vazio pode gerar um `.fr3` minimo e sobregravar o layout na proxima execucao |

## 4. Evidencias

- `unit_RelCadastros.pas:55-85`; `unit_RelCadastros.dfm:191+`; `SiacDBManager.dproj` (`DCC_UsePackage`); `uViewMain.pas:1655-1665`.
