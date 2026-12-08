---
type: Inventory
title: "INVENTARIO DO BANCO - SIAC DBMANAGER"
description: "Objetos Oracle referenciados no codigo, classificados por origem de evidencia; tipos, PK/FK e volumes sao NAO ACESSIVEIS."
tags: [siac-dbmanager, 07-banco-de-dados, inventario]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fontes
    resource: ../../Fontes/
    title: "SQL em .pas e .dfm"
---

# INVENTARIO DO BANCO - SIAC DBMANAGER

## 1. Metodo

Varredura de todas as ocorrencias de `FROM`/`JOIN`/`UPDATE`/`DELETE`/`TRUNCATE`/`INSERT`/`ALTER` nas 28 unidades `.pas` e nos `.dfm` (`uViewMain.dfm`, `Principal.dfm`, `unit_empresasDados.dfm`, `unit_RelCadastros.dfm`). **Nao houve conexao ao banco**: a existencia real, tipos de coluna, PK/FK e volumes sao **NAO ACESSIVEIS**.

## 2. Contagem por categoria

| Categoria | Quantidade | Exemplos |
|---|---:|---|
| Tabelas de negocio referenciadas | 10 | `EMPRESAS`, `CADASTROS`, `FUNCIONARIOS`, `FINANCEIRO`, `FINANCEIRO_FLUXO`, `CREDITOS`, `CREDITOS_MOVIMENTOS`, `EMPRESA_PADRAO`, `CIDADES`, `PRODUTOS`/`PRODUTOS_EMPRESAS`/`ESTOQUES` |
| Tabelas de dicionario (views Oracle) | 8 | `USER_TABLES`, `COLS`, `USER_OBJECTS`, `DBA_USERS`, `DBA_SEGMENTS`, `DBA_DATA_FILES`, `DBA_FREE_SPACE`, `DBA_CONSTRAINTS`, `DBA_DIRECTORIES`, `ALL_DIRECTORIES`, `NLS_DATABASE_PARAMETERS` |
| Visoes dinamicas `V$`/`GV$` | 7 | `V$VERSION`, `V$INSTANCE`, `V$SESSION`, `V$PARAMETER`, `V$DATABASE`, `GV$DATABASE`, `GLOBAL_NAME` |
| Objetos mencionados apenas em whitelist | ~140 | ver [RN-000002](../06-REGRAS-DE-NEGOCIO/RN-000002-tabelas-protegidas.md) |
| Objetos PL/SQL (procedures/functions/triggers) | 0 no repositorio | triggers sao apenas **alvo** de `ALTER TRIGGER ... DISABLE` |

## 3. Operacoes por objeto (resumo)

| Objeto | SELECT | INSERT | UPDATE | DELETE | TRUNCATE | DDL |
|---|:--:|:--:|:--:|:--:|:--:|:--:|
| `EMPRESAS` | SIM | - | SIM (status, CNPJ, padrao) | SIM (por empresa) | - | - |
| `CADASTROS` | SIM | - | SIM (transferencia) | NAO (excluido do script) | - | - |
| `FUNCIONARIOS` | SIM (contagem) | - | SIM (com BUG-012) | NAO | - | - |
| `FINANCEIRO` | SIM | - | SIM (3 campos) | SIM (ROWID) | - | - |
| `FINANCEIRO_FLUXO` | - | - | - | SIM | - | - |
| `CREDITOS` | SIM | - | - | SIM | SIM | - |
| `CREDITOS_MOVIMENTOS` | - | - | - | SIM | SIM | - |
| `EMPRESA_PADRAO` | SIM | - | SIM | - | - | - |
| `CIDADES` | SIM | - | - | - | - | - |
| `USER_TABLES`/`COLS` | SIM | - | - | - | - | - |
| Todas as nao protegidas | `COUNT(*)` | - | - | - | SIM | - |
| Usuarios/triggers/constraints | SIM | - | - | - | - | `DROP USER`, `CREATE USER`, `ALTER ... DISABLE`, `ALTER SYSTEM` |

## 4. SQL de maior impacto

| SQL | Origem | Efeito |
|---|---|---|
| `TRUNCATE TABLE <tabela>` | `Classe.LimparMovimento.pas:339` | apaga todas as linhas de cada tabela nao protegida |
| `DELETE FROM <tabela> WHERE <col> = <empresa>` | geradores | apaga dados de uma empresa em todo o schema |
| `UPDATE <tabela> SET <col> = <novo> WHERE <col> = <antigo>` | geradores | troca CNPJ em todo o schema |
| `ALTER TABLE ... DISABLE CONSTRAINT` | `uScriptGeneratorTriggers.pas` | desativa integridade referencial |
| `DROP USER ... CASCADE` / `CREATE USER ... grant dba` | `Classe.DBA.Oracle.pas`, DFM | administra usuarios Oracle |

## 5. Lacunas (NAO ACESSIVEL)

- DDL de criacao das tabelas, tipos, tamanhos, defaults, constraints e indices.
- Corpos de triggers/procedures/functions do ERP (nenhum `.sql`/PLSQL no diretorio).
- Confirmacao de que as ~140 tabelas da whitelist existem no schema alvo.
- Volumes reais (o sistema calcula `COUNT(*)` em runtime, nao ha estatisticas no repositorio).
- Versao real do Oracle (a UI **espera** `19.*`, ver RN-000016).

## 6. Evidencias

- `Classe.LimparMovimento.pas:104-174, 366-411`; `Classe.DBA.Oracle.pas:250-379, 469-586`; geradores; `uViewMain.dfm:12016-12040, 13696`.
