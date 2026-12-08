---
type: Software Project
title: "PROJ-0001 - SiacDBManager"
description: "Projeto unico da solucao: executavel Delphi/VCL de administracao de bases Oracle do ERP SIAC, com 28 unidades, 11 formularios e 17 classes de dominio."
id: PROJ-0001
tags: [siac-dbmanager, 02-projetos, proj]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: dpr
    resource: ../../Fontes/SiacDBManager.dpr
    title: "Programa principal"
  - id: dproj
    resource: ../../Fontes/SiacDBManager.dproj
    title: "Projeto MSBuild"
---

# PROJ-0001 - SiacDBManager

## 1. Identificacao

| Campo | Valor |
|---|---|
| Nome | `SiacDBManager` |
| Arquivo de projeto | `Fontes\SiacDBManager.dproj` |
| Arquivo principal | `Fontes\SiacDBManager.dpr` |
| Tipo | Aplicacao VCL Win32 (`.exe`) |
| `ProjectVersion` | `20.1` |
| `FrameworkType` | `VCL` |
| `MainSource` | `SiacDBManager.dpr` |
| GUID/ProgramID | `com.embarcadero.SiacDBManager` (`VerInfo_Keys`) |
| Produto/versao no binario | `1.0.0.0` (`VerInfo_Keys`) |
| Versao exibida na UI | `1.1.5.3 - R08 - @2026` (`uViewMain.pas:1810`) |
| Nome alternativo | `SiacCleanBase` (executavel Release e resources `SiacCleanBase.*`) |
| Linguagem | Object Pascal / Delphi |
| Plataformas declaradas | Win32 (efetiva), Win64, OSX32, iOSSimulator |
| Configuracoes | Debug (`Cfg_1`), Release (`Cfg_2`) |
| Situacao de compilacao | **NAO ACESSIVEL** - compilador/pacotes `*_290` nao executados nesta analise |

## 2. Responsabilidade identificada

Ferramenta de **administracao de bancos de dados Oracle do ERP SIAC** para uso de tecnicos internos: autenticacao via web service, conexao direta, selecao de empresa, operacoes de manutencao destrutiva (troca/exclusao de empresa, limpeza de movimento, financeiro), administracao DBA, backup via ferramentas Oracle e registro por e-mail.

**Classificacao:** DERIVADO (nenhum arquivo de especificacao de requisitos foi encontrado; a funcao e inferida de codigo, captions e SQL).

## 3. Estrutura interna (CONFIRMADO)

| Grupo | Quantidade | Unidades |
|---|---:|---|
| Formularios principais | 6 | `uViewMain`, `uViewlogin`, `uViewMensagens`, `uViewProgressBar`, `uViewOracleEXP`, `uViewOracleIMP` |
| Formularios de apoio/legado | 4 | `unit_RelCadastros`, `Principal`, `unit_empresasDados`, `unit_containerLogin` |
| DataModule | 1 | `uDataModule` |
| Classes de acesso/dominio | 12 | `classe.BancoDados`, `Classe.DBA.Oracle`, `Classe.ConsultaEmpresa`, `Classe.LimparMovimento`, `Classe.MovimentoFinanceiro`, `Classe.EmailLogs`, `Classe.OracleExp`, `Classe.OracleImp`, `Classe.ProgressHelper`, `Classe.AtualizaComponentesTela`, `classe.ManagerDeleteEmpresa`, `classe.ManagerTrocaEmpresas` |
| Geradores de script | 3 | `classe.uScriptGeneratorDeleteEmpresas`, `classe.uScriptGeneratorTriggers`, `classe.uScriptGeneratorTrocaEmpresas` |
| Integracao/utilitarios | 2 | `Api.Base`, `Classe.funcoes` |
| Total | **28** | 11.038 linhas (contagem `Get-Content`) |

## 4. Unidades por tamanho (linhas)

| Unidade | Linhas | Unidade | Linhas |
|---|---:|---|---:|
| `uViewMain.pas` | 3.070 | `uViewOracleEXP.pas` | 894 |
| `uViewOracleIMP.pas` | 794 | `Classe.MovimentoFinanceiro.pas` | 681 |
| `Classe.LimparMovimento.pas` | 668 | `Classe.DBA.Oracle.pas` | 598 |
| `Classe.EmailLogs.pas` | 456 | `Classe.OracleImp.pas` | 436 |
| `Classe.OracleExp.pas` | 434 | `Classe.funcoes.pas` | 416 |
| `unit_empresasDados.pas` | 373 | `classe.BancoDados.pas` | 243 |
| `uViewlogin.pas` | 217 | `classe.ManagerDeleteEmpresa.pas` | 202 |
| `Principal.pas` | 198 | `Api.Base.pas` | 193 |
| `Classe.ConsultaEmpresa.pas` | 176 | `classe.ManagerTrocaEmpresas.pas` | 124 |
| `classe.uScriptGeneratorTrocaEmpresas.pas` | 121 | `uViewProgressBar.pas` | 112 |
| `Classe.AtualizaComponentesTela.pas` | 95 | `uViewMensagens.pas` | 94 |
| `classe.uScriptGeneratorDeleteEmpresas.pas` | 95 | `unit_RelCadastros.pas` | 87 |
| `classe.uScriptGeneratorTriggers.pas` | 85 | `Classe.ProgressHelper.pas` | 78 |
| `uDataModule.pas` | 74 | `unit_containerLogin.pas` | 24 |

## 5. Dependencias de build (resumo)

- **Pacotes externos:** `odac290`, `dac290`, `odacvcl290`, `frx29`, `frxDB29`, `frxODAC29`, `fs29`, `Indy*`, `FireDAC*`, `ACBr_*`, `Skia.Package.*`, `spd*_D12A`, `siacPack` (~150 pacotes em `DCC_UsePackage`).
- **Unidades externas:** `_Biblioteca.pas`, `VarGlobal.pas`, `TelaAguarde.pas` (`C:\sistemas\Repositorio\`), `EditNumber` (transitiva).
- **Recursos:** `.res`, icones `.png/.bmp`, `RelatorioFichaCadastro.fr3`, `libssl-1_1.dll`, `libcrypto-1_1.dll`.

Detalhes em [11-DEPENDENCIAS-E-EXECUCAO](../11-DEPENDENCIAS-E-EXECUCAO/index.md).

## 6. Achados especificos do projeto

| ID | Achado | Evidencia |
|---|---|---|
| TECH-002 | Versao do binario (`1.0.0.0`) diverge da versao exibida (`1.1.5.3 R08 @2026`) | `.dproj` vs `uViewMain.pas:1810` |
| TECH-003 | 5 unidades ausentes do `.dproj`, compiladas implicitamente; 2 formularios nunca instanciados | `.dpr` vs `.dproj` vs `.pas` |
| TECH-004 | `uViewMain.dfm` 1,56 MB e `Principal.dfm` 1,77 MB por bitmaps embutidos | estrutura fisica |
| TECH-005 | 2 `.exe` e 2 `.dll` versionados no repositorio | `Win32\Debug`, `Win32\Release`, `Dll Email` |
| CFG-008 | `DCC_HppOutput` aponta para `C:\MyProjeto\SiacCleanBase\Fontes\dcu\` | `.dproj` |

## 7. Evidencias

- `SiacDBManager.dpr:1-51` - integral.
- `SiacDBManager.dproj` - `ProjectVersion`, `DCCReference` (23), `DCC_UsePackage`, `VerInfo_Keys`.
- `Get-ChildItem Fontes -Filter *.pas` - 28 arquivos, 11.038 linhas.
