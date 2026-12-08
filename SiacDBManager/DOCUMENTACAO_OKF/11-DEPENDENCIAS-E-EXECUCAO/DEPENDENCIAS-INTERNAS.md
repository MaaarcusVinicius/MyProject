---
type: Dependency Reference
title: "DEPENDENCIAS INTERNAS - SIAC DBMANAGER"
description: "Grafo de uses entre as 28 unidades do projeto e as 3 unidades externas do repositorio SIAC."
tags: [siac-dbmanager, 11-dependencias]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: dpr
    resource: ../../Fontes/SiacDBManager.dpr
    title: "Uses do programa"
  - id: fontes
    resource: ../../Fontes/
    title: "Uses de cada unidade"
---

# DEPENDENCIAS INTERNAS - SIAC DBMANAGER

## 1. Grafo por unidade (CONFIRMADO)

| Unidade | `uses` relevantes (projeto / externos) |
|---|---|
| `uViewMain` | 23 unidades (`:5-14`, `:569-584`): quase todas as classes + `VarGlobal`, `_Biblioteca`, `uDataModule`, `uViewMensagens`, `uViewProgressBar`, `uViewlogin`, `uViewOracleEXP`, `uViewOracleIMP`, managers, gerador de triggers |
| `uViewlogin` | `unit_containerLogin`, `Api.Base`, `uViewMain`, `Classe.funcoes`, ACBr |
| `Api.Base` | `System.JSON`, `uViewMain` (globais), `System.Net.*` |
| `uDataModule` | `_Biblioteca`, `VarGlobal`, `DBAccess`, `Ora*` |
| `Classe.funcoes` | `uViewMensagens`, `uDataModule`, `IdHashMessageDigest`, `Ora*`, `FireDAC`, `TRegEx` |
| `classe.BancoDados` | `uDataModule`, `Vcl.Dialogs`, `Ora*` |
| `Classe.ConsultaEmpresa` | `uDataModule`, `uViewMain`, `classe.BancoDados`, `Ora*` |
| `Classe.DBA.Oracle` | `uDataModule`, `uViewMain`, `classe.BancoDados`, `Ora*` |
| `Classe.LimparMovimento` | `uDataModule`, `uViewMain`, `Classe.ProgressHelper`, `Vcl.Forms`, `Classe.funcoes` |
| `Classe.MovimentoFinanceiro` | `uDataModule`, `uViewMain`, `Classe.funcoes`, `uViewlogin`, `Classe.ProgressHelper`, `uViewMensagens`, `uViewProgressBar`, `Classe.EmailLogs` |
| `Classe.EmailLogs` | `uDataModule`, `uViewMain`, Indy |
| `Classe.OracleExp` / `Classe.OracleImp` | `uDataModule`, `Ora`, `Vcl.Dialogs` |
| `uViewOracleEXP` / `uViewOracleIMP` | `uViewMain`, `Classe.funcoes`, `Ora`, `Classe.OracleExp`/`Classe.OracleImp`, FireDAC, Indy |
| `unit_RelCadastros` | `uDataModule`, `uViewMain`, `Classe.funcoes`, FastReport |
| `Principal` | `uDataModule`, `_Biblioteca`, `VarGlobal`, `unit_empresasDados`, `uViewMain`, ACBr |
| `unit_empresasDados` | `Principal`, `uDataModule`, `uViewProgressBar`, `Classe.ProgressHelper`, 3 geradores, `Classe.funcoes` |
| `classe.uScriptGeneratorTrocaEmpresas` | `Principal`, `Classe.ConsultaEmpresa` |
| 3 geradores | `DAScript`, `OraScript`, `Ora`, `MemDS` |
| `Classe.AtualizaComponentesTela` | `uViewMain` |
| `Classe.ProgressHelper` | `uViewProgressBar` |
| `uViewProgressBar` | `uViewMain` |
| `uViewMensagens` | FireDAC (sem uso) |

## 2. Unidades externas do repositorio SIAC

| Unidade | Caminho | Tamanho | Uso no projeto |
|---|---|---:|---|
| `_Biblioteca.pas` | `C:\sistemas\Repositorio\_Biblioteca.pas` | 504.983 bytes | utilitarios gerais; referenciada por 4 unidades |
| `VarGlobal.pas` | `C:\sistemas\Repositorio\VarGlobal.pas` | 1.794 bytes | globais (`TTipoSistema`, `_Session`, `_QExec`, ...) |
| `TelaAguarde.pas` | `C:\sistemas\Repositorio\TelaAguarde.pas` | 6.008 bytes | `InicioTelaAguarde`, `FimTelaAguarde`, `incProgressoTelaAguarde` |
| `EditNumber`, `FrConsulta`, `Dialogar`, `MensagensSistemasSiac`, `uCPFCNPJ`, ... | `_Biblioteca.pas` (uses) | - | dependencias transitivas |
| `siacPack` | pacote Delphi | - | componentes internos (`.dproj`) |
| `EditNumber` | - | - | referenciado em `.dproj`/`_Biblioteca` (arquivo nao localizado no escopo - **NAO ACESSIVEL**) |

## 3. Acoplamentos criticos

- **Circularidade:** `uViewMain` <-> `Api.Base`, `uViewMain` <-> `Classe.AtualizaComponentesTela`, `uViewMain` <-> `Classe.ProgressHelper`/`uViewProgressBar`, `Principal` <-> `unit_empresasDados`. Resolvida por `uses` na `implementation`, mas fortemente acoplada.
- **Globais de UI:** 8 `vGbl_*` declaradas em `uViewMain` e usadas por 6 unidades.
- **5 unidades implicitas** no build (ver [ESTRUTURA-SOLUCAO](../01-VISAO-GERAL/ESTRUTURA-SOLUCAO.md)).

## 4. Evidencias

- Clausulas `uses` das 28 unidades; `.dpr:3-29`; `.dproj` (`DCCReference` x23); cabecalhos das 3 unidades externas.
