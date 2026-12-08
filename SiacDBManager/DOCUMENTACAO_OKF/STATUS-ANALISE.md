---
type: Status Report
title: "STATUS DA ANALISE - SIAC DBMANAGER"
description: "Estado da analise estatica: contagens fisicas, cobertura por dominio, bloqueadores e decisoes em aberto para a migracao Go (Golang)."
tags: [siac-dbmanager]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fontes
    resource: ../Fontes/
    title: "Diretorio de codigo-fonte Delphi analisado"
---

# STATUS DA ANALISE - SIAC DBMANAGER

**Ultima atualizacao:** 2026-11-24 · **Etapa atual:** FASE 1 (mapeamento) **CONCLUIDA** · **Proxima etapa:** decisoes de arquitetura Go (`17-MIGRACAO-GO`).

---

## 1. Situacao geral

| Indicador | Valor |
|---|---|
| Modo | Engenharia reversa estatica, somente leitura |
| Fases de mapeamento concluidas | 8 de 8 (inventario, arquitetura, elementos, funcionalidades, regras, banco, integracoes, rastreabilidade) |
| Unidades `.pas` lidas | 28 / 28 (11.038 linhas) |
| Formularios `.dfm` examinados | 11 / 11 |
| Classes/DataModules mapeados (`DOC-`) | 17 |
| Analises de unidade (`ANALISE-`) | 7 |
| Funcionalidades (`FUNC-`) | 18 |
| Regras de negocio (`RN-`) | 16 |
| Objetos de banco documentados (`DAD-`) | 13 |
| Telas (`FORM-`) | 12 |
| Integracoes (`INT-`) | 6 |
| Matrizes de rastreabilidade | 4 |
| Defeitos/achados | 46 BUG + 17 SEG + 29 TECH + 11 CFG |
| Testes automatizados no legado | 0 (confirmado) |
| Bloqueadores ativos | 4 (ver §4) |

## 2. Contagem fisica (CONFIRMADO)

| Metrica | Valor |
|---|---|
| Arquivos no diretorio do projeto | 107 |
| Extensoes distintas | 19 |
| `.pas` | 28 |
| `.dfm` | 11 |
| `.png` / `.bmp` / `.jpg` / `.ico` | 29 / 15 / 2 / 2 |
| `.exe` pre-compilados | 2 (`Win32\Debug\SiacDBManager.exe`, `Win32\Release\SiacCleanBase.exe`) |
| `.dll` OpenSSL | 2 (`libssl-1_1.dll`, `libcrypto-1_1.dll`) |
| Maior unidade | `uViewMain.pas` - 3.070 linhas |
| Maior DFM | `Principal.dfm` - 1.769.145 bytes |
| Projeto MSBuild | `ProjectVersion 20.1`, `FrameworkType VCL`, plataforma Win32 |
| `VerInfo_Keys` | `FileVersion=1.0.0.0` / `ProductVersion=1.0.0.0` |
| Versao exibida na UI | `1.1.5.3 - R08 - @2026` (`uViewMain.pas:1810`) - **divergente** |

## 3. Cobertura por dominio

| Dominio | Documentos | Estado |
|---|---:|---|
| 01-VISAO-GERAL | 5 + index | CONCLUIDO |
| 02-PROJETOS | 1 + index | CONCLUIDO (projeto unico) |
| 03-MODULOS | 1 + index | CONCLUIDO |
| 04-ELEMENTOS | 17 DOC + 7 ANALISE + 2 indices | CONCLUIDO |
| 05-FUNCIONALIDADES | 18 FUNC + indice | CONCLUIDO |
| 06-REGRAS-DE-NEGOCIO | 16 RN + indice | CONCLUIDO |
| 07-BANCO-DE-DADOS | 13 DAD + 4 referencias + indices | PARCIAL (sem dicionario real) |
| 08-INTEGRACOES | 6 INT + indice | CONCLUIDO (SOAP sem WSDL) |
| 09-INTERFACES-VISUAIS | 12 FORM + navegacao | CONCLUIDO (sem captura de tela) |
| 10-CONFIGURACOES-E-SEGURANCA | 1 | CONCLUIDO |
| 11-DEPENDENCIAS-E-EXECUCAO | 5 | CONCLUIDO |
| 12-INVENTARIO | 4 + CSV | CONCLUIDO |
| 13-MATRIZ-DE-RASTREABILIDADE | 4 + indice | CONCLUIDO |
| 14-TESTES-E-QUALIDADE | 1 | PROPOSTA (cenarios) |
| 15-PENDENCIAS-E-LACUNAS | 4 | CONCLUIDO |
| 16-AUDITORIA | 5 | CONCLUIDO |
| 17-MIGRACAO-GO | 4 | PROPOSTA (`status: draft`) |

## 4. Bloqueadores (nao resolvidos por analise estatica)

| # | Bloqueador | Impacto | Classificacao |
|---:|---|---|---|
| B1 | Base Oracle real indisponivel | tipos de coluna, PK/FK, constraints, existencia real das ~140 tabelas protegidas e volumes | NAO ACESSIVEL |
| B2 | Servico SOAP `WebServiceSS.asmx` nao consultado | contrato completo de `LoginTecnicoArqBase`, codigos de erro, politica de senha | NAO ACESSIVEL |
| B3 | Sistema nao executado | comportamento real de DDL/DML, telas, progresso e e-mail | NAO ACESSIVEL |
| B4 | Capturas de tela ausentes (so ha icones `.png`/`.bmp`) | conferencia visual de layout das 12 telas | NAO ACESSIVEL |

## 5. Decisoes em aberto (para o solicitante)

| # | Decisao | Onde impacta |
|---:|---|---|
| D1 | GUI Go: **Wails** / **Fyne** / **Gio** ou **CLI + TUI (Cobra + Bubbletea)**? | [17-MIGRACAO-GO](17-MIGRACAO-GO/index.md), `09-INTERFACES-VISUAIS` |
| D2 | Driver Oracle: **`sijms/go-ora/v2`** (100% Pure Go, modo Direct) ou `godror` (ODPI-C)? | `11-DEPENDENCIAS-E-EXECUCAO`, `INT-000002` |
| D3 | Manter ou **remover** envio de e-mail de log com dados da maquina? | `SEG-012`, `FUNC-000017` |
| D4 | Manter compatibilidade com a cifra `SIAC_CriptografarSenha` ou adotar Argon2? | `RN-000011`, `SEG-006` |
| D5 | Replicar fielmente os 46 BUG ou corrigi-los na migracao? | `BUGS-IDENTIFICADOS` |
| D6 | Confirmar se telas legadas `Principal`/`unit_empresasDados` entram no escopo | `FORM-000009`, `FORM-000010` |
| D7 | Definir politica de permissoes (lista hardcoded de 9 usuarios) | `RN-000012`, `SEG-003`, `SEG-004` |
| D8 | Destino dos logs `C:\SiacDBManagerLogs` e scripts `.txt` | `10-CONFIGURACOES-E-SEGURANCA` |

> Nenhum lote novo de analise foi iniciado alem do mapeamento: o passo seguinte depende das decisoes D1-D8.
