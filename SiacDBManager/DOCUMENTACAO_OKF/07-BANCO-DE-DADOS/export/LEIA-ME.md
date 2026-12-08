---
type: Reference
title: "LEIA-ME - Exportacao de schema (ausente)"
description: "Registro de que nenhum dump de schema Oracle existe no repositorio e do procedimento proposto para obte-lo antes da migracao Go."
tags: [siac-dbmanager, 07-banco-de-dados]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: repo
    resource: ../../../Fontes/
    title: "Diretorio do projeto (sem arquivos .sql)"
---

# LEIA-ME - Exportacao de schema (ausente)

## 1. Situacao (CONFIRMADO)

`Get-ChildItem` no diretorio `C:\sistemas\Siac\Subsistemas\SiacDBManager` retornou **0 arquivos `.sql`**. O unico artefato proximo e `Win32\Debug\Relatorios\Old_RelatorioFichaCadastro.fr3` (layout FastReport, nao schema).

O `MODELO-DADOS.md` deste bundle foi montado **exclusivamente** a partir das colunas citadas no codigo. Nao ha DDL, tipos, PK/FK, constraints, indices, defaults nem estatisticas.

## 2. Procedimento proposto (PROPOSTA, `status` deste conceito: stable; conteudo e proposta)

Antes de implementar a camada de dados em Go, executar na base real (com usuario privilegiado) e versionar os resultados:

```sql
SELECT DBMS_METADATA.GET_DDL('TABLE', TABLE_NAME, USER) FROM USER_TABLES;
SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE, DATA_LENGTH, NULLABLE, DATA_DEFAULT
  FROM USER_TAB_COLUMNS ORDER BY TABLE_NAME, COLUMN_ID;
SELECT * FROM USER_CONSTRAINTS;
SELECT * FROM USER_CONS_COLUMNS;
SELECT * FROM USER_INDEXES;
SELECT OBJECT_NAME, OBJECT_TYPE, STATUS FROM USER_OBJECTS;
SELECT NAME, TYPE, LINE, TEXT FROM USER_SOURCE ORDER BY NAME, TYPE, LINE;
```

## 3. Por que isso e bloqueador

Sem esse material, a migracao nao pode:
- validar a whitelist de ~140 tabelas protegidas ([RN-000002](../../06-REGRAS-DE-NEGOCIO/RN-000002-tabelas-protegidas.md));
- confirmar que `SET ... = ''` grava NULL (comportamento Oracle);
- conhecer triggers/constraints antes de [FUNC-000007](../../05-FUNCIONALIDADES/FUNC-000007-desativar-objetos.md) e [FUNC-000013](../../05-FUNCIONALIDADES/FUNC-000013-limpeza-movimento.md);
- reproduzir a ordem correta de `DELETE`/`TRUNCATE` sem violar FKs.

Registrado como **B1** em [STATUS-ANALISE](../../STATUS-ANALISE.md).
