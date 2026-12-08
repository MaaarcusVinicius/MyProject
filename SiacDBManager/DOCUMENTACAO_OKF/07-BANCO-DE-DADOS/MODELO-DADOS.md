---
type: Database Reference
title: "MODELO DE DADOS (DERIVADO DO CODIGO) - SIAC DBMANAGER"
description: "Colunas e relacionamentos inferidos exclusivamente do SQL embutido no codigo Delphi; sem dicionario real."
tags: [siac-dbmanager, 07-banco-de-dados, modelo]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fontes
    resource: ../../Fontes/
    title: "SQL em .pas e .dfm"
---

# MODELO DE DADOS (DERIVADO DO CODIGO) - SIAC DBMANAGER

> **Aviso:** este nao e um DER real. E o conjunto de colunas **que o codigo menciona**. Tipos, nulabilidade, PK/FK e constraints sao **NAO ACESSIVEIS**.

## 1. Relacionamentos derivados

```mermaid
erDiagram
  EMPRESAS ||--o{ CADASTROS : "EMPRESA_ID"
  EMPRESAS ||--o{ FUNCIONARIOS : "EMPRESA_ID"
  EMPRESAS ||--o{ FINANCEIRO : "EMPRESA_ID"
  EMPRESAS ||--o{ CREDITOS : "EMPRESA_ID"
  EMPRESAS ||--o{ PRODUTOS_EMPRESAS : "EMPRESA_ID"
  EMPRESAS ||--o{ ESTOQUES : "EMPRESA_ID"
  EMPRESAS ||--o| EMPRESA_PADRAO : "EMPRESA_ID"
  CIDADES ||--o{ EMPRESAS : "CIDADE_ID"
  CADASTROS ||--o{ FINANCEIRO : "CADASTRO_ID + COMPL_CADASTRO_ID"
  FINANCEIRO ||--o{ FINANCEIRO_FLUXO : "EMPRESA_ID + DOCUMENTO_ID"
  CREDITOS ||--o{ CREDITOS_MOVIMENTOS : "CREDITO_ID"
  PRODUTOS ||--o{ PRODUTOS_EMPRESAS : "PRODUTO_ID"
```

## 2. Colunas por objeto (confirmadas por aparecimento em SQL)

| Objeto | Colunas citadas |
|---|---|
| `EMPRESAS` | `EMPRESA_ID` (PK inferida, `Size=18` no DFM), `RAZAO_SOCIAL` (40), `FANTASIA` (40), `RAZAO_SOCIAL_NFE`, `INSC_MUNICIPAL`, `INSC_ESTADUAL`, `CEP`, `ENDERECO`, `BAIRRO`, `CIDADE_ID`, `DDD`, `FONE_VOZ`, `FONE_FAX`, `FONE_DADOS`, `FONE_WHATSAPP`, `E_MAIL`, `ATIVO` (char 1), `STATUS` |
| `CIDADES` | `CIDADE_ID`, `NOME`, `ESTADO_ID` |
| `CADASTROS` | `CADASTRO_ID`, `COMPL_CADASTRO_ID`, `FANTASIA`, `RAZAO_SOCIAL`, `EMPRESA_ID`, `SITUACAO`, `CODIGO_CLIENTE`, `ENDERECO_FAT`, `BAIRRO_FAT`, `CIDADE_FAT_ID`, `CEP_FAT`, `DDD_FAT` (relatorio) |
| `FUNCIONARIOS` | `EMPRESA_ID`, `ATIVO` |
| `FINANCEIRO` | `EMPRESA_ID`, `TIPO_CONTA` (`CR`/`CP`), `TIPO_DOC`, `CADASTRO_ID`, `COMPL_CADASTRO_ID`, `DOCUMENTO_ID`, `PEDIDO_ID`, `NOSSO_NUMERO`, `VLR_TITULO`, `STATUS` (`A`/`B`/`C`/`D`/`P`), `DT_CADASTRAMENTO`, `DT_EMISSAO`, `DT_VENCTO`, `DT_BAIXA`, `ROWID` |
| `FINANCEIRO_FLUXO` | `EMPRESA_ID`, `DOCUMENTO_ID` |
| `CREDITOS` | `CREDITO_ID`, `EMPRESA_ID`, `DATA_CADASTRO` |
| `CREDITOS_MOVIMENTOS` | `CREDITO_ID` |
| `EMPRESA_PADRAO` | `EMPRESA_ID` |
| `PRODUTOS` / `PRODUTOS_EMPRESAS` / `ESTOQUES` | `PRODUTO_ID`, `EMPRESA_ID`, `ESTOQUE_ATUAL` |
| `PARAMETROS*` | `EMPRESA_ID`/`SIAC_EMPRESA_ID` (via geradores) |
| `PROMOCOES` | (apenas nome, sempre excluida dos scripts) |

## 3. Colunas usadas como chave de propagacao

Os geradores varrem `COLS` procurando **`EMPRESA_ID`, `SIAC_EMPRESA_ID`, `EMPRESA_ALTERACAO`** (troca) ou **`EMPRESA_ID`, `SIAC_EMPRESA_ID`** (exclusao). Isso e o "modelo" real do sistema: a empresa e propagada por convencao de nome de coluna, nao por FK declarada no codigo.

## 4. Sintaxe Oracle legada (CONFIRMADO)

- Outer join com operador `(+)`: `F.CADASTRO_ID = C.CADASTRO_ID (+)` (`Classe.MovimentoFinanceiro.pas:224-225`), `DBA_SEG.OWNER (+) = DBA_USER.USERNAME` (`Classe.DBA.Oracle.pas:583`).
- `ROWNUM = 1` sem `ORDER BY` (`classe.ManagerDeleteEmpresa.pas:183`).
- `NVL`, `TRUNC`, `TO_CHAR`, `||` para concatenacao.
- `ROWID` usado como chave de UPDATE/DELETE.

## 5. Evidencias

- `Classe.ConsultaEmpresa.pas:93-113`; `Classe.MovimentoFinanceiro.pas:207-226`; `Classe.DBA.Oracle.pas:562-583`; `uViewMain.dfm:12016-12040`; `unit_RelCadastros.dfm:191+`.
