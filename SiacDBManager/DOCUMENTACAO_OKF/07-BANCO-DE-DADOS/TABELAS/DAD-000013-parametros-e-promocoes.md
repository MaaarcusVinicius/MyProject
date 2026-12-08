---
type: Database Table
title: "DAD-000013 - PARAMETROS* e PROMOCOES"
description: "Familias de tabelas de parametros e PROMOCOES: tratamento especial nos geradores de SQL dinamico."
id: DAD-000013
tags: [siac-dbmanager, 07-banco-de-dados, dad]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: gen
    resource: ../../../Fontes/classe.ManagerDeleteEmpresa.pas
    title: "SQL de geracao (55-73)"
  - id: limpar
    resource: ../../../Fontes/Classe.LimparMovimento.pas
    title: "Whitelist (109-172)"
---

# DAD-000013 - PARAMETROS* e PROMOCOES

## 1. Objetos

| Objeto | Onde aparece |
|---|---|
| `PARAMETROS`, `PARAMETROS1`, `PARAMETROS2`, `PARAMETROS3`, `PARAMETROS_ECOMMERCE` | whitelist RN-000002 (`Classe.LimparMovimento.pas:109-110`) |
| Qualquer tabela com `TABLE_NAME LIKE '%PARAMETRO%'` | bloco 2 dos 3 geradores de script |
| `PROMOCOES` | `NOT IN ('EMPRESAS','PROMOCOES')` nos geradores de troca; `NOT IN (...,'PROMOCOES')` nos de exclusao |

## 2. Regra de tratamento (CONFIRMADO)

Os geradores separam propositalmente as tabelas de parametros em um bloco proprio de `UNION ALL`:

```sql
-- bloco 1: tabelas normais, NOT LIKE '%PARAMETRO%'
-- bloco 2: tabelas LIKE '%PARAMETRO%'
-- bloco 3: EMPRESAS
```

Ou seja, tabelas de parametros **recebem** `UPDATE`/`DELETE` por empresa, mas em um bloco distinto (a ordem de execucao segue a ordem do `UNION ALL`, que nao e garantida sem `ORDER BY`). `PROMOCOES` e sempre preservada.

`fnc_contar_registros_tabela` e `ValidarCaracterString` (`Classe.funcoes.pas`) sao as unicas protecoes de nome de tabela against injection, e nao se aplicam aos geradores.

## 3. Achados

| ID | Achado |
|---|---|
| DERIVADO | A separacao por blocos nao altera o efeito (todos sao executados), mas sugere intencao de ordem/auditoria |
| SEG-011 | `EMPRESA_ID` concatenado como literal nos UPDATEs/DELETEs de parametros |
| NAO IDENTIFICADO | Colunas e finalidade de cada `PARAMETROS*` (alem de `EMPRESA_ID`/`SIAC_EMPRESA_ID`) |
| NAO ACESSIVEL | Se `%PARAMETRO%` corresponde a tabelas reais no schema alvo |

## 4. Evidencias

- `classe.ManagerDeleteEmpresa.pas:55-73`; `classe.ManagerTrocaEmpresas.pas:45-67`; `classe.uScriptGeneratorDeleteEmpresas.pas:35-53`; `Classe.LimparMovimento.pas:109-110`.
