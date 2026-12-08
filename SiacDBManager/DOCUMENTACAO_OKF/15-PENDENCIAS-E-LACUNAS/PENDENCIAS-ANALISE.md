---
type: Defect Register
title: "PENDENCIAS DE ANALISE E DECISOES D1-D8"
description: "Decisoes em aberto para a migracao Go (Golang), hipoteses a verificar e ordem recomendada de trabalho."
tags: [siac-dbmanager, 15-pendencias]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: status
    resource: ../STATUS-ANALISE.md
    title: "Status da analise"
---

# PENDENCIAS DE ANALISE E DECISOES D1-D8

## 1. Decisoes em aberto (solicitante)

| # | Decisao | Por que importa | Onde |
|---:|---|---|---|
| **D1** | GUI Go: **Wails** / **Fyne** / **Gio** ou **CLI + TUI (Cobra + Bubbletea)**? | O legado e VCL com ~420 componentes; definir a camada visual e a maior decisao de escopo | `17-MIGRACAO-GO` |
| **D2** | Driver Oracle: **`sijms/go-ora/v2`** (100% Pure Go, modo Direct) ou `godror` (ODPI-C)? | `go-ora/v2` replica o `Options.Direct := True` do ODAC sem exigir Oracle Instant Client | `INT-000002`, `PROVIDERS-ORACLE` |
| **D3** | Manter e-mail de log com dados da maquina? | SEG-012; hoje e a unica auditoria | `FUNC-000017`, `SEG-012` |
| **D4** | Manter `SIAC_CriptografarSenha` ou adotar Argon2/bcrypt? | Compatibilidade com o SOAP legado vs seguranca | `RN-000011`, `SEG-006` |
| **D5** | Replicar os 46 BUG ou corrigi-los? | Define a semantica da reimplementacao | `BUGS-IDENTIFICADOS` |
| **D6** | Telas legadas `Principal`/`unit_empresasDados` entram no escopo? | Nunca instanciadas (BUG-028) | `FORM-000009/000010` |
| **D7** | Politica de permissoes (lista de 9 usuarios) | SEG-003/004: hoje protege so menus | `RN-000012` |
| **D8** | Destino dos logs/scripts (`C:\SiacDBManagerLogs`) | CFG-001..005: portabilidade zero | `10-CONFIGURACOES` |

## 2. Hipoteses a verificar (nao sao fatos)

| # | Hipoteses | Verificacao necessaria |
|---:|---|---|
| 1 | `STATUS='A'` = titulo em aberto | dicionario de dados do ERP |
| 2 | Geradores legados estao realmente mortos | confirmar com o time se alguma instalacao usa `SiacCleanBase.exe` antigo |
| 3 | `SET CAMPO = ''` grava NULL no Oracle | teste em homologacao (B1/B3) |
| 4 | `FINANCEIRO_FLUXO` nao tem FK que impeça a ordem de DELETE | `USER_CONSTRAINTS` |
| 5 | O usuario Oracle usado em producao tem `DBA` | `USER_ROLE_PRIVS` |

## 3. Trabalho de analise **nao** pendente

As 8 fases de mapeamento estao concluidas: 28/28 `.pas`, 11/11 `.dfm`, 18 FUNC, 16 RN, 13 DAD, 6 INT, 12 FORM, 4 matrizes. Nao falta **leitura de codigo**; faltam apenas os 4 bloqueadores B1-B4 e as decisoes D1-D8.

## 4. Proximos passos recomendados (PROPOSTA)

1. Responder D1-D8.
2. Obter o dump de schema (B1) e o WSDL (B2).
3. Executar o legado em homologacao (B3) e capturar telas (B4).
4. Fechar o [17-MIGRACAO-GO/PLANO-FASES.md](../17-MIGRACAO-GO/PLANO-FASES.md) com criterios de aceite.
5. Iniciar implementacao Go pelos pacotes puros (`internal/domain/`), com testes (`14-TESTES-E-QUALIDADE`).

> Nenhum lote novo de analise estatica foi deixado "em andamento".
