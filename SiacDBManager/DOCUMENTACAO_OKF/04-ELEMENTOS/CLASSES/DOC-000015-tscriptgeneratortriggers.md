---
type: Controller
title: "DOC-000015 - TScriptGeneratorTriggers"
description: "Gera ALTER TRIGGER ... DISABLE e ALTER TABLE ... DISABLE CONSTRAINT para todos os objetos do owner."
id: DOC-000015
tags: [siac-dbmanager, 04-elementos, doc, dba]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/classe.uScriptGeneratorTriggers.pas
    title: "classe.uScriptGeneratorTriggers.pas (85 linhas)"
---

# DOC-000015 - TScriptGeneratorTriggers

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TScriptGeneratorTriggers = class` |
| Unidade | `classe.uScriptGeneratorTriggers` |
| Arquivo | `Fontes\classe.uScriptGeneratorTriggers.pas` |
| Declaracao | linhas 10-21 |
| Usada por | `uViewMain.pas:1188, 1197` e `unit_empresasDados.pas:166, 173` |

## 2. Finalidade

Desativar **todas** as triggers do schema corrente e **todas** as constraints do owner informado, como preparacao para operacoes de carga/exclusao em massa. A tela avisa que "ESTE PROCEDIMENTO E REVERSIVEL" (mensagem em `uViewMain.pas:1222`), mas **nao ha rotina de reativacao** no projeto (NAO IDENTIFICADO).

## 3. Membros

| Metodo | Decl./Impl. | Comportamento |
|---|---|---|
| `Create(AConnection)` | 15 / 27 | Cria query/script e define SQL (35-43) |
| `Destroy` | 16 / 46 | Libera objetos |
| `Gerar(AUsuario)` | 18 / 53 | Bind `:vUSER` = usuario Oracle logado (`Self.eUsuario.Text`), abre query, copia scripts |
| `GetScripts` | 19 / 71 | Retorna `SQL.Text` |
| `Executar` | 20 / 76 | `TOraScript.Execute` |

## 4. SQL (linhas 35-43)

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

> **Achado (CONFIRMADO):** o primeiro bloco usa `USER_OBJECTS` (sem filtro de owner explicito), o segundo usa `DBA_CONSTRAINTS` com `:vUSER` vindo do **campo de usuario da tela de conexao**, nao de `USER` do Oracle. Se o campo estiver em minusculas ou for um alias, `CC.OWNER` (maiusculas) nao casa e nenhuma constraint e desativada. Registrado como BUG-037.

## 5. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-037 | Filtro de owner depende de texto digitado na UI, sem `UpperCase`/`USER` | 43, `uViewMain.pas:1204` |
| SEG-008 | Desativa constraints em massa, sem lista de excecao nem reativacao | 35-43 |
| NAO IDENTIFICADO | Rotina para `ENABLE` (reativar) nao existe no projeto | varredura |
| DERIVADO | `unit_empresasDados.pas` usa `Principal.frmPrincipal.eUsuario.Text` (form legado nao instanciado) | 180 |

## 6. Evidencias

- `classe.uScriptGeneratorTriggers.pas:27-43` (SQL), `:53-69` (Gerar), `:76-82` (Executar).
- `uViewMain.pas:1186-1270` - fluxo com confirmacao, progresso, execucao linha a linha e salvamento opcional.
