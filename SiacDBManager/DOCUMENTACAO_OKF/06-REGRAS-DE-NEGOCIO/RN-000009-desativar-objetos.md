---
type: Business Rule
title: "RN-000009 - Desativacao de triggers e constraints"
description: "Gera ALTER TRIGGER DISABLE para USER_OBJECTS e ALTER TABLE DISABLE CONSTRAINT para DBA_CONSTRAINTS do owner informado."
id: RN-000009
tags: [siac-dbmanager, 06-regras-de-negocio, rn, dba]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: gen
    resource: ../../Fontes/classe.uScriptGeneratorTriggers.pas
    title: "SQL (35-43)"
  - id: src
    resource: ../../Fontes/uViewMain.pas
    title: "btn_deleteTriggersClick (1186-1270)"
---

# RN-000009 - Desativacao de triggers e constraints

## 1. Definicao

```sql
SELECT 'ALTER TRIGGER ' || OBJECT_NAME || ' DISABLE ;' AS SCRIPT
  FROM USER_OBJECTS C
 WHERE C.OBJECT_TYPE = 'TRIGGER'
UNION ALL
SELECT 'ALTER TABLE ' || OWNER || '.' || CC.TABLE_NAME ||
       ' DISABLE CONSTRAINT ' || CONSTRAINT_NAME || ';' AS SCRIPT
  FROM DBA_CONSTRAINTS CC
 WHERE CC.OWNER = :vUSER
```

`Gerar(AUsuario)` usa `AUsuario` = `eUsuario.Text` da tela principal (`uViewMain.pas:1204`) ou `Principal.frmPrincipal.eUsuario.Text` na tela legada (`unit_empresasDados.pas:180`).

## 2. Execucao

Cada script e executado isoladamente por `OraScriptDeleteTriggers.Execute` (`:1235-1242`), sem transacao. A confirmacao afirma "ESTE PROCEDIMENTO E REVERSIVEL" (`:1222`), mas **nao existe comando `ENABLE` no projeto**.

## 3. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-037 | Filtro `:vUSER` depende de texto digitado na UI (case-sensitive no Oracle); se nao for exatamente o `OWNER`, nenhuma constraint e desativada - falha silenciosa | `Generator:43`, `uViewMain.pas:1204` |
| SEG-008 | Desativa **todas** as constraints do owner (PK/FK/unique/check), sem excecoes | `Generator:40-43` |
| NAO IDENTIFICADO | Rotina de reativacao | varredura |
| BUG-038 | Sem transacao | `uViewMain.pas:1235-1242` |
| DERIVADO | `USER_OBJECTS` lista triggers do schema corrente, enquanto `DBA_CONSTRAINTS` pode incluir outros owners se `:vUSER` for alterado | - |

## 4. Evidencias

- `classe.uScriptGeneratorTriggers.pas:27-82`; `uViewMain.pas:1186-1270`; `unit_empresasDados.pas:164-246`.
