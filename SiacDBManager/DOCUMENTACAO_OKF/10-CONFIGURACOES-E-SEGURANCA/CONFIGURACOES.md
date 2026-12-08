---
type: Configuration Reference
title: "CONFIGURACOES - SIAC DBMANAGER"
description: "Inventario de configuracoes: caminhos absolutos, credenciais, versao divergente, arquivos de runtime e 11 achados CFG."
tags: [siac-dbmanager, 10-configuracoes, cfg]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fontes
    resource: ../../Fontes/
    title: "Codigo-fonte e .dproj"
---

# CONFIGURACOES - SIAC DBMANAGER

## 1. Configuracoes de conexao (CONFIRMADO)

| Item | Valor | Origem |
|---|---|---|
| Usuario/senha/servidor Oracle | digitados em `eUsuario`/`eSenha`/`eServidor` da aba 2 | `uViewMain.pas:2415` |
| Modo | `TOraSession.Options.Direct := True` | `uDataModule.pas:43` |
| Arquivo de configuracao | **Nenhum** (sem `.ini`, `.json`, `.xml`, registro) | varredura |
| Variaveis de ambiente usadas | `TNS_ADMIN`, `ORACLE_HOME`, `USERNAME`, `COMPUTERNAME`, `OS` | `Classe.OracleExp/Imp.pas`, `Classe.EmailLogs.pas` |

## 2. Credenciais fixas no codigo

| Onde | Valor | Achado |
|---|---|---|
| `Classe.EmailLogs.pas:56-61` | SMTP `smtp.kinghost.net:587`, usuario `cliente@siacsistemas.com.br`, senha `Siac@123`, 3 destinatarios | SEG-001 |
| `uViewlogin.pas:133` | `https://host.siacsistemas.com.br/WsSiacSistemas/WebServiceSS.asmx` | - |
| `Classe.funcoes.pas:193` | `ConectarBd('usuario', 'senha', 'servidor')` (placeholders em funcao com AV) | BUG-001 |
| `uViewlogin.pas:81-90` | 9 logins autorizados | SEG-003 |

> Nenhuma credencial de **infraestrutura** e reproduzida como configuracao utilizavel; o segredo SMTP e citado literalmente porque e o proprio achado de seguranca e precisa ser localizavel para correcao.

## 3. Caminhos absolutos (CFG)

| ID | Caminho | Uso | Origem |
|---|---|---|---|
| CFG-001 | `C:\SiacDBManagerLogs\Banco.log` | log de SQL (desabilitado) | `Classe.ConsultaEmpresa.pas:55`, `Classe.DBA.Oracle.pas:58` |
| CFG-002 | `C:\SiacDBManagerLogs\` | diretorio padrao de logs/scripts | `Classe.OracleExp.pas:58`, `Classe.OracleImp.pas:63` |
| CFG-003 | `C:\SiacDBManagerLogs\sqlExport_*.txt` | scripts da tela principal | `uViewMain.pas:1106, 1259, 1769` |
| CFG-004 | `C:\sqlExport_*.txt` | scripts da tela legada | `unit_empresasDados.pas:149, 235, 322` |
| CFG-005 | `C:\sqlExportObjetos.txt` vs `C:\SiacDBManagerLogs\sqlExportObjetos.txt` | dois padroes divergentes | `uScriptGeneratorTrocaEmpresas.pas:99`, `ManagerTrocaEmpresas.pas:101` |
| CFG-006 | `Arquivos\icones\` (relativo ao EXE) | icones dos modais | ~20 pontos |
| CFG-007 | `Relatorios\RelatorioFichaCadastro.fr3` | layout FastReport (ausente) | `unit_RelCadastros.pas:63-82` |
| CFG-008 | `C:\MyProjeto\SiacCleanBase\Fontes\dcu\` | `DCC_HppOutput` no `.dproj` | `.dproj` |

## 4. Versao

| Fonte | Valor |
|---|---|
| `VerInfo_Keys` no `.dproj` | `FileVersion=1.0.0.0`, `ProductVersion=1.0.0.0` |
| `btn_versaoSistemaClick` | `Versão do Sistema - 1.1.5.3 - R08 - @2026` (`uViewMain.pas:1810`) |
| Nome alternativo | `SiacCleanBase` (`.res`, `.local`, executavel Release) |

Divergencia registrada como **TECH-002**.

## 5. Arquivos de runtime

| Arquivo | Produtor |
|---|---|
| `Email_Debug.txt`, `Email_Erro.txt` (dir. do EXE) | `Classe.EmailLogs.pas:75, 413` |
| `Export_<user>.log`, `Export_<user>_SIAC.log` | `uViewOracleEXP.pas:507-508` |
| `Import_<user>.log`, `Import_<user>_SIAC.log` | `uViewOracleIMP.pas:450-451` |
| `iphist.dat` | `Win32\Debug\` (artefato de IDE) |

## 6. Dependencias de deploy

- `libssl-1_1.dll`, `libcrypto-1_1.dll` (OpenSSL 1.1) - `Dll Email\*.zip` e `Win32\Debug\` (SEG-013).
- Ferramentas Oracle `exp.exe`/`imp.exe`/`expdp.exe`/`impdp.exe` no `PATH` (INT-000003).
- `tnsnames.ora` / `ORACLE_HOME` (INT-000006).
- Pasta `Relatorios\` com o `.fr3` correto (CFG-007).

## 7. Evidencias

- Leitura integral das 28 unidades + `.dproj` + `Link Icons.txt` + `Dll Email\README.txt`.
