---
type: Database Reference
title: "OBJETOS PL/SQL - SIAC DBMANAGER"
description: "NAO ACESSIVEL: nenhum corpo de procedure, function, package ou trigger existe no repositorio; triggers sao apenas alvo de desativacao."
tags: [siac-dbmanager, 07-banco-de-dados]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: gen
    resource: ../../Fontes/classe.uScriptGeneratorTriggers.pas
    title: "SQL de desativacao de triggers"
---

# OBJETOS PL/SQL - SIAC DBMANAGER

## 1. Resultado da varredura (CONFIRMADO)

| Tipo de objeto | Arquivos no repositorio | Corpo disponivel |
|---|---:|---|
| `CREATE OR REPLACE PROCEDURE/FUNCTION/PACKAGE` | 0 | NAO ACESSIVEL |
| `.sql` / `.pks` / `.pkb` / `.trg` | 0 (o unico `.sql` do projeto sao referencias em `C:\sistemas\Siac\Documentos`, fora do escopo) | NAO ACESSIVEL |
| Corpo de trigger | 0 | NAO ACESSIVEL |
| DDL de tabela | 0 | NAO ACESSIVEL |

## 2. O que existe sobre triggers

`classe.uScriptGeneratorTriggers.pas:35-43` consulta `USER_OBJECTS` para listar triggers e gerar:

```sql
ALTER TRIGGER <OBJECT_NAME> DISABLE ;
```

Ou seja: as triggers existem **no banco do cliente**, sao descobertas em runtime e desativadas em massa ([RN-000009](../06-REGRAS-DE-NEGOCIO/RN-000009-desativar-objetos.md)). Seus nomes, eventos e logica sao **NAO IDENTIFICADOS**.

## 3. Consequencia para a migracao

- Nao e possivel documentar regras de negocio implementadas no banco (diferente do acervo de referencia SiacAtendimento, que possuia 50 objetos PL/SQL lidos).
- A migracao para Go nao pode assumir que `TRUNCATE`/`DELETE` em massa seja seguro sem conhecer triggers e constraints do ambiente alvo.
- Recomendacao (PROPOSTA): obter `USER_SOURCE`/`DBA_TRIGGERS`/`DBA_CONSTRAINTS` da base real antes de implementar [FUNC-000007](../05-FUNCIONALIDADES/FUNC-000007-desativar-objetos.md) e [FUNC-000013](../05-FUNCIONALIDADES/FUNC-000013-limpeza-movimento.md) em Go.

## 4. Classificacao

**NAO ACESSIVEL** (B1 em [STATUS-ANALISE](../STATUS-ANALISE.md)).

## 5. Evidencias

- `Get-ChildItem` do diretorio do projeto: 0 arquivos `.sql`/PLSQL.
- `classe.uScriptGeneratorTriggers.pas:35-43`; `Classe.DBA.Oracle.pas:40-42` (constraints).
