---
type: Inventory
title: "COBERTURA DA ANALISE - SIAC DBMANAGER"
description: "Indicadores de cobertura fisica, tecnica e funcional da engenharia reversa estatica, com o que nao foi possivel cobrir."
tags: [siac-dbmanager, 12-inventario, cobertura]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fontes
    resource: ../../Fontes/
    title: "Diretorio analisado"
---

# COBERTURA DA ANALISE - SIAC DBMANAGER

## 1. Cobertura fisica

| Metrica | Coberto / Total | % |
|---|---:|---:|
| Unidades `.pas` lidas integralmente | 28 / 28 | 100% |
| Linhas de `.pas` examinadas | 11.038 / 11.038 | 100% |
| `.dfm` examinados | 11 / 11 | 100% |
| Arquivos inventariados | 107 / 107 | 100% |
| SQLs em `.dfm` relevantes transcritos | 14 / 14 | 100% |
| Conteudo de imagens/`.fr3`/`.exe` | 0 | NAO APLICAVEL |

## 2. Cobertura tecnica

| Metrica | Coberto / Total | % |
|---|---:|---:|
| Classes/DataModules com `DOC-` | 17 / 17 | 100% |
| Formularios com `FORM-` | 11 / 11 + 1 dinamico | 100% |
| Funcionalidades com `FUNC-` | 18 / 18 | 100% |
| Regras com `RN-` | 16 / 16 | 100% |
| Objetos de banco com `DAD-` | 13 / 13 | 100% |
| Integracoes com `INT-` | 6 / 6 | 100% |
| Conceitos com secao de evidencia | ~100% | - |

## 3. Cobertura funcional

| Metrica | Valor |
|---|---|
| Fluxos **executados** | 0 / 18 (NAO ACESSIVEL B3) |
| Fluxos **derivados do codigo** | 18 / 18 |
| Contratos externos confirmados | 0 (SOAP WSDL, SMTP, schema Oracle = NAO ACESSIVEL) |
| Capturas de tela | 0 / 12 (NAO ACESSIVEL B4) |
| Testes automatizados no legado | 0 |

## 4. O que nao foi coberto (declarado)

| # | Item | Classificacao |
|---:|---|---|
| 1 | Tipos/PK/FK/indices/constraints reais do Oracle | NAO ACESSIVEL (B1) |
| 2 | Corpos de triggers/procedures/functions do ERP | NAO ACESSIVEL (B1) |
| 3 | WSDL completo e semantica de `<Ativo>` | NAO ACESSIVEL (B2) |
| 4 | Comportamento em runtime (telas, DDL, e-mail) | NAO ACESSIVEL (B3) |
| 5 | Aparencia visual das telas | NAO ACESSIVEL (B4) |
| 6 | Conteudo do `.fr3` | NAO ACESSIVEL |
| 7 | Dependencias internas do repositorio SIAC alem dos cabecalhos | NAO ACESSIVEL |
| 8 | Semantica de `STATUS` (`A/B/C/D/P`) e `SITUACAO` | NAO IDENTIFICADO |
| 9 | Politica de privilegios Oracle do usuario real | NAO IDENTIFICADO |
| 10 | Versao exata do RAD Studio | DERIVADO (pacotes `*_290`) |

## 5. Declaracao de honestidade

Nenhuma informacao foi inventada para preencher pastas ou tabelas. Onde a evidencia e apenas o nome de um componente ou comentario de codigo, o documento marca **HIPOTESE** ou **DERIVADO**. As contagens foram obtidas por comandos reproduziveis (`Get-ChildItem`, `(Get-Content).Count`, `Select-String`) e nao por estimativa visual.

## 6. Evidencias

- Comandos registrados ao longo de `12-INVENTARIO/*` e `16-AUDITORIA/AUDITORIA-FINAL.md`.
