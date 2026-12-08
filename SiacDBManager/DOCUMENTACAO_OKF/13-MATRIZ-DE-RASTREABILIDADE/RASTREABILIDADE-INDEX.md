---
type: Index
title: "RASTREABILIDADE-INDEX"
description: "Metodo, legenda de IDs e cobertura das quatro matrizes cruzadas do bundle."
tags: [siac-dbmanager, 13-matriz]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: bundle
    resource: ../
    title: "Bundle DOCUMENTACAO_OKF"
---

# RASTREABILIDADE-INDEX

## 1. Legenda de identificadores

| Prefixo | Significado | Faixa |
|---|---|---|
| `PROJ-` | Projeto | 0001 |
| `DOC-` | Classe/DataModule | 000001-000017 |
| `ANALISE-` | Analise de unidade | 7 documentos |
| `FUNC-` | Funcionalidade | 000001-000018 |
| `RN-` | Regra de negocio | 000001-000016 |
| `DAD-` | Objeto de banco | 000001-000013 |
| `INT-` | Integracao | 000001-000006 |
| `FORM-` | Tela | 000001-000012 |
| `BUG-` | Defeito funcional | 001-047 (46 catalogados) |
| `SEG-` | Achado de seguranca | 001-017 (29 catalogados) |
| `TECH-` | Divida tecnica | 001-032 (29 catalogados) |
| `CFG-` | Achado de configuracao | 001-011 (11 catalogados) |

## 2. Metodo

Cada matriz cruza identificadores **ja documentados** com uma evidencia de arquivo+linha. Nenhuma celula foi preenchida por inferencia sem origem: onde nao ha relacao confirmada, usa-se `—` ou `NAO IDENTIFICADO`.

## 3. Cobertura das matrizes

| Matriz | Linhas | Colunas | Finalidade |
|---|---:|---|---|
| `MATRIZ-FUNCIONALIDADES` | 18 | 7 | ir do caso de uso a regra, classe, tabela, tela e defeito |
| `MATRIZ-CODIGO-DOCUMENTO` | 28 | 4 | ir do arquivo `.pas` ao `DOC-`/`FORM-`/`ANALISE-` e a linhas |
| `MATRIZ-BANCO-CODIGO` | 13 | 4 | ir do objeto Oracle a unidade e a operacao |
| `MATRIZ-TELAS` | 12 | 4 | ir da tela aos eventos e classes |

## 4. Verificacao

A checagem de links e referenciasQuebradas do bundle esta em [16-AUDITORIA/REFERENCIAS-QUEBRADAS.md](../16-AUDITORIA/REFERENCIAS-QUEBRADAS.md).
