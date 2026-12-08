---
type: Reference
title: "RISCOS E DECISOES DA MIGRACAO GO (GOLANG)"
description: "Riscos tecnicos da migracao para Go, sua origem no legado e a decisao correspondente (D1-D8)."
tags: [siac-dbmanager, 17-migracao-go, proposta, golang]
status: draft
generated: { by: opencode-agent/okf-migration, at: 2026-11-24T00:00:00Z }
sources:
  - id: bundle
    resource: ../
    title: "Bundle de documentacao"
---

# RISCOS E DECISOES DA MIGRACAO GO (GOLANG)

> **PROPOSTA** (`status: draft`).

## 1. Matriz de riscos

| # | Risco | Origem no legado | Impacto | Mitigacao em Go |
|---:|---|---|---|---|
| R1 | Compatibilidade do driver Oracle com a versao real do banco | `INT-000002` | Medio (reduzido em Go) | Usar `sijms/go-ora/v2` (Pure Go, modo Direct sem Instant Client) e validar na Fase 0; manter `godror` (ODPI-C) como fallback (D2) |
| R2 | Schema real desconhecido (~140 tabelas na whitelist, FKs, triggers) | B1, `RN-000002` | **Critico**: `TRUNCATE`/`DELETE` podem violar integridade | Obter DDL antes da Fase 2; whitelist revisada com o time |
| R3 | Compatibilidade de autenticacao com o SOAP legado | `RN-000011`, `SEG-006` | Alto | D4: manter `EncryptLegacyPassword` apenas para o SOAP legado; evoluir para servico de identidade |
| R4 | Replicar acidentalmente os 46 BUG | `BUGS-IDENTIFICADOS` | Alto | D5 explicito por item; table-driven tests em Go (32 cenarios) |
| R5 | Escopo da GUI (~420 componentes, 8 abas) | `FORM-000001` | Alto em custo | D1: avaliar **Wails** (produtividade alta em UI) ou **CLI/TUI Bubbletea** na primeira entrega |
| R6 | Operacoes destrutivas sem transacao/no meio de falha | BUG-038, BUG-032 | **Critico** (perda de dados) | Transacoes `*sql.Tx` explicitas, dry-run por padrao, backup obrigatorio |
| R7 | Segredos e dados sensiveis | SEG-001/002/012 | **Critico** | Variaveis de ambiente/config segura, `log/slog` local, notificacao opt-in (D3/D8) |
| R8 | Dependencia de ferramentas Oracle no PATH e `tnsnames.ora` | `INT-000003/006` | Medio | `exec.CommandContext` sem shell; validar presenca e versao na inicializacao |
| R9 | Formato `.fr3` proprietario do FastReport | `INT-000005` | Medio | D1/relatorio: gerar PDF/XLSX nativamente em Go (`maroto` + `excelize`) |
| R10 | Divergencia de versao/nomenclatura (`SiacCleanBase`) | TECH-002, CFG-008 | Baixo | Definir modulo (`go.mod`) e versao injetada via `-ldflags "-X main.version=..."` |
| R11 | Codigo legado nao instanciado (`Principal`/`unit_empresasDados`) | BUG-028 | Baixo | D6: nao migrar, ou migrar apenas se houver uso real confirmado |
| R12 | Ausencia de testes no legado | `14-TESTES` | Alto | TDD desde a Fase 1 (`internal/domain` puro + `go-sqlmock` + `httptest`) |

## 2. Decisoes D1-D8 (resumo para Go)

| # | Decisao | Recomendacao em Go (PROPOSTA) | Riscos relacionados |
|---:|---|---|---|
| D1 | GUI ou CLI/TUI | **Wails** (se precisar de GUI desktop moderna) ou **Cobra + Bubbletea** (se puder ser TUI/CLI) | R5, R9 |
| D2 | Driver Oracle | **`sijms/go-ora/v2`** (100% Pure Go, sem Instant Client, equivalente ao ODAC Direct) | R1, R8 |
| D3 | E-mail de log | Desligado por padrao; auditoria local obrigatoria via `log/slog`; `crypto/tls` nativo sem DLLs | R7 |
| D4 | Cifra da senha | Argon2id para novos fluxos; `EncryptLegacyPassword` apenas para o SOAP legado | R3 |
| D5 | Bugs | **Corrigir** todos os SEG e BUG criticos (especialmente BUG-002, 006, 008, 012, 032, 038, 040); documentar desvios | R4 |
| D6 | Telas legadas | Nao migrar `Principal` e `unit_empresasDados` | R11 |
| D7 | Permissoes | Interface `Authorizer` centralizada; identidade via servico, nao lista hardcoded no binario | R3, R4 |
| D8 | Logs/config | Diretorio configuravel (`koanf`/`viper`) + `log/slog`; zero caminho absoluto `C:\` | R7 |

## 3. Criterio de "migracao concluida" (PROPOSTA)

1. 18/18 FUNC disponiveis (ou desvio aprovado por D5/D6).
2. 32 cenarios de aceitacao passando em `go test ./...`.
3. Nenhum segredo no codigo e nenhuma senha em log.
4. Nenhuma concatenacao de SQL/comando shell com entrada do usuario.
5. Toda operacao destrutiva com confirmacao de escopo + dry-run + transacao `*sql.Tx`.
6. Binario `.exe` unico gerado sem dependencia de `libssl-1_1.dll`, `libcrypto-1_1.dll` ou Oracle Client (para SQL).
7. Documentacao deste bundle atualizada com as decisoes tomadas.

## 4. Vinculo

- Decisoes completas: [15-PENDENCIAS-E-LACUNAS/PENDENCIAS-ANALISE.md](../15-PENDENCIAS-E-LACUNAS/PENDENCIAS-ANALISE.md).
- Achados: [BUGS-IDENTIFICADOS](../15-PENDENCIAS-E-LACUNAS/BUGS-IDENTIFICADOS.md), [RELATORIO-SEGURANCA](../16-AUDITORIA/RELATORIO-SEGURANCA.md).
- Fases: [PLANO-FASES](PLANO-FASES.md).
