---
type: Reference
title: "PLANO DE FASES DA MIGRACAO GO (GOLANG)"
description: "Seis fases propostas para a migracao para Go com criterios de aceite verificaveis, dependentes das decisoes D1-D8."
tags: [siac-dbmanager, 17-migracao-go, proposta, golang]
status: draft
generated: { by: opencode-agent/okf-migration, at: 2026-11-24T00:00:00Z }
sources:
  - id: bundle
    resource: ../
    title: "Bundle de documentacao"
---

# PLANO DE FASES DA MIGRACAO GO (GOLANG)

> **PROPOSTA** (`status: draft`). Todas as fases dependem de D1-D8 e dos bloqueadores B1-B4.

## Fase 0 - Fechamento de premissas e PoC de conexao

| Item | Criterio de aceite |
|---|---|
| Decisoes D1-D8 | registradas por escrito |
| PoC `go-ora/v2` | binario Go conectando em banco Oracle de homologacao sem Oracle Instant Client (modo Direct) |
| Dump de schema (B1) | `USER_TAB_COLUMNS`, `USER_CONSTRAINTS`, `USER_SOURCE` versionados |
| WSDL (B2) | contrato de `LoginTecnicoArqBase` obtido |
| Homologacao (B3/B4) | base de testes restauravel + capturas das 12 telas |

## Fase 1 - Dominio puro (`internal/domain`), sem banco

| Entrega | Criterio de aceite |
|---|---|
| `EmpresaID` (CNPJ validado com digito verificador, normalizacao com/sem mascara) | testes unitarios com `go test` (corrige BUG-040) |
| Whitelist de tabelas protegidas normalizada e versionada | 0 espacos a direita, 0 duplicatas, lookup O(1) em `map[string]struct{}` (corrige BUG-008) |
| Gerador de scripts parametrizado | validacao de identificadores + binds onde aplicavel (corrige SEG-011) |
| Validadores (`regexp`, `OnlyDigits`, `ValidateOracleIdentifier`) | 100% dos casos de `Classe.funcoes` cobertos por table-driven tests |
| `EncryptLegacyPassword` (compatibilidade SIAC) | reproduz exatamente a cifra de 90 digitos (`RN-000011`) |
| Politica de autorizacao (`Authorizer` interface) | nenhuma acao destrutiva executa sem `Authorize(user, action)` (corrige SEG-004) |

## Fase 2 - Camada de dados (`internal/db`)

| Entrega | Criterio de aceite |
|---|---|
| `SessionManager` com `go-ora/v2` e `database/sql` | conexao configuravel, timeouts via `context.Context`, erros detalhados (corrige TECH-016) |
| Repositorios de `EMPRESAS`, `CADASTROS`, `FINANCEIRO`, `CREDITOS` | testes com `go-sqlmock` e integracao em homologacao |
| Transacoes explicitas (`*sql.Tx`) | `TRUNCATE` separado de transacao DML; rollback verificavel (corrige BUG-032 e BUG-046) |
| Consultas de dicionario (`USER_TABLES`, `DBA_*`, `V$*`) e 10 parametros criticos | mesma informacao do painel DBA + `ALTER SYSTEM KILL/DISCONNECT` executando ambos os comandos (corrige BUG-006) |

## Fase 3 - Casos de uso (`internal/app`)

Ordem recomendada: conexao -> empresas -> login/permissoes -> consultas DBA -> **financeiro** -> **limpeza** -> **scripts de empresa (troca CNPJ, exclusao, transferencia)** -> backup -> relatorio -> notificacao.

Criterio de aceite por caso de uso: os 32 cenarios de [14-TESTES-E-QUALIDADE](../14-TESTES-E-QUALIDADE/TESTES-E-QUALIDADE.md) passando com `go test ./...`, com as correcoes de D5 aplicadas.

## Fase 4 - Infraestrutura (`internal/infra`)

| Entrega | Criterio de aceite |
|---|---|
| `oracle_cli.go` (`exp`/`imp`/`expdp`/`impdp`) | `exec.CommandContext` sem shell; nenhuma senha em log/preview (corrige SEG-002/015 e BUG-023/034/036) |
| `soap_auth.go` | `encoding/xml` + `net/http`; `<LoginTecnicoArqBaseResult>` respeitado (corrige BUG-002) |
| `notify_smtp.go` | `crypto/tls` nativo (zero DLLs OpenSSL); segredos externos; dados de ambiente **opt-in** (D3, corrige SEG-001/012/013) |
| `report.go` | geracao nativa de PDF/XLSX ou falha graciosa (corrige CFG-007) |
| `observability` | `log/slog` local obrigatorio antes de qualquer notificacao externa |

## Fase 5 - Interface (`internal/ui`) e aceitacao final

| Entrega | Criterio de aceite |
|---|---|
| UI/CLI conforme D1 (Wails, Fyne ou Bubbletea) | fluxos navegaveis; confirmacoes com escopo explicito e progresso via channel |
| Empacotamento Windows | `go build` gerando binario `.exe` unico, sem DLLs OpenSSL nem Instant Client, sem caminho `C:\` fixo |
| Auditoria final | 0 achados P0/P1 de `RELATORIO-SEGURANCA` replicados |
| Paridade funcional | 18/18 FUNC cobertas, com desvios de D5/D6 documentados |

## Ordem de dependencia

```mermaid
flowchart LR
  F0[Fase 0 premissas + PoC go-ora] --> F1[internal/domain puro]
  F1 --> F2[internal/db]
  F2 --> F3[internal/app casos de uso]
  F1 --> F4[internal/infra]
  F3 --> F5[internal/ui e aceitacao]
  F4 --> F5
```
