---
type: Dependency Reference
title: "PROVIDERS ORACLE - SIAC DBMANAGER"
description: "Comparacao entre as duas formas de acesso ao Oracle (ODAC Direct e CLI exp/imp) e implicacoes para a migracao Go (Golang)."
tags: [siac-dbmanager, 11-dependencias, oracle]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: dm
    resource: ../../Fontes/uDataModule.pas
    title: "TOraSession Direct"
  - id: cli
    resource: ../../Fontes/Classe.OracleExp.pas
    title: "CLI Oracle"
---

# PROVIDERS ORACLE - SIAC DBMANAGER

> Diferente do acervo SiacAtendimento (dois providers Oracle concorrentes), aqui ha **uma biblioteca de acesso** (ODAC/Devart) e **uma segunda via de execucao** (ferramentas de linha de comando). Este documento compara as duas.

## 1. Comparacao

| Aspecto | ODAC `TOraSession` (Direct) | CLI `exp`/`imp`/`expdp`/`impdp` |
|---|---|---|
| Uso | todo SQL/DML/DDL do aplicativo | apenas exportacao/importacao de dump |
| Implementacao | componentes Devart ligados ao processo | `CreateProcess('cmd.exe /C|/K ...')` |
| Conexao | `Options.Direct := True` (protocolo Oracle propriedario da Devart) | `userid=usuario/senha@alias` (TNS) |
| Dependencia | pacotes `odac290`/`dac290` | Oracle Client completo no PATH + `tnsnames.ora` |
| Retorno | datasets, `RowsAffected`, excecoes Delphi | stdout (modo oculto) ou **nenhum** (modo visivel) |
| Transacao | `StartTransaction`/`Commit`/`Rollback` | controlada pelo proprio utilitario (`commit=no` no IMP) |
| Seguranca | senha em memoria da UI | senha em texto claro na linha de comando e em logs |
| Codigo | `classe.BancoDados.pas`, `uDataModule.pas` | `Classe.OracleExp.pas`, `Classe.OracleImp.pas` |

## 2. Observacoes

- `TOraTransaction` (`ortConexao`) esta declarado no DataModule mas **nunca usado**: as transacoes usam metodos da propria `TOraSession` (`classe.BancoDados.pas:215-240`).
- `FireDACOracleDriver` esta entre os pacotes do `.dproj`, mas nenhum componente FireDAC e instanciado (TECH-009).
- O modo `Direct` e o motivo pelo qual o aplicativo consegue executar SQL sem `tnsnames.ora`, mas as telas de backup ainda exigem TNS (INT-000006).

## 3. Implicacoes para Go / Golang (PROPOSTA)

| Necessidade | Opcao em Go | Trade-off |
|---|---|---|
| SQL/DML/DDL | **`sijms/go-ora/v2`** (Pure Go) + `database/sql` / `sqlx` (ou `godror` via ODPI-C) | **`go-ora/v2` e 100% Pure Go (sem CGO e sem Oracle Instant Client)**, equivalente direto ao `Options.Direct := True` da Devart |
| Dump | `os/exec.CommandContext` chamando `expdp`/`impdp` **sem shell**, com argumentos separados | elimina injecao de `cmd.exe` (SEG-015), mas mantem dependencia do utilitario CLI da Oracle |
| TNS | `TNS_ADMIN`/`ORACLE_HOME` ou DSN `go-ora` (`oracle://user:pass@host:port/service`) | `go-ora` conecta por `host:port/service` direto ou le `tnsnames.ora` |
| Transacoes | `*sql.Tx` (`db.BeginTx(ctx, nil)`, `Commit()`, `Rollback()`) | permite corrigir BUG-032 (DDL fora de transacao) e BUG-038 |

Decisao **D2** em [STATUS-ANALISE](../STATUS-ANALISE.md) e [17-MIGRACAO-GO/RISCOS-E-DECISOES.md](../17-MIGRACAO-GO/RISCOS-E-DECISOES.md).

## 4. Evidencias

- `uDataModule.pas:36-54`; `classe.BancoDados.pas:215-240`; `Classe.OracleExp.pas:74-138, 191-224`; `Classe.OracleImp.pas:80-144, 387-423`; `.dproj` (`DCC_UsePackage`).
