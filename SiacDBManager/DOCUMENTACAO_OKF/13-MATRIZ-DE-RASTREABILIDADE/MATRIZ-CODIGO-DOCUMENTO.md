---
type: Traceability Matrix
title: "MATRIZ CODIGO x DOCUMENTO"
description: "28 unidades .pas com linhas, conceito correspondente e papel no sistema."
tags: [siac-dbmanager, 13-matriz]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fontes
    resource: ../../Fontes/
    title: "28 unidades .pas"
---

# MATRIZ CODIGO x DOCUMENTO

> Criterio de linhas: `(Get-Content <arquivo>).Count` (conta linhas em branco). Diferente de `Measure-Object -Line`, que conta apenas linhas nao vazias.

| # | Unidade | Linhas | Documento | Papel |
|---:|---|---:|---|---|
| 1 | `Api.Base.pas` | 193 | [DOC-000001](../04-ELEMENTOS/CLASSES/DOC-000001-tapi.md), [ANALISE-Api.Base](../04-ELEMENTOS/COMPONENTES/ANALISE-Api.Base.md) | HTTP/SOAP |
| 2 | `Classe.AtualizaComponentesTela.pas` | 95 | [DOC-000002](../04-ELEMENTOS/CLASSES/DOC-000002-tclasseatualizacomponentestela.md) | globais/UI |
| 3 | `classe.BancoDados.pas` | 243 | [DOC-000003](../04-ELEMENTOS/CLASSES/DOC-000003-tclassebancodados.md) | wrapper SQL |
| 4 | `Classe.ConsultaEmpresa.pas` | 176 | [DOC-000004](../04-ELEMENTOS/CLASSES/DOC-000004-tconsultaempresa.md) | empresa |
| 5 | `Classe.DBA.Oracle.pas` | 598 | [DOC-000005](../04-ELEMENTOS/CLASSES/DOC-000005-tclasseconsultabd.md) | DBA |
| 6 | `Classe.EmailLogs.pas` | 456 | [DOC-000006](../04-ELEMENTOS/CLASSES/DOC-000006-tclasseemaillogs.md) | SMTP |
| 7 | `Classe.funcoes.pas` | 416 | [ANALISE-Classe.funcoes](../04-ELEMENTOS/COMPONENTES/ANALISE-Classe.funcoes.md) | utilitarios |
| 8 | `Classe.LimparMovimento.pas` | 668 | [DOC-000007](../04-ELEMENTOS/CLASSES/DOC-000007-tclasselimparmovimento.md) | limpeza |
| 9 | `classe.ManagerDeleteEmpresa.pas` | 202 | [DOC-000008](../04-ELEMENTOS/CLASSES/DOC-000008-tmanagerdeleteempresa.md) | exclusao |
| 10 | `classe.ManagerTrocaEmpresas.pas` | 124 | [DOC-000009](../04-ELEMENTOS/CLASSES/DOC-000009-tmanagertrocaempresa.md) | troca CNPJ |
| 11 | `Classe.MovimentoFinanceiro.pas` | 681 | [DOC-000010](../04-ELEMENTOS/CLASSES/DOC-000010-tclassemovimentofinanceiro.md) | financeiro |
| 12 | `Classe.OracleExp.pas` | 434 | [DOC-000011](../04-ELEMENTOS/CLASSES/DOC-000011-toracleexp.md) | export |
| 13 | `Classe.OracleImp.pas` | 436 | [DOC-000012](../04-ELEMENTOS/CLASSES/DOC-000012-toracleimpexp.md) | import |
| 14 | `Classe.ProgressHelper.pas` | 78 | [DOC-000013](../04-ELEMENTOS/CLASSES/DOC-000013-tprogresshelper.md) | progresso |
| 15 | `classe.uScriptGeneratorDeleteEmpresas.pas` | 95 | [DOC-000014](../04-ELEMENTOS/CLASSES/DOC-000014-tscriptgeneratordeleteempresas.md) | DELETE legado |
| 16 | `classe.uScriptGeneratorTriggers.pas` | 85 | [DOC-000015](../04-ELEMENTOS/CLASSES/DOC-000015-tscriptgeneratortriggers.md) | DDL disable |
| 17 | `classe.uScriptGeneratorTrocaEmpresas.pas` | 121 | [DOC-000016](../04-ELEMENTOS/CLASSES/DOC-000016-tscriptgeneratortrocaempresa.md) | UPDATE legado |
| 18 | `Principal.pas` | 198 | [FORM-000009](../09-INTERFACES-VISUAIS/FORMULARIOS/FORM-000009-principal.md) | legado |
| 19 | `uDataModule.pas` | 74 | [DOC-000017](../04-ELEMENTOS/CLASSES/DOC-000017-tdmmodule.md), [FORM-000008](../09-INTERFACES-VISUAIS/FORMULARIOS/FORM-000008-udatamodule.md) | conexao |
| 20 | `unit_containerLogin.pas` | 24 | [FORM-000011](../09-INTERFACES-VISUAIS/FORMULARIOS/FORM-000011-unit-containerlogin.md) | vazio |
| 21 | `unit_empresasDados.pas` | 373 | [FORM-000010](../09-INTERFACES-VISUAIS/FORMULARIOS/FORM-000010-unit-empresasdados.md) | legado |
| 22 | `unit_RelCadastros.pas` | 87 | [FORM-000007](../09-INTERFACES-VISUAIS/FORMULARIOS/FORM-000007-unit-relcadastros.md) | relatorio |
| 23 | `uViewlogin.pas` | 217 | [FORM-000002](../09-INTERFACES-VISUAIS/FORMULARIOS/FORM-000002-uviewlogin.md) | login |
| 24 | `uViewMain.pas` | 3.070 | [FORM-000001](../09-INTERFACES-VISUAIS/FORMULARIOS/FORM-000001-uviewmain.md), [ANALISE-uViewMain](../04-ELEMENTOS/COMPONENTES/ANALISE-uViewMain.md) | God Form |
| 25 | `uViewMensagens.pas` | 94 | [FORM-000003](../09-INTERFACES-VISUAIS/FORMULARIOS/FORM-000003-uviewmensagens.md) | modal |
| 26 | `uViewOracleEXP.pas` | 894 | [FORM-000005](../09-INTERFACES-VISUAIS/FORMULARIOS/FORM-000005-uvieworacleexp.md) | export UI |
| 27 | `uViewOracleIMP.pas` | 794 | [FORM-000006](../09-INTERFACES-VISUAIS/FORMULARIOS/FORM-000006-uvieworacleimp.md) | import UI |
| 28 | `uViewProgressBar.pas` | 112 | [FORM-000004](../09-INTERFACES-VISUAIS/FORMULARIOS/FORM-000004-uviewprogressbar.md) | progresso UI |

**Total:** 11.038 linhas. As 23 unidades com `<DCCReference>` no `.dproj` e as 5 implicitas estao marcadas em [ESTRUTURA-SOLUCAO](../01-VISAO-GERAL/ESTRUTURA-SOLUCAO.md).
