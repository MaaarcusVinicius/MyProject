---
type: Traceability Matrix
title: "MATRIZ BANCO x CODIGO"
description: "13 objetos de banco x unidade que os referencia x operacoes SQL x documento DAD."
tags: [siac-dbmanager, 13-matriz]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fontes
    resource: ../../Fontes/
    title: "SQL embutido"
---

# MATRIZ BANCO x CODIGO

| DAD | Objeto | Unidades | Operacoes |
|---|---|---|---|
| 000001 | `EMPRESAS` | `Classe.ConsultaEmpresa`, `Classe.DBA.Oracle`, `uViewMain.dfm`, `Principal`, 4 geradores/managers | SELECT, UPDATE (status/CNPJ/padrao), DELETE |
| 000002 | `CADASTROS` | `Classe.MovimentoFinanceiro`, `classe.ManagerDeleteEmpresa`, `uViewMain.dfm`, `unit_RelCadastros.dfm`, `Principal` | SELECT (join/contagem/relatorio), UPDATE (transferencia) |
| 000003 | `FUNCIONARIOS` | `classe.ManagerDeleteEmpresa`, `uViewMain.dfm` | SELECT (contagem), UPDATE (BUG-012) |
| 000004 | `FINANCEIRO` | `Classe.MovimentoFinanceiro`, `uViewMain.dfm` | SELECT filtrado, UPDATE (3 campos), DELETE (ROWID), TRUNCATE (via limpeza) |
| 000005 | `FINANCEIRO_FLUXO` | `Classe.MovimentoFinanceiro` | DELETE (empresa+documento) |
| 000006 | `CREDITOS` | `Classe.MovimentoFinanceiro` | SELECT (empresa/periodo), DELETE, TRUNCATE |
| 000007 | `CREDITOS_MOVIMENTOS` | `Classe.MovimentoFinanceiro` | DELETE, TRUNCATE |
| 000008 | `EMPRESA_PADRAO` | `classe.ManagerDeleteEmpresa` | SELECT, UPDATE (ROWNUM=1) |
| 000009 | `CIDADES` | `Classe.ConsultaEmpresa`, `unit_RelCadastros.dfm` | SELECT (join) |
| 000010 | `PRODUTOS`/`PRODUTOS_EMPRESAS`/`ESTOQUES` | `uViewMain.dfm`, `Principal` | SELECT (subconsultas de contagem) |
| 000011 | `USER_TABLES`, `COLS`, `USER_OBJECTS`, `DBA_CONSTRAINTS`, `DBA_USERS`, `DBA_SEGMENTS`, `DBA_DATA_FILES`, `DBA_FREE_SPACE`, `DBA_DIRECTORIES`, `ALL_DIRECTORIES`, `NLS_DATABASE_PARAMETERS`, `GLOBAL_NAME` | `Classe.LimparMovimento`, `Classe.DBA.Oracle`, 3 geradores, `Classe.OracleExp/Imp`, `uViewOracleEXP/IMP` | SELECT (descoberta de schema) |
| 000012 | `V$VERSION`, `V$INSTANCE`, `V$SESSION`, `V$PARAMETER`, `V$DATABASE`, `GV$DATABASE` | `Classe.DBA.Oracle` | SELECT (parametros/sessoes), `ALTER SYSTEM KILL/DISCONNECT` |
| 000013 | `PARAMETROS*`, `PROMOCOES` | 3 geradores, `Classe.LimparMovimento` | UPDATE/DELETE (bloco proprio), PROMOCOES sempre preservada |

## Operacoes sem tabela (DDL de instancia)

| Comando | Unidade |
|---|---|
| `DROP USER ... CASCADE` | `Classe.DBA.Oracle.pas:449` |
| `CREATE USER ...` + ~40 grants | `uViewMain.dfm:13696` |
| `ALTER TRIGGER ... DISABLE` / `ALTER TABLE ... DISABLE CONSTRAINT` | `classe.uScriptGeneratorTriggers.pas` |
| `ALTER SYSTEM KILL/DISCONNECT SESSION` | `Classe.DBA.Oracle.pas:462-463` |
| `TRUNCATE TABLE <dinamico>` | `Classe.LimparMovimento.pas:339` |
