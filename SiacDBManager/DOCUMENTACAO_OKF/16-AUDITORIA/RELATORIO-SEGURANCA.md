---
type: Security Report
title: "RELATORIO DE SEGURANCA - SIAC DBMANAGER"
description: "17 achados SEG confirmados por leitura estatica, com matriz de risco e prioridade de correcao na migracao Go (Golang)."
tags: [siac-dbmanager, 16-auditoria, seguranca]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fontes
    resource: ../../Fontes/
    title: "28 unidades .pas + .dproj + .dfm"
---

# RELATORIO DE SEGURANCA - SIAC DBMANAGER

## 1. Achados (17, CONFIRMADO por codigo)

| ID | Achado | Evidencia | Risco |
|---|---|---|---|
| SEG-001 | Senha SMTP `Siac@123` e credenciais hardcoded | `Classe.EmailLogs.pas:56-61` | **CRITICO** |
| SEG-002 | Senha Oracle em texto claro em comandos `exp`/`imp`, preview e logs `_SIAC.log` | `uViewOracleEXP.pas:673`, `uViewOracleIMP.pas:595`, `Classe.OracleExp.pas` | **CRITICO** |
| SEG-003 | Lista de 9 usuarios autorizados hardcoded no cliente | `uViewlogin.pas:81-90` | ALTO |
| SEG-004 | Autorizacao protege apenas 4 pontos; 14 acoes destrutivas sem verificacao | `uViewMain.pas:3026-3068` | **CRITICO** |
| SEG-005 | Login SOAP sem token/validacao explicita de TLS/timeout; resultado ignorado | `Api.Base.pas:78-163` | ALTO |
| SEG-006 | `SIAC_CriptografarSenha` e cifra deterministica reversivel, sem salt | `Classe.funcoes.pas:322-357` | ALTO |
| SEG-007 | `Criptografia` XOR com chave (cifra fraca, sem uso) | `Classe.funcoes.pas:37-53` | BAIXO |
| SEG-008 | `DROP USER CASCADE`, `KILL SESSION`, desativacao em massa de constraints sem restricao | `Classe.DBA.Oracle.pas:445-467`, `uScriptGeneratorTriggers.pas` | **CRITICO** |
| SEG-009 | `CREATE USER` concede `DBA` + ~40 roles a partir da tela | `uViewMain.dfm:13696` | **CRITICO** |
| SEG-010 | `TRUNCATE TABLE %s` por concatenacao de nome vindo de `USER_TABLES`/dataset | `Classe.LimparMovimento.pas:339` | ALTO |
| SEG-011 | `EMPRESA_ID`/CNPJ concatenados como literais em UPDATE/DELETE gerados | 3 geradores + 2 managers | ALTO |
| SEG-012 | E-mail envia IP, `USERNAME`, `COMPUTERNAME`, `%OS%`, usuario/servidor Oracle a 3 destinatarios externos | `Classe.EmailLogs.pas:345-352` | MEDIO |
| SEG-013 | OpenSSL 1.1 de dll-files.com, sem controle de origem/versao | `Dll Email\README.txt`, `Win32\Debug\*.dll` | ALTO |
| SEG-014 | `fnc_proximo_codigo` aceita `Tabela`/`Campo` arbitrarios (SQL injection), alem do AV | `Classe.funcoes.pas:199` | BAIXO (inacessivel) |
| SEG-015 | `cmd.exe /K` com concatenacao de entrada do usuario (schema/tabelas/alias) | `Classe.OracleExp.pas:204`, `Classe.OracleImp.pas:401` | **CRITICO** |
| SEG-016 | Substituicao textual `:vUsuario` em DDL sem quoting de identificador | `uViewMain.pas:3005` | ALTO |
| SEG-017 | `TRUNCATE` de creditos sem filtro afeta todas as empresas e a confirmacao nao informa o escopo | `Classe.MovimentoFinanceiro.pas:584-604` | ALTO |

## 2. Matriz de risco x esforco de correcao (PROPOSTA)

| Prioridade | Achados | Correcao sugerida em Go (Golang) |
|---|---|---|
| P0 (antes de qualquer release) | SEG-001, 002, 004, 008, 009, 015 | segredos em cofre/variaveis de ambiente; autorizacao centralizada por acao (`Authorizer`); `exec.CommandContext` sem shell e com argumentos separados; DDL minimo com grants explicitos |
| P1 | SEG-003, 005, 006, 010, 011, 013, 016, 017 | identity provider; `crypto/tls` nativo do Go + timeouts (zero DLLs OpenSSL); Argon2id; SQL com binds; whitelist de identificadores; quoting de identificadores; confirmacao com escopo explicito |
| P2 | SEG-007, 012, 014 | remover codigo morto; auditoria local via `log/slog` e notificacao opt-in; remover funcao inutil |

## 3. Observacao metodologica

Nenhuma exploração foi executada (sem base, sem servico, sem execucao do `.exe`). Os achados sao **estaticos**: indicam superficie de risco, nao vulnerabilidade explorada comprovada. A gravidade e atribuida pelo impacto potencial das operacoes (todas destrutivas sobre banco de clientes).

## 4. Decisoes relacionadas

D3 (e-mail), D4 (cifra), D5 (corrigir bugs), D7 (permissoes) em [15-PENDENCIAS-E-LACUNAS/PENDENCIAS-ANALISE.md](../15-PENDENCIAS-E-LACUNAS/PENDENCIAS-ANALISE.md).
