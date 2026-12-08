---
type: Defect Register
title: "INFORMACOES NAO IDENTIFICADAS / NAO ACESSIVEIS"
description: "12 itens nao identificados, 6 nao aplicaveis e 4 bloqueadores nao acessiveis, com a distincao explicita entre eles."
tags: [siac-dbmanager, 15-pendencias]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fontes
    resource: ../../Fontes/
    title: "Diretorio analisado"
---

# INFORMACOES NAO IDENTIFICADAS / NAO ACESSIVEIS

## 1. NAO IDENTIFICADO (12) - nao localizado nos artefatos examinados

| # | Item | Onde falta |
|---:|---|---|
| 1 | Semantica de `FINANCEIRO.STATUS` (`A`, `B`, `C`, `D`, `P`) | `Classe.MovimentoFinanceiro.pas:238-243` |
| 2 | Semantica de `CADASTROS.SITUACAO` (apenas `'Inativo'` citado) | `classe.ManagerDeleteEmpresa.pas:121` |
| 3 | Semantica de `EMPRESAS.ATIVO` / `EMPRESAS.STATUS` | DFM, `Classe.ConsultaEmpresa.pas:169` |
| 4 | Semantica da coluna `EMPRESA_ALTERACAO` | geradores de troca |
| 5 | Contrato completo de `<Ativo>` no retorno SOAP | `Api.Base.pas:142-149` |
| 6 | Rotina de **reativacao** (`ENABLE`) de triggers/constraints | varredura (a UI diz que e reversivel) |
| 7 | Colunas e finalidade de `PARAMETROS*` e `PROMOCOES` | DAD-000013 |
| 8 | Colunas de `FINANCEIRO_FLUXO` alem de `EMPRESA_ID`/`DOCUMENTO_ID` | DAD-000005 |
| 9 | Colunas de `CREDITOS_MOVIMENTOS` alem de `CREDITO_ID` | DAD-000007 |
| 10 | Politica de privilegios Oracle exigida (`DBA_*`, `V$*`, `ALTER SYSTEM`) | DERIVADO do SQL |
| 11 | Limite de tamanho do identificador Oracle na versao alvo | `Classe.funcoes.pas:240-244` |
| 12 | Versao exata do RAD Studio (apenas `ProjectVersion 20.1` + pacotes `*_290`) | `.dproj` |

## 2. NAO ACESSIVEL (4 bloqueadores)

| # | Bloqueador | Impacto |
|---:|---|---|
| B1 | Base Oracle real (DDL, tipos, PK/FK, triggers, volumes) | `07-BANCO-DE-DADOS`, RN-000002, FUNC-000013 |
| B2 | WSDL/servico SOAP `WebServiceSS.asmx` | INT-000001, RN-000011 |
| B3 | Execucao do sistema (comportamento real de DDL/DML/telas) | todas as 18 FUNC |
| B4 | Capturas de tela | 12 FORM |

Detalhes em [DEPENDENCIAS-INACESSIVEIS](DEPENDENCIAS-INACESSIVEIS.md) e [STATUS-ANALISE](../STATUS-ANALISE.md).

## 3. NAO APLICAVEL (6)

| # | Item | Motivo |
|---:|---|---|
| 1 | Conteudo de imagens `.png`/`.bmp` | sao icones, nao informacao de negocio |
| 2 | Conteudo dos 2 `.exe` | binarios, nao fonte |
| 3 | Conteudo das 2 `.dll` OpenSSL | biblioteca de terceiros |
| 4 | Enums/interfaces | **0** declarados no projeto |
| 5 | Threads/paralelismo | **0**; tudo sincrono |
| 6 | Testes automatizados | **0** no legado |

## 4. HIPOTESES registradas (nao promovidas a regra)

| # | Hipoteses | Status |
|---:|---|---|
| 1 | `TApi.Get/GetFile/Put` sao reaproveitamento de outro projeto com API REST | HIPOTESE (codigo morto confirmado) |
| 2 | `unit_containerLogin` seria um overlay translucido de login | HIPOTESE (classe vazia) |
| 3 | `STATUS='A'` significa "Aberto" | HIPOTESE (marcado NAO IDENTIFICADO) |
| 4 | Managers sao a versao "oficial" e geradores a versao legada | DERIVADO (`.dpr` nao referencia a tela legada) |
| 5 | `DELETE FINANCEIRO_FLUXO` pode remover fluxos de documento duplicado em outra empresa | HIPOTESE |

## 5. Evidencias

- Varredura integral dos 28 `.pas`, 11 `.dfm`, `.dpr`, `.dproj` e listagem de arquivos.
