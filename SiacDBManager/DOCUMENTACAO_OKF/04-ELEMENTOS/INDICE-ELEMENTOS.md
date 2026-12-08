---
type: Index
title: "INDICE DE ELEMENTOS - SIAC DBMANAGER"
description: "Indice das 17 classes/DataModules (DOC-), das 7 analises de unidade (ANALISE-) e dos elementos ausentes no projeto."
tags: [siac-dbmanager, 04-elementos]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fontes
    resource: ../../Fontes/
    title: "28 unidades .pas analisadas"
---

# INDICE DE ELEMENTOS - SIAC DBMANAGER

## 1. Classes e DataModules (`DOC-000001`..`DOC-000017`)

| ID | Classe | Unidade | Tipo |
|---|---|---|---|
| [DOC-000001](CLASSES/DOC-000001-tapi.md) | `TApi` | `Api.Base.pas` | Cliente HTTP/SOAP |
| [DOC-000002](CLASSES/DOC-000002-tclasseatualizacomponentestela.md) | `TClasseAtualizaComponentesTela` | `Classe.AtualizaComponentesTela.pas` | Helper de UI/estado global |
| [DOC-000003](CLASSES/DOC-000003-tclassebancodados.md) | `TClasseBancoDados` | `classe.BancoDados.pas` | Wrapper de query/transacao |
| [DOC-000004](CLASSES/DOC-000004-tconsultaempresa.md) | `TConsultaEmpresa` | `Classe.ConsultaEmpresa.pas` | Consulta de empresa |
| [DOC-000005](CLASSES/DOC-000005-tclasseconsultabd.md) | `TClasseConsultaBD` | `Classe.DBA.Oracle.pas` | Administracao Oracle |
| [DOC-000006](CLASSES/DOC-000006-tclasseemaillogs.md) | `TClasseEmailLogs` | `Classe.EmailLogs.pas` | Envio de log por SMTP |
| [DOC-000007](CLASSES/DOC-000007-tclasselimparmovimento.md) | `TClasseLimparMovimento` | `Classe.LimparMovimento.pas` | Limpeza de movimento |
| [DOC-000008](CLASSES/DOC-000008-tmanagerdeleteempresa.md) | `TManagerDeleteEmpresa` | `classe.ManagerDeleteEmpresa.pas` | Exclusao de empresa |
| [DOC-000009](CLASSES/DOC-000009-tmanagertrocaempresa.md) | `TManagerTrocaEmpresa` | `classe.ManagerTrocaEmpresas.pas` | Troca de CNPJ |
| [DOC-000010](CLASSES/DOC-000010-tclassemovimentofinanceiro.md) | `TClasseMovimentoFinanceiro` | `Classe.MovimentoFinanceiro.pas` | Titulos e creditos |
| [DOC-000011](CLASSES/DOC-000011-toracleexp.md) | `TOracleExp` | `Classe.OracleExp.pas` | Exportacao de dump |
| [DOC-000012](CLASSES/DOC-000012-toracleimpexp.md) | `TOracleImpExp` | `Classe.OracleImp.pas` | Importacao de dump |
| [DOC-000013](CLASSES/DOC-000013-tprogresshelper.md) | `TProgressHelper` | `Classe.ProgressHelper.pas` | Barra de progresso |
| [DOC-000014](CLASSES/DOC-000014-tscriptgeneratordeleteempresas.md) | `TScriptGeneratorDeleteEmpresas` | `classe.uScriptGeneratorDeleteEmpresas.pas` | Gerador de DELETE |
| [DOC-000015](CLASSES/DOC-000015-tscriptgeneratortriggers.md) | `TScriptGeneratorTriggers` | `classe.uScriptGeneratorTriggers.pas` | Gerador de DDL disable |
| [DOC-000016](CLASSES/DOC-000016-tscriptgeneratortrocaempresa.md) | `TScriptGeneratorTrocaEmpresa` | `classe.uScriptGeneratorTrocaEmpresas.pas` | Gerador de UPDATE |
| [DOC-000017](CLASSES/DOC-000017-tdmmodule.md) | `TDmModule` | `uDataModule.pas` | DataModule/conexao |

## 2. Classes de formulario (documentadas como `FORM-`)

As 11 classes `TForm` nao receberam `DOC-` para nao duplicar conceito: estao em [09-INTERFACES-VISUAIS/FORMULARIOS](../09-INTERFACES-VISUAIS/FORMULARIOS/index.md) (`FORM-000001`..`FORM-000011`). Sao elas: `TViewMain`, `Tform_login`, `TViewMensagens`, `TfrmProgressBar`, `TViewOracleEXP`, `TViewOracleIMP`, `TuViewRelCadastros`, `TfrmPrincipal`, `Tform_empresaDados`, `Tform_translucent`. `TDmModule` (TDataModule) fica em `CLASSES/` por nao ser formulario.

## 3. Funcoes globais (sem classe)

| Unidade | Quantidade | Documento |
|---|---:|---|
| `Classe.funcoes.pas` | 15 funcoes/procedimentos publicos | [ANALISE-Classe.funcoes](COMPONENTES/ANALISE-Classe.funcoes.md) |
| `TelaAguarde.pas` (externa) | `InicioTelaAguarde`, `FimTelaAguarde`, `incProgressoTelaAguarde` | [11-DEPENDENCIAS-E-EXECUCAO](../11-DEPENDENCIAS-E-EXECUCAO/DEPENDENCIAS-INTERNAS.md) |

## 4. Elementos ausentes (CONFIRMADO por varredura)

| Elemento | Resultado |
|---|---|
| `type ... = (...)` (enums) | **0** no projeto. `TSizeFonteTelaAguarde` e `TTipoSistema` existem apenas em unidades externas do repositorio. |
| `interface` declarada | **0**. Nenhuma `IInterface`/`interface` Delphi no codigo. |
| `record` / `class helper` / `generic` | **0**. |
| `thread` / `TTask` / paralelismo | **0**. Toda operacao e sincrona na thread da UI (com `Application.ProcessMessages`). |

## 5. Contagem de membros

| Metrica | Valor |
|---|---:|
| Classes/DataModules (`DOC-`) | 17 |
| Metodos publicos dessas classes | 96 |
| Metodos privados | 24 |
| Propriedades | 12 (`TApi` 2, `TOracleImpExp` 6, `TOracleExp` 4) |
| Formularios VCL | 10 classes `TForm` + 1 `TDataModule` |
| Event handlers em `uViewMain` | ~95 declarados (423-536) |
