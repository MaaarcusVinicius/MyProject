---
type: Feature
title: "FUNC-000007 - Desativacao de triggers e constraints"
description: "Desativa todas as triggers do schema e as constraints do owner informado para permitir cargas/exclusoes em massa."
id: FUNC-000007
tags: [siac-dbmanager, 05-funcionalidades, func]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/uViewMain.pas
    title: "btn_deleteTriggersClick (1186-1270)"
  - id: gen
    resource: ../../Fontes/classe.uScriptGeneratorTriggers.pas
    title: "classe.uScriptGeneratorTriggers.pas"
---

# FUNC-000007 - Desativacao de triggers e constraints

## 1. Identificacao

| Campo | Valor |
|---|---|
| Modulo | Administracao Oracle |
| Ponto de entrada | `btn_deleteTriggersClick` (`uViewMain.pas:1186`) - botao "Desativa Objetos" |
| Classe | [DOC-000015](../04-ELEMENTOS/CLASSES/DOC-000015-tscriptgeneratortriggers.md) |
| Regra | [RN-000009](../06-REGRAS-DE-NEGOCIO/RN-000009-desativar-objetos.md) |
| Integracao | [INT-000002](../08-INTEGRACOES/INT-000002-odac-oracle.md) |

## 2. Fluxo

1. `ValidarPermissaoAcao('Botao: Deletar Triggers')` - **um dos 4 unicos pontos com verificacao de permissao**.
2. `TScriptGeneratorTriggers.Create(DmModule.orsConexao)` + `Gerar(Self.eUsuario.Text)`.
3. Preview no `TProgressHelper`.
4. Confirmacao: "DESEJA REALMENTE DESATIVAR OS OBJETOS? **ESTE PROCEDIMENTO E REVERSIVEL**" (`uViewMain.pas:1222`).
5. `OraScriptDeleteTriggers.SQL.Clear` e loop: `SQL.Text := Scripts[i]; Execute`.
6. Mensagem de sucesso "TRIGGER's E CONSTRAINTS FORAM DESATIVADAS".
7. Se `chk_desativarObjetos.Checked`, salva `C:\SiacDBManagerLogs\sqlExport_DesativarTriggers.txt`.

## 3. SQL gerado

```sql
ALTER TRIGGER <OBJECT_NAME> DISABLE ;                       -- USER_OBJECTS, OBJECT_TYPE='TRIGGER'
ALTER TABLE <OWNER>.<TABLE_NAME> DISABLE CONSTRAINT <CONSTRAINT_NAME>;  -- DBA_CONSTRAINTS, OWNER = :vUSER
```

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-037 | `:vUSER` recebe `eUsuario.Text` (texto digitado na UI), sem `UpperCase` nem `USER` do Oracle; se diferente do owner real, nenhuma constraint e desativada | `uViewMain.pas:1204`, `Generator:43` |
| SEG-008 | Desativacao em massa de integridade referencial, sem lista de excecao | `Generator:35-43` |
| NAO IDENTIFICADO | **Nao existe rotina de reativacao (`ENABLE`)** no projeto, embora a mensagem afirme que e reversivel | varredura |
| BUG-038 | Sem transacao | 1235-1242 |
| DERIVADO | Checkbox `chk_desativarObjetos` tem caption "Salvar Script" (nome sugere outra funcao) | DFM |

## 5. Evidencias

- `uViewMain.pas:1186-1270`; `classe.uScriptGeneratorTriggers.pas:27-82`; `unit_empresasDados.pas:164-246` (fluxo legado equivalente).
