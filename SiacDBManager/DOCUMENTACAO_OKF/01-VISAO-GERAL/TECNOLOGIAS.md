---
type: Overview
title: "TECNOLOGIAS IDENTIFICADAS - SIAC DBMANAGER"
description: "Frameworks, bibliotecas de terceiros, bibliotecas internas SIAC e runtime identificados por .dproj, uses e estrutura fisica."
tags: [siac-dbmanager, 01-visao-geral, tecnologias]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: dproj
    resource: ../../Fontes/SiacDBManager.dproj
    title: "Arquivo de projeto MSBuild"
  - id: pas
    resource: ../../Fontes/
    title: "Diretorio de unidades .pas"
---

# TECNOLOGIAS IDENTIFICADAS - SIAC DBMANAGER

Todas as informacoes desta pagina tem origem em arquivo de projeto, clausulas `uses` e estrutura fisica. Nenhuma tecnologia foi inferida pelo nome do projeto.

## 1. Compilador e runtime

| Item | Valor | Evidencia | Classificacao |
|---|---|---|---|
| Linguagem | Object Pascal / Delphi | extensoes `.pas`, `.dpr`, `.dproj` | CONFIRMADO |
| Framework | VCL (`FrameworkType=VCL`) | `.dproj` | CONFIRMADO |
| Formato MSBuild | `ProjectVersion 20.1` | `.dproj` | CONFIRMADO |
| Geracao | RAD Studio 12.x (pacotes `*_290`, `frx29`, `fs29`) | `DCC_UsePackage` | **DERIVADO** |
| Plataforma | `Win32` (Win64 declarado mas nao usado) | `.dproj`, `Win32\Debug`, `Win32\Release` | CONFIRMADO |
| Sintaxe moderna | variaveis `var` inline em `for` (`uViewOracleIMP.pas:488-499`, `uViewOracleEXP.pas:547-561`) | codigo | CONFIRMADO |
| Configuracoes | `Debug` / `Release`, `Cfg_1`/`Cfg_2` | `.dproj` | CONFIRMADO |
| Versao do binario | `VerInfo_Keys=1.0.0.0`; UI diz `1.1.5.3 - R08 - @2026` | `.dproj`, `uViewMain.pas:1810` | CONFIRMADO (divergencia TECH-002) |

## 2. Acesso a dados

| Biblioteca | Onde aparece | Funcao |
|---|---|---|
| **ODAC / Devart** (`Ora`, `OraScript`, `OraCall`, `DBAccess`, `MemDS`, `OraTransaction`) | `uDataModule.pas:6-7`, 12 unidades | `TOraSession`, `TOraQuery`, `TOraScript`, `TOraDataSource`; pacotes `odac290`, `odacvcl290`, `dac290` no `.dproj` |
| `TOraSession.Options.Direct := True` | `uDataModule.pas:43` | conexao sem Oracle Client (modo Direct) |
| `Data.DB`, `Datasnap.DBClient` | varias | `TDataSet`, `TClientDataSet` (grids temporarios) |
| **FireDAC** (`FireDAC.Comp.Client`, `FireDAC.Phys.MySQL`) | `Classe.funcoes.pas:7`, `uViewMensagens.pas:8-11`, `uViewOracleIMP.pas:11`, `uViewOracleEXP.pas:11` | referencias de `uses` **sem uso funcional identificado** (TECH-009) |
| `frxODAC29`, `frxDAC29` | `.dproj` | conexao FastReport com ODAC |

## 3. Interface (VCL + terceiros)

| Biblioteca | Evidencia | Uso |
|---|---|---|
| VCL Std/Ext/Grids/ComCtrls/ImgList | todas as `.pas` | formularios, `TPageControl`, `TSplitView`, `TCategoryButtons`, `TDBGrid` |
| `Vcl.Imaging.pngimage`, `jpeg` | `.pas`, `.dfm`, 29 `.png` | icones e logos embutidos |
| **ACBr** (`ACBrBase`, `ACBrEnterTab`, pacote `siacPack`) | `uViewMain.pas:12`, `Principal.pas:10`, `uViewlogin.pas:8` | navegacao por Enter; pacotes ACBr_* no `.dproj` |
| **Skia.Package.VCL/FMX** | `.dproj` | pacote referenciado (uso nao localizado) |
| `TFileOpenDialog`/`TFileSaveDialog` | `Classe.OracleImp.pas:187-249`, `Classe.OracleExp.pas:353-428` | seletores nativos de dump |
| `EditNumber` | `_Biblioteca.pas` (repositorio) | controles numericos legados |

## 4. Comunicacao

| Biblioteca | Evidencia | Uso |
|---|---|---|
| `System.Net.HttpClient` / `System.Net.URLClient` / `System.JSON` | `Api.Base.pas:26-29, 7` | `THTTPClient` para GET/POST/PUT, SOAP 1.2 |
| **Indy** (`IdSMTP`, `IdMessage`, `IdSSLOpenSSL`, `IdStack`, `IdHashMessageDigest`, `IdIPWatch`) | `Classe.EmailLogs.pas:6-9`, `Classe.funcoes.pas:8`, `uViewOracleIMP.pas:8` | SMTP STARTTLS, MD5, IP local |
| `IdSSLOpenSSL` + `libssl-1_1.dll` / `libcrypto-1_1.dll` | `Dll Email/`, `Win32\Debug\` | OpenSSL 1.1 para TLS explicito |
| **FastReport 29** (`frxClass`, `frxDesgn`, `frxDBSet`, `frxExportPDF`, `frxExportXLSX`) | `unit_RelCadastros.pas:8-9` | `RelatorioFichaCadastro.fr3` |
| WinAPI `CreateProcess`/`CreatePipe` | `Classe.OracleExp.pas:74-138`, `Classe.OracleImp.pas:80-144` | execucao de `cmd.exe /C` (oculto) e `/K` (visivel) |

## 5. Bibliotecas internas do repositorio SIAC

| Unidade | Caminho | Uso no projeto |
|---|---|---|
| `_Biblioteca.pas` | `C:\sistemas\Repositorio\_Biblioteca.pas` (504.983 bytes) | utilitarios gerais; referenciada por `uDataModule`, `Principal`, `uViewMain`, `unit_empresasDados` |
| `VarGlobal.pas` | `C:\sistemas\Repositorio\VarGlobal.pas` (1.794 bytes) | globais do ecossistema; `uses` em 4 unidades |
| `TelaAguarde.pas` | `C:\sistemas\Repositorio\TelaAguarde.pas` (6.008 bytes) | `InicioTelaAguarde`/`FimTelaAguarde` |
| `EditNumber`, `XStrGrds`, `FrConsulta`, `Dialogar`, `MensagensSistemasSiac`, `uCPFCNPJ` | `_Biblioteca.pas` (uses) | dependencias transitivas |
| `siacPack` | `.dproj` | pacote de componentes internos |

> **NAO ACESSIVEL:** o conteudo completo das dependencias internas nao foi analisado (escopo: diretorio do SiacDBManager). Apenas os cabecalhos foram lidos para confirmar existencia e funcoes usadas.

## 6. Arquivos de dados e recursos

| Recurso | Local | Observacao |
|---|---|---|
| Icones/logos | `Fontes\icones\` (29 `.png`, 15 `.bmp`) | referenciados por caminho relativo `Arquivos\icones\...` |
| Relatorio | `Win32\Debug\Relatorios\Old_RelatorioFichaCadastro.fr3` | unico `.fr3` presente; codigo espera `Relatorios\RelatorioFichaCadastro.fr3` (CFG-007) |
| OpenSSL | `Dll Email\*.zip`, `Win32\Debug\*.dll` | baixados de dll-files.com (`Dll Email\README.txt`) - SEG-013 |
| Logs | `C:\SiacDBManagerLogs\` | criado em runtime por `ForceDirectories` |
| Scripts `.txt` | `C:\sqlExport_*.txt` (tela legada) e `C:\SiacDBManagerLogs\sqlExport_*.txt` (tela principal) | CFG-005 |

## 7. Testes, build e empacotamento

| Item | Resultado |
|---|---|
| Projeto de testes | **Nenhum** (busca por `Test`, `DUnit`, `DUnitX`: 0 ocorrencias) - CONFIRMADO |
| CI/CD | Nenhum arquivo de pipeline no diretorio - CONFIRMADO |
| Gerenciador de pacotes | Nenhum `*.dproj` de pacote, `packages\` ou manifesto no diretorio - CONFIRMADO |
| Binarios versionados | 2 `.exe` (52.251,8 KB Debug; 14.726,5 KB Release) + 2 `.dll` - CONFIRMADO (TECH-005) |
| Recursos de versao | `.res` + `.identcache` + `.dproj.local` presentes |
