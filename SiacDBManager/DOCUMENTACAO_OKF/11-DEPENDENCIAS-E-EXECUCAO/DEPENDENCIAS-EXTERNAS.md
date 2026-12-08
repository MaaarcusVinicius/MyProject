---
type: Dependency Reference
title: "DEPENDENCIAS EXTERNAS - SIAC DBMANAGER"
description: "Pacotes Delphi ~150 no DCC_UsePackage, bibliotecas de terceiros efetivamente usadas e DLLs distribuidas."
tags: [siac-dbmanager, 11-dependencias]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: dproj
    resource: ../../Fontes/SiacDBManager.dproj
    title: "DCC_UsePackage"
  - id: dll
    resource: ../../Dll Email/README.txt
    title: "Origem das DLLs"
---

# DEPENDENCIAS EXTERNAS - SIAC DBMANAGER

## 1. Bibliotecas efetivamente usadas (CONFIRMADO por `uses`)

| Biblioteca | Pacotes no `.dproj` | Uso |
|---|---|---|
| **Devart ODAC** | `odac290`, `odacvcl290`, `odacfmx290`, `dac290`, `dacvcl290`, `dacfmx290` | acesso Oracle |
| **Indy** | `IndyCore`, `IndySystem`, `IndyProtocols`, `IndyIPCommon`, `IndyIPClient`, `IndyIPServer` | SMTP, MD5, IP local |
| **FastReport** | `frx29`, `frxDB29`, `frxDAC29`, `frxODAC29`, `frxe29`, `fs29`, `fsDB29` | relatorio |
| **ACBr** | `ACBr_Comum`, `ACBr_OpenSSL`, `ACBr_TCP`, `ACBr_Boleto`, `ACBr_PIXCD`, `ACBr_CTe`, `ACBr_NFe` (`spd*`), ... | `TACBrEnterTab` (e pacotes referenciados) |
| **FireDAC** | `FireDAC`, `FireDACCommon*`, `FireDACOracleDriver`, `FireDACMySQLDriver`, ... | apenas `uses` sem uso (TECH-009) |
| **Skia4Delphi** | `Skia.Package.RTL/VCL/FMX` | referenciado, uso nao localizado |
| **VCL/RTL** | `vcl`, `rtl`, `dbrtl`, `vcldb`, `dsnap`, `xmlrtl`, `soaprtl`, `inet`, ... | framework |
| **OpenSSL 1.1** | `libssl-1_1.dll`, `libcrypto-1_1.dll` | TLS do Indy |
| `EditNumber`, `VirtualTreesR`, `SynEditDR`, `crcontrols290`, `Tee*`, `spd*_D12A` | referenciados no `.dproj` | uso nao localizado no codigo |

> `DCC_UsePackage` contem **~150 pacotes**. A maioria e ruido de IDE (todos os drivers FireDAC, dbExpress, EMS, DataSnap, mobile) e nao e usada pelo projeto. **Classificacao:** CONFIRMADO (lista) / DERIVADO (nao utilizacao).

## 2. Ferramentas externas em runtime

| Ferramenta | Como localizada |
|---|---|
| `exp.exe`, `expdp.exe` | `where <nome>` via `cmd.exe /C` |
| `imp.exe`, `impdp.exe` | idem |
| `cmd.exe` | `CreateProcess` (WinAPI) |
| `tnsnames.ora` | `%TNS_ADMIN%` / `%ORACLE_HOME%` / `all_directories` |

## 3. DLLs distribuidas (SEG-013)

| Arquivo | Local | Origem declarada |
|---|---|---|
| `libcrypto-1_1.zip` / `libssl-1_1.zip` | `Dll Email\` | `Dll Email\README.txt`: dll-files.com |
| `libcrypto-1_1.dll` (2.460,5 KB), `libssl-1_1.dll` (519 KB) | `Fontes\Win32\Debug\` | copiadas para o build |

`Link Icons.txt` registra a origem dos icones (Pictogrammers / Material Design Icons).

## 4. Achados

| ID | Achado |
|---|---|
| SEG-013 | DLLs OpenSSL de fonte nao oficial, versao 1.1 (EOL) |
| TECH-009 | FireDAC/MySQL em `uses` sem uso |
| CFG-008 | `DCC_HppOutput` com caminho de maquina do desenvolvedor |
| NAO ACESSIVEL | Versao exata do RAD Studio e licencas dos pacotes `*_290` |
| DERIVADO | A quantidade de pacotes referenciados sugere `.dproj` gerado/copiado de outro projeto SIAC |

## 5. Evidencias

- `SiacDBManager.dproj` (`DCC_UsePackage`, `DCC_Namespace`); `uses` das 28 unidades; `Dll Email\README.txt`; `Link Icons.txt`.
