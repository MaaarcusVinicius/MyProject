---
type: Reference
title: "MAPA DE MIGRACAO DELPHI -> GO (GOLANG)"
description: "Proposta de traducao das 28 unidades Delphi para pacotes Go no layout padrao (cmd/, internal/), preservando responsabilidades e eliminando o God Form."
tags: [siac-dbmanager, 17-migracao-go, proposta, golang]
status: draft
generated: { by: opencode-agent/okf-migration, at: 2026-11-24T00:00:00Z }
sources:
  - id: fontes
    resource: ../../Fontes/
    title: "28 unidades .pas"
---

# MAPA DE MIGRACAO DELPHI -> GO (GOLANG)

> **PROPOSTA** (`status: draft`). Nao descreve comportamento do legado.

## 1. Estrutura de modulo Go sugerida

```text
siac-dbmanager/
├── go.mod
├── go.sum
├── cmd/
│   └── siac-dbmanager/
│       └── main.go            # bootstrap explicito (substitui SiacDBManager.dpr)
├── internal/
│   ├── domain/                # regras puras, structs, geradores de SQL, whitelist, cifra legada
│   │   ├── empresa.go
│   │   ├── cleanup.go
│   │   ├── finance.go
│   │   ├── scripts.go
│   │   ├── validation.go
│   │   └── auth.go
│   ├── db/                    # Oracle (database/sql + go-ora/v2 Pure Go)
│   │   ├── session.go
│   │   ├── query.go
│   │   ├── admin.go
│   │   ├── empresa_repo.go
│   │   └── finance_repo.go
│   ├── infra/                 # integracoes externas (SOAP, CLI expdp/impdp, SMTP, TNS, relatorio)
│   │   ├── soap_auth.go
│   │   ├── oracle_cli.go
│   │   ├── tnsnames.go
│   │   ├── notify_smtp.go
│   │   └── report.go
│   ├── app/                   # casos de uso e estado da sessao (AppState)
│   │   ├── state.go
│   │   └── usecases.go
│   └── ui/                    # Wails / Fyne / Gio OU CLI+TUI Bubbletea (decisao D1)
└── test/                      # testes de integracao e fixtures
```

## 2. Traducao unidade Delphi -> pacote Go

| Unidade Delphi | Pacote / arquivo Go proposto | Observacao |
|---|---|---|
| `uViewMain.pas` (3.070 linhas) | `internal/app/` + `internal/ui/` | **dividir**: estado em `internal/app/state.go`, eventos na camada `internal/ui/`, regras para `internal/domain/` |
| `uViewlogin.pas` | `internal/domain/auth.go` + `internal/ui/login.go` | lista de usuarios sai do binario (D7) |
| `Api.Base.pas` | `internal/infra/soap_auth.go` | `net/http` + `encoding/xml` nativos do Go (substitui parse manual por `Pos`/`Copy`) |
| `uDataModule.pas` | `internal/db/session.go` | `*sql.DB` com driver `go-ora/v2` (Pure Go, modo Direct sem Instant Client) |
| `classe.BancoDados.pas` | `internal/db/query.go` | builder SQL com binds nomeados/posicionais e `*sql.Tx` explicito (corrige BUG-030) |
| `Classe.funcoes.pas` | `internal/domain/validation.go`, `internal/domain/auth.go` | separar cifra legada SIAC, validacao regex/CNPJ e utilitarios |
| `Classe.AtualizaComponentesTela.pas` | `internal/app/state.go` | estado explicito (`AppState`) substitui as globais `vGbl_*` |
| `Classe.ConsultaEmpresa.pas` | `internal/domain/empresa.go` + `internal/db/empresa_repo.go` | retornar `struct Empresa`, nao preencher `TEdit`/`TMaskEdit` |
| `Classe.DBA.Oracle.pas` | `internal/db/admin.go` | queries de dicionario (`V$`, `DBA_*`) e avaliacao dos 10 parametros criticos separadas da UI |
| `Classe.LimparMovimento.pas` | `internal/domain/cleanup.go` | whitelist normalizada (`map[string]struct{}`) + contagem segura |
| `Classe.MovimentoFinanceiro.pas` | `internal/domain/finance.go` + `internal/db/finance_repo.go` | transacoes `*sql.Tx` reais, sem DDL (`TRUNCATE`) dentro de transacao |
| `Classe.EmailLogs.pas` | `internal/infra/notify_smtp.go` | `wneessen/go-mail` ou `net/smtp` + `crypto/tls` nativo; segredos em config; opt-in (D3) |
| `Classe.OracleExp.pas` / `Classe.OracleImp.pas` | **um unico** `internal/infra/oracle_cli.go` + `tnsnames.go` | elimina ~210 linhas duplicadas (BUG-036) |
| `Classe.ProgressHelper.pas` / `uViewProgressBar.pas` | `internal/app/progress.go` + `internal/ui/` | `chan ProgressEvent` + `context.Context` em vez de form modal global |
| 3 `uScriptGenerator*` + 2 `Manager*` | `internal/domain/scripts.go` | **um gerador** parametrizado, com validacao de identificadores e binds (corrige SEG-011 e duplicacoes) |
| `uViewOracleEXP/IMP.pas` | `internal/ui/backup.go` | `os/exec.CommandContext` sem shell (corrige SEG-015) |
| `uViewMensagens.pas` | `internal/ui/dialog.go` | confirmacao tipada com escopo explicito |
| `unit_RelCadastros.pas` | `internal/infra/report.go` | gerador de relatorio PDF/XLSX em Go (`maroto`/`gofpdf` + `excelize`) |
| `Principal.pas`, `unit_empresasDados.pas`, `unit_containerLogin.pas` | **nao migrar** (D6) | legado nao instanciado (BUG-028) |
| `SiacDBManager.dpr` | `cmd/siac-dbmanager/main.go` | bootstrap explicito com injecao de dependencias |

## 3. Estado global -> `AppState` em Go

| Delphi (`uViewMain.pas:554-565`) | Go proposto (`internal/app/state.go`) |
|---|---|
| `vGbl_Empresa_id`, `vGbl_RazaoSocial` | `State.SelectedEmpresa *domain.EmpresaResumo` |
| `vGbl_UserLogin`, `vGbl_FuncionarioId/Nome` | `State.Identity *domain.Identity` |
| `vGbl_UsuarioAutorizado`, `vGbl_FListaUsuarios` | `domain.Authorizer` (`interface`) |
| `FConsultaBD`, `ViewMain`, `DmModule` | structs injetados no `App`, protegidos por `sync.RWMutex` quando acessados por goroutines |
| `DmModule.orsConexao` | `*sql.DB` (`go-ora/v2`) gerenciado por `db.SessionManager` |

## 4. O que **nao** deve ser portado

- `TRUNCATE` dentro de transacao (BUG-032);
- concatenacao de SQL/comando shell (SEG-010/011/015);
- credenciais hardcoded no codigo (SEG-001/002);
- `cmd.exe /K` com janela permanente;
- handlers de teste e codigo comentado (TECH-019/020/025);
- `SIAC_CriptografarSenha` como mecanismo de autenticacao novo (manter apenas para compatibilidade com o SOAP legado conforme D4).

## 5. Vinculo com o legado

Cada pacote Go novo deve referenciar o `DOC-`/`FUNC-`/`RN-` correspondente nos comentarios de pacote, mantendo a rastreabilidade deste bundle. Ver [13-MATRIZ-DE-RASTREABILIDADE](../13-MATRIZ-DE-RASTREABILIDADE/index.md).
