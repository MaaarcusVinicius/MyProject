---
type: Feature
title: "FUNC-000010 - Criacao de usuario Oracle"
description: "Executa o script CREATE USER embutido no DFM, substituindo :vUsuario pelo nome validado e concedendo DBA e ~40 roles."
id: FUNC-000010
tags: [siac-dbmanager, 05-funcionalidades, func, seguranca]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/uViewMain.pas
    title: "btn_criarUsuarioClick / ExecutarScriptCriarUsuario"
  - id: dfm
    resource: ../../Fontes/uViewMain.dfm
    title: "OraScriptCriarUsuario.SQL.Strings (linha 13696)"
---

# FUNC-000010 - Criacao de usuario Oracle

## 1. Identificacao

| Campo | Valor |
|---|---|
| Modulo | Administracao Oracle |
| Ponto de entrada | `btn_criarUsuarioClick` (`uViewMain.pas:989`) ou Enter em `edt_novoUsuario` (`:2959`) |
| Regra | [RN-000010](../06-REGRAS-DE-NEGOCIO/RN-000010-criar-usuario.md) |
| Componentes | `OraScriptCriarUsuario`, `OraScriptCriarUsuarioOriginal` (copia de seguranca do script) |

## 2. Fluxo

1. Se `edt_novoUsuario.Text = ''` -> modal "Para criar um novo usuario e obrigatorio informar o nome!" + `SetFocus`.
2. `InicioTelaAguarde()` -> `ExecutarScriptCriarUsuario()` -> `FimTelaAguarde()`.
3. `ExecutarScriptCriarUsuario` (`:2979-3024`):
   - `UserName := Trim(edt_novoUsuario.Text)`;
   - valida com `ValidarCaracterString` (`^[A-Za-z][A-Za-z0-9_$#]*$`), senao `ShowMessage` + `Exit`;
   - `UpperCase`;
   - `ScriptTxt := StringReplace(OraScriptCriarUsuario.SQL.Text, ':vUsuario', UserName, [rfReplaceAll, rfIgnoreCase])`;
   - `OraScriptCriarUsuario.SQL.Text := ScriptTxt; OraScriptCriarUsuario.Execute`;
   - restaura o original a partir de `OraScriptCriarUsuarioOriginal.SQL.Text` (`:3022`).
4. Limpa o campo, recarrega `FConsultaBD.CarregarUsuarios(DBGrid_CarregarUsuarios)`, devolve o foco.

## 3. Script embutido no DFM (verbatim parcial, `uViewMain.dfm:13696`)

```sql
create user :vUsuario
  default tablespace DADOS
  temporary tablespace TEMPO
  profile DEFAULT;
grant adm_parallel_execute_task to :vUsuario;
grant dba to :vUsuario;
grant datapump_exp_full_database to :vUsuario;
grant datapump_imp_full_database to :vUsuario;
... (~40 grants)
```

O mesmo bloco aparece **duplicado** no DFM (linhas 13696 e 24539) - `OraScriptCriarUsuario` e `OraScriptCriarUsuarioOriginal`.

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| **SEG-009** | O script concede `DBA` e dezenas de roles administrativas a qualquer usuario criado pela tela | DFM 13696+ |
| SEG-016 | Substituicao de texto (`:vUsuario`) em DDL sem quoting/escaping; a regex permite `$` e `#`, caracteres validos em identificadores Oracle mas que ampliam a superficie | 3005 |
| BUG-041 | `FConsultaBD.CarregarUsuarios` e chamado em `:1015` sem garantir que `FConsultaBD` foi criado (depende de ter clicado em "Oracle DBA" antes) | 1015 |
| TECH-016 | Excecao do `Execute` apenas `ShowMessage`, sem rollback (DDL ja faz commit implicito) | 3013-3016 |
| CFG-009 | Nenhuma senha e definida no `CREATE USER` (usuario sem senha / autenticacao externa) - **NAO ACESSIVEL** confirmar comportamento real | DFM |

## 5. Evidencias

- `uViewMain.pas:989-1021`, `:2979-3024`; `uViewMain.dfm:13696` e `:24539`.
- `Classe.funcoes.pas:240-244` (regex).
