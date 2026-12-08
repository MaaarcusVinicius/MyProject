---
type: Feature
title: "FUNC-000003 - Consulta e selecao de empresas"
description: "Lista empresas com contadores de cadastros, funcionarios, financeiro, produtos e estoque; o duplo clique define a empresa global."
id: FUNC-000003
tags: [siac-dbmanager, 05-funcionalidades, func]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/uViewMain.pas
    title: "dbPrincipalEmpresasDblClick / FormShow"
  - id: cls
    resource: ../../Fontes/Classe.ConsultaEmpresa.pas
    title: "Classe.ConsultaEmpresa.pas"
---

# FUNC-000003 - Consulta e selecao de empresas

## 1. Identificacao

| Campo | Valor |
|---|---|
| Modulo | Conexao e empresas |
| Pontos de entrada | `BtConectarClick` (abre `qryEmpresas`), `dbPrincipalEmpresasDblClick` (`uViewMain.pas:2883`), `dbPrincipalEmpresasKeyDown` (Enter) |
| Classes | [DOC-000002](../04-ELEMENTOS/CLASSES/DOC-000002-tclasseatualizacomponentestela.md), [DOC-000004](../04-ELEMENTOS/CLASSES/DOC-000004-tconsultaempresa.md) |
| Tela | [FORM-000001](../09-INTERFACES-VISUAIS/FORMULARIOS/FORM-000001-uviewmain.md), abas 0/1/3 |
| Pre-condicao | [RN-000001](../06-REGRAS-DE-NEGOCIO/RN-000001-pre-condicoes.md) |

## 2. Listagem (SQL do DFM, linhas 12016-12040)

`SELECT EMPRESA_ID, RAZAO_SOCIAL, FANTASIA, E.ATIVO` + 5 subconsultas escalares:
`QTD_CADASTROS`, `QTD_FUNCIONARIOS`, `QTD_FINANCEIRO_EMPRESA`, `QTD_PRODUTOS_EMPRESA`, `QTD_ESTOQUE_EMPRESA` (`NVL(TRUNC(SUM(ESTOQUE_ATUAL),4),0)`), `FROM EMPRESAS E ORDER BY RAZAO_SOCIAL`.

> `Principal.pas:114-133` monta uma query **semelhante, mas diferente**: `QTD_CADASTROS` sem filtro de empresa (`SELECT COUNT(*) FROM CADASTROS C`) e sem `QTD_FUNCIONARIOS` - evidencia de divergencia entre tela legada e tela principal (BUG-039).

## 3. Selecao

`dbPrincipalEmpresasDblClick`:
1. Se dataset vazio -> modal de erro e redireciona para aba 2 (configuracao).
2. Senao -> `TClasseAtualizaComponentesTela.AtualizarVariaveisGlobais(lbl_carregaEmpresa, qryEmpresas)` -> grava `vGbl_Empresa_id`, `vGbl_RazaoSocial` e pinta o label.
3. Recarrega os dois `TComboBox` de empresa destino (`cbb_trocaEmpresaCadastros`, `cbb_trocaEmpresaFuncionarios`) com todos os `EMPRESA_ID` **exceto** o selecionado (linhas 2904-2953).

## 4. Detalhes da empresa

`action_TrocandoEmpresaExecute` / `action_deletandoEmpresaExecute` chamam `TConsultaEmpresa.CarregarConsultaEmpresa` para preencher 18 edits de cada aba (dados cadastrais + cidade/estado + telefones/e-mail) a partir de `EMPRESAS` + `CIDADES`.

## 5. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-039 | Query da tela legada conta `CADASTROS` globalmente | `Principal.pas:118` |
| TECH-015 | `AtualizarVariaveisGlobais` usa `FieldByName` sem checar `FindField` | `Classe.AtualizaComponentesTela.pas:65-66` |
| DERIVADO | ComboBoxes sao preenchidos no duplo clique, nao no `FormShow` | 2904-2953 |

## 6. Evidencias

- `uViewMain.pas:2883-2957`, `:774-815`, `:824-864`; `Classe.ConsultaEmpresa.pas:73-165`; `uViewMain.dfm:12016-12040`.
