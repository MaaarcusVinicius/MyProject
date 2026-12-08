---
type: Code Analysis
title: "ANALISE - Geradores de script (3 unidades)"
description: "Padrao comum dos 3 ScriptGenerators: SQL sobre COLS/USER_TABLES, parametro concatenado e TOraScript; diferencas e duplicacoes."
tags: [siac-dbmanager, 04-elementos, analise, sql]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: g1
    resource: ../../../Fontes/classe.uScriptGeneratorDeleteEmpresas.pas
    title: "Gerador de DELETE (95 linhas)"
  - id: g2
    resource: ../../../Fontes/classe.uScriptGeneratorTriggers.pas
    title: "Gerador de DDL (85 linhas)"
  - id: g3
    resource: ../../../Fontes/classe.uScriptGeneratorTrocaEmpresas.pas
    title: "Gerador de UPDATE (121 linhas)"
---

# ANALISE - Geradores de script

## 1. Estrutura comum (CONFIRMADO)

As tres unidades implementam a **mesma forma**:

| Elemento | `uScriptGeneratorDeleteEmpresas` | `uScriptGeneratorTriggers` | `uScriptGeneratorTrocaEmpresas` |
|---|---|---|---|
| Campos | `qry_deletandoEmpresas`, `OraScriptDeletandoEmpresa` | `qry_DeleteTriggers`, `OraScriptDeleteTriggers` | `qry_TrocaEmpresa`, `OraScriptTrocaEmpresa` |
| `Create(AConnection)` | 27 | 27 | 34 |
| SQL definido no construtor | 35-53 | 35-43 | 43-65 |
| `Gerar(...)` | 63 (bind `pEMPRESA_ID`) | 53 (bind `vUSER`) | 76 (binds `pEMPRESA_ID`/`vEMPRESA_ID`) |
| `GetScripts` | 81 | 71 | 107 |
| `Executar` | 86 | 76 | 112 |
| Dicionario consultado | `COLS`, `USER_TABLES` | `USER_OBJECTS`, `DBA_CONSTRAINTS` | `COLS`, `USER_TABLES` |
| Saida | texto `DELETE`/`UPDATE`/`ALTER` para `TOraScript` | idem | idem + `SaveToFile` |

O `Gerar` sempre: limpa `OraScript.SQL`, fecha query, atribui parametro **se** `Params.FindParam <> nil`, abre query, e copia `FieldByName('SCRIPT').AsString` linha a linha.

## 2. SQL gerado (comparacao)

| Gerador | Comando | Colunas alvo | Exclusoes |
|---|---|---|---|
| DeleteEmpresas | `DELETE FROM <tab> WHERE <col> = <id>;` | `EMPRESA_ID`, `SIAC_EMPRESA_ID` | `CADASTROS`, `EMPRESAS`, `PROMOCOES`, `%PARAMETRO%` (bloco separado) |
| Triggers | `ALTER TRIGGER <nome> DISABLE;` e `ALTER TABLE <owner>.<tab> DISABLE CONSTRAINT <nome>;` | - | nenhuma |
| TrocaEmpresa | `UPDATE <tab> SET <col> = <novo> WHERE <col> = <antigo>;` | `EMPRESA_ID`, `SIAC_EMPRESA_ID`, `EMPRESA_ALTERACAO` | `EMPRESAS`, `PROMOCOES`, `%PARAMETRO%` (bloco separado) |

## 3. O padrao de risco (SEG-011)

O valor do parametro e **concatenado dentro da string SQL** pelo proprio `SELECT` do dicionario:

```sql
SELECT 'DELETE FROM ' || C.TABLE_NAME || ' WHERE ' || C.COLUMN_NAME ||
       ' = ' || :pEMPRESA_ID || ';' AS SCRIPT
```

O bind protege apenas a **geracao**, nao a **execucao**: o `TOraScript` executa `DELETE FROM TABELA WHERE COL = 12345678000190;` com literal. As telas passam o valor entre aspas (`'''' + id + ''''`), o que transforma o CNPJ em literal de texto - mas sem escaping. Um CNPJ com aspas ou ponto-e-virgula permitiria injecao.

## 4. Duplicacao (TECH-003 / DERIVADO)

| Par | Ocorrencia |
|---|---|
| `uScriptGeneratorDeleteEmpresas` vs `TManagerDeleteEmpresa` | SQL quase identico (diferenca: `FUNCIONARIOS` na exclusao do manager) |
| `uScriptGeneratorTrocaEmpresas` vs `TManagerTrocaEmpresa` | SQL **identico** (23 linhas), apenas muda o caminho do `.txt` |
| `uScriptGeneratorTriggers` | Unico, usado pelas duas telas (principal e legada) |

## 5. Achados

| ID | Achado | Onde |
|---|---|---|
| BUG-013 | `if Params.FindParam(...) then` sem `begin/end`: a 2a atribuicao fica fora da guarda | `uScriptGeneratorTrocaEmpresas.pas:84-88`, `ManagerTrocaEmpresas.pas:86-88` |
| BUG-014 | Caminhos de saida divergentes (`C:\sqlExportObjetos.txt` vs `C:\SiacDBManagerLogs\...`) | ver DOC-000009 / DOC-000016 |
| BUG-037 | `DBA_CONSTRAINTS.OWNER = :vUSER` usa texto da UI | `uScriptGeneratorTriggers.pas:43` |
| SEG-008/011 | DDL/DML em massa sem transacao e sem bind no comando final | os 3 |

## 6. Evidencias

- Leitura integral das 3 unidades (95 + 85 + 121 linhas).
- `unit_empresasDados.pas:76-78` - `uses` dos 3 geradores.
- `uViewMain.pas:574` - `uses` de `classe.uScriptGeneratorTriggers`.
