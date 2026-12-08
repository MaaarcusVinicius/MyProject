---
type: Business Rule
title: "RN-000010 - Criacao de usuario Oracle"
description: "Nome validado por regex, convertido para maiusculas e substituido em script DDL embutido no DFM que concede DBA e ~40 roles."
id: RN-000010
tags: [siac-dbmanager, 06-regras-de-negocio, rn, seguranca]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/uViewMain.pas
    title: "ExecutarScriptCriarUsuario (2979-3024)"
  - id: dfm
    resource: ../../Fontes/uViewMain.dfm
    title: "OraScriptCriarUsuario.SQL.Strings (13696)"
---

# RN-000010 - Criacao de usuario Oracle

## 1. Validacao do nome

`ValidarCaracterString(UserName)` = `TRegEx.IsMatch(S, '^[A-Za-z][A-Za-z0-9_$#]*$')` (`Classe.funcoes.pas:240-244`):
- primeira caractere obrigatoriamente letra;
- demais: letras, digitos, `_`, `$`, `#`;
- sem limite de tamanho explicitado (**NAO IDENTIFICADO** o limite do Oracle da versao alvo);
- em seguida `UpperCase`.

## 2. Script (verbatim parcial)

```sql
create user :vUsuario
  default tablespace DADOS
  temporary tablespace TEMPO
  profile DEFAULT;
grant adm_parallel_execute_task to :vUsuario;
grant aq_administrator_role to :vUsuario;
grant connect to :vUsuario;
grant dba to :vUsuario;
grant datapump_exp_full_database to :vUsuario;
grant datapump_imp_full_database to :vUsuario;
grant exp_full_database to :vUsuario;
grant imp_full_database to :vUsuario;
grant resource to :vUsuario;
... (~40 grants)
```

O bloco esta duplicado no DFM (`OraScriptCriarUsuario` e `OraScriptCriarUsuarioOriginal`), e o original e restaurado apos a execucao (`uViewMain.pas:3022`).

## 3. Fluxo

`InicioTelaAguarde` -> substituicao por `StringReplace(..., ':vUsuario', UserName, [rfReplaceAll, rfIgnoreCase])` -> `TOraScript.Execute` -> restaura original -> `edt_novoUsuario.Clear` -> `FConsultaBD.CarregarUsuarios(...)`.

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| **SEG-009** | `grant dba` + ~40 roles para qualquer usuario criado pela tela | DFM 13696+ |
| SEG-016 | Substituicao textual em DDL sem quoting de identificador | 3005 |
| BUG-041 | `FConsultaBD` usado sem garantia de instanciacao | 1015 |
| CFG-009 | Nenhuma clausula `IDENTIFIED BY` no `CREATE USER` | DFM |
| TECH-016 | Falha apenas `ShowMessage`; DDL ja commitou | 3013-3016 |

## 5. Evidencias

- `uViewMain.pas:989-1021, 2979-3024`; `uViewMain.dfm:13696, 24539`; `Classe.funcoes.pas:240-244`.
