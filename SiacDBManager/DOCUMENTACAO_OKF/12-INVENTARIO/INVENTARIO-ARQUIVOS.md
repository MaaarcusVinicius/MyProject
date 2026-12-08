---
type: Inventory
title: "INVENTARIO DE ARQUIVOS - SIAC DBMANAGER"
description: "107 arquivos no diretorio do projeto, 19 extensoes, distribuicao por categoria e criterios de exclusao."
tags: [siac-dbmanager, 12-inventario]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: dir
    resource: ../../
    title: "Diretorio do projeto (Get-ChildItem -Recurse -File)"
---

# INVENTARIO DE ARQUIVOS - SIAC DBMANAGER

## 1. Contagem (CONFIRMADO, 2026-11-23)

| Extensao | Quantidade | Categoria |
|---|---:|---|
| `.png` | 29 | recurso grafico |
| `.pas` | 28 | codigo-fonte |
| `.bmp` | 15 | recurso grafico |
| `.dfm` | 11 | formulario VCL |
| `.exe` | 2 | binario pre-compilado |
| `.dll` | 2 | OpenSSL |
| `.jpg` | 2 | recurso grafico |
| `.ico` | 2 | icone |
| `.txt` | 2 | documentacao auxiliar |
| `.zip` | 2 | DLLs compactadas |
| `.local` | 2 | configuracao local de IDE |
| `.identcache` | 2 | cache de IDE |
| `.res` | 2 | recurso compilado |
| `.fr3` | 1 | layout FastReport |
| `.dat` | 1 | cache (`iphist.dat`) |
| `.dproj` | 1 | projeto MSBuild |
| `.dpr` | 1 | programa principal |
| `.lnk` | 1 | atalho |
| `.vlb` | 1 | arquivo de IDE |
| **Total** | **107** | 19 extensoes |

## 2. Distribuicao por pasta

| Pasta | Conteudo |
|---|---|
| `Fontes\` | 28 `.pas`, 11 `.dfm`, `.dpr`, `.dproj`, 2 `.res`, 2 `.identcache`, 2 `.local`, `.vlb` |
| `Fontes\icones\` | 29 `.png`, 15 `.bmp`, 2 `.jpg`, 1 `.ico`, 1 `.lnk` |
| `Fontes\ImageListMenssagensBPM\` | 8 `.bmp` |
| `Fontes\Win32\Debug\` | `SiacDBManager.exe` (52.251,8 KB), 2 `.dll`, `iphist.dat`, `Arquivos\icones\` (9 `.png`), `Relatorios\Old_RelatorioFichaCadastro.fr3` |
| `Fontes\Win32\Release\` | `SiacCleanBase.exe` (14.726,5 KB) |
| `Dll Email\` | `libcrypto-1_1.zip`, `libssl-1_1.zip`, `README.txt` |
| raiz | `Link Icons.txt` |

## 3. Criterios de exclusao da analise de codigo

| Excluido | Motivo |
|---|---|
| 2 `.exe` | binarios, nao fonte; apenas registrados (TECH-005) |
| 2 `.dll` + 2 `.zip` | bibliotecas de terceiros; origem registrada (SEG-013) |
| 44 imagens + 8 `.bmp` de mensagem | recursos graficos; inventariados em `09-INTERFACES-VISUAIS/RECURSOS` |
| `.identcache`, `.local`, `.vlb`, `iphist.dat` | artefatos de IDE |
| `.fr3` | layout binario/textual FastReport; conteudo NAO ACESSIVEL |

## 4. Tamanhos relevantes

| Arquivo | Bytes |
|---|---:|
| `Principal.dfm` | 1.769.145 |
| `uViewMain.dfm` | 1.597.359 |
| `uViewlogin.dfm` | 129.299 |
| `unit_empresasDados.dfm` | 72.512 |
| `unit_RelCadastros.dfm` | 61.152 |
| `uViewProgressBar.dfm` | 31.732 |
| `uViewOracleIMP.dfm` | 13.168 |
| `uViewOracleEXP.dfm` | 12.902 |
| `uViewMensagens.dfm` | 4.470 |
| `unit_containerLogin.dfm` | 328 |
| `uDataModule.dfm` | 271 |

## 5. Evidencias

- `Get-ChildItem -Recurse -File` no diretorio raiz do projeto; agrupamento por extensao; `(Get-Content).Count` por `.pas`.
- O CSV correspondente (`INVENTARIO-ARQUIVOS.csv`) foi gerado pelo mesmo comando.
