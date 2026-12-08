---
type: Overview
title: "ESTRUTURA DA SOLUCAO - SIAC DBMANAGER"
description: "SiacDBManager.dpr linha a linha, 23 DCCReference no .dproj, 5 unidades compiladas implicitamente e configuracoes de build."
tags: [siac-dbmanager, 01-visao-geral]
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

# ESTRUTURA DA SOLUCAO - SIAC DBMANAGER

## 1. `.dpr` linha a linha (CONFIRMADO)

| Linhas | Conteudo | Observacao |
|---|---|---|
| 1 | `program SiacDBManager;` | nome do executavel |
| 3-28 | `uses` com **21 unidades** | ver tabela §2 |
| 30 | `{$R *.res}` | recursos (icone, versao) |
| 33-34 | `Application.Initialize; Application.MainFormOnTaskbar := True;` | bootstrap VCL |
| 36-41 | **cria `Tform_login`**, `ShowModal`, `Hide`, `Free` | login **antes** do form principal; `ModalResult` nao e verificado (TECH-011) |
| 43 | `Application.CreateForm(TViewMain, ViewMain);` | form principal |
| 44 | `Application.CreateForm(TViewMensagens, ViewMensagens);` | form de mensagens (global) |
| 45-46 | linhas comentadas: `TViewOracleIMP`, `TfrmProgressBar` | criados sob demanda |
| 47 | `Application.CreateForm(TFormTelaAguarde, FormTelaAguarde);` | tela de aguarde do repositorio |
| 49 | `Application.CreateForm(TDmModule, DmModule);` | **DataModule criado POR ULTIMO** |
| 50 | `Application.Run;` | loop de mensagens |

> **Achado (CONFIRMADO):** `form_login` e exibido antes de `ViewMain` e `DmModule` existirem. Por isso `uViewlogin.pas:169` protege com `Assigned(ViewMain)`, e as permissoes sao aplicadas de fato em `uViewMain.FormShow` (`uViewMain.pas:705-708`). `Api.Base.pas:7` referencia `uViewMain` apenas para as globais.

## 2. Unidades declaradas no `.dpr` (21)

`Vcl.Forms`, `uViewMain`, `uDataModule`, `uViewlogin`, `uViewMensagens`, `Classe.funcoes`, `uViewProgressBar`, `Classe.ProgressHelper`, `classe.uScriptGeneratorTriggers`, `classe.ManagerDeleteEmpresa`, `classe.ManagerTrocaEmpresas`, `classe.BancoDados`, `Classe.DBA.Oracle`, `Classe.AtualizaComponentesTela`, `TelaAguarde` (externa), `Classe.ConsultaEmpresa`, `Classe.MovimentoFinanceiro`, `Classe.LimparMovimento`, `Classe.EmailLogs`, `Api.Base`, `Classe.OracleImp`, `uViewOracleIMP`, `uViewOracleEXP`, `Classe.OracleExp`, `unit_RelCadastros`.

## 3. `.dproj` - 23 `<DCCReference>` e 5 unidades implicitas

| Situacao | Unidades |
|---|---|
| **No `.dpr` e no `.dproj`** (23) | as 21 acima menos `Vcl.Forms`/`TelaAguarde`, mais `uViewProgressBar`, `Classe.ProgressHelper`, etc. |
| **Ausentes do `.dproj`, compiladas por `uses`** (5) | `classe.uScriptGeneratorDeleteEmpresas.pas`, `classe.uScriptGeneratorTrocaEmpresas.pas`, `Principal.pas`, `unit_empresasDados.pas`, `unit_containerLogin.pas` |

> As 5 unidades implicitas sao puxadas por: `unit_empresasDados.pas:76-78` (3 geradores), `classe.uScriptGeneratorTrocaEmpresas.pas:30` (`Principal`), `Principal.pas:63` (`unit_empresasDados`), `uViewlogin.pas:9` (`unit_containerLogin`). Delphi compila unidades referenciadas mesmo sem `DCCReference`. **Classificacao:** CONFIRMADO (mecanismo Delphi) / DERIVADO (intencao).

**Consequencia (CONFIRMADO):** `TfrmPrincipal` e `Tform_empresaDados` **nunca sao instanciados** pelo `.dpr`. `unit_empresasDados.FormClose` (`unit_empresasDados.pas:347-352`) acessa `Principal.frmPrincipal.qryEmpresas`, que permanece `nil` -> risco de violacao de acesso. Registrado como **BUG-028 / TECH-003**.

## 4. Configuracoes de build (`.dproj`)

| Propriedade | Valor |
|---|---|
| `ProjectVersion` | `20.1` |
| `FrameworkType` | `VCL` |
| `Platform` | `Win32` (default); `Win64`, `OSX32`, `iOSSimulator` declarados em `Platforms` |
| `MainSource` | `SiacDBManager.dpr` |
| `CfgParent` | `Base` -> `Cfg_1` (Debug) / `Cfg_2` (Release) |
| `DCC_DcuOutput` / `DCC_ExeOutput` | `.\$(Platform)\$(Config)` |
| `DCC_Define` | `DEBUG` (Debug) / `RELEASE` (Release) |
| `DCC_IntegerOverflowCheck` / `DCC_RangeChecking` | `true` no Debug |
| `DCC_HppOutput` | `C:\MyProjeto\SiacCleanBase\Fontes\dcu\` (caminho de maquina do desenvolvedor - CFG-008) |
| `DCC_Namespace` | `System;Xml;Data;Datasnap;Web;Soap;Vcl;Vcl.Imaging;...` |
| `DCC_UsePackage` | ~150 pacotes (vcl, rtl, odac290, dac290, frx29, fs29, Indy*, FireDAC*, ACBr_*, spd*_D12A, Skia.Package.*, siacPack, ...) |
| `VerInfo_Keys` | `FileVersion=1.0.0.0`, `ProductVersion=1.0.0.0` |

## 5. Inventario fisico do diretorio

| Pasta | Conteudo |
|---|---|
| `Fontes\` | 28 `.pas`, 11 `.dfm`, `.dpr`, `.dproj`, `.res`, `.identcache`, `.local`, `.vlb`, icones |
| `Fontes\icones\` | 29 `.png`, 15 `.bmp`, 2 `.jpg`, `.lnk` |
| `Fontes\ImageListMenssagensBPM\` | 8 `.bmp` 48 KB (imagens de mensagem) |
| `Fontes\Win32\Debug\` | `SiacDBManager.exe` (52 MB), 2 `.dll`, `Arquivos\icones\`, `Relatorios\Old_RelatorioFichaCadastro.fr3`, `iphist.dat` |
| `Fontes\Win32\Release\` | `SiacCleanBase.exe` (14,7 MB) |
| `Dll Email\` | `libcrypto-1_1.zip`, `libssl-1_1.zip`, `README.txt` |
| raiz | `Link Icons.txt` (URLs do Pictogrammers) |

## 6. Evidencias

- `SiacDBManager.dpr:1-51` (leitura integral).
- `SiacDBManager.dproj`: 23 ocorrencias de `DCCReference Include=`.
- Comparacao com `Get-ChildItem Fontes -Filter *.pas`: 28 arquivos.
