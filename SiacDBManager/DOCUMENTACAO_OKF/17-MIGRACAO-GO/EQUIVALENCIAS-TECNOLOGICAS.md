---
type: Reference
title: "EQUIVALENCIAS TECNOLOGICAS DELPHI -> GO (GOLANG)"
description: "Pacotes e bibliotecas Go candidatos para cada dependencia do legado, destacando o driver Pure Go go-ora (modo Direct) e stdlib."
tags: [siac-dbmanager, 17-migracao-go, proposta, golang]
status: draft
generated: { by: opencode-agent/okf-migration, at: 2026-11-24T00:00:00Z }
sources:
  - id: tech
    resource: ../01-VISAO-GERAL/TECNOLOGIAS.md
    title: "Tecnologias identificadas"
---

# EQUIVALENCIAS TECNOLOGICAS DELPHI -> GO (GOLANG)

> **PROPOSTA** (`status: draft`). Bibliotecas Go candidatas a avaliar, com foco em binario unico Windows, zero DLLs externas e simplicidade operacional.

| Delphi / biblioteca | Candidato Go (Golang) | Trade-off | Decisao |
|---|---|---|---|
| VCL + `TForm`/`.dfm` | **Wails** (Go + Webview2), **Fyne** / **Gio** (GUI nativa Go), ou **CLI/TUI** (`spf13/cobra` + `charmbracelet/bubbletea`) | Wails gera binario unico e facilita telas ricas; Bubbletea reduz drasticamente o custo de UI para ferramenta DBA | **D1** |
| ODAC `TOraSession` (`Options.Direct := True`) | **`sijms/go-ora/v2`** (100% Pure Go) + `database/sql` / `jmoiron/sqlx` (ou `godror/godror` via ODPI-C) | **`go-ora/v2` nao usa CGO nem exige Oracle Instant Client**, replicando exatamente o modo `Direct` do ODAC | **D2** |
| `TOraQuery`/`TDataSource`/`TClientDataSet` | `database/sql` (`*sql.Rows`) + `jmoiron/sqlx` + slices de structs (`[]Empresa`, `[]TituloFinanceiro`) | Substitui datasets acoplados a grids por structs tipados | - |
| `TOraScript` | Execucao sequencial de statements via `*sql.Tx` ou `*sql.Conn` com `context.Context` | Corrige BUG-038 (falta de transacao em DML) | - |
| `THTTPClient` + SOAP manual (`Pos`/`Copy`) | `net/http` + `encoding/xml` (stdlib nativa do Go) | Parse XML estruturado (`xml.Unmarshal`) com timeouts configurados; corrige BUG-002 e SEG-005 | - |
| `TIdSMTP` + OpenSSL 1.1 (`libssl-1_1.dll`) | `wneessen/go-mail` ou `net/smtp` + `crypto/tls` (stdlib nativa do Go) | TLS 1.2/1.3 100% nativo em Go, **zero DLLs OpenSSL externas** (corrige SEG-013) | **D3** |
| `TIdHashMessageDigest5` | `crypto/md5` (stdlib, se necessario) / `golang.org/x/crypto/argon2` | Preferir Argon2id para novos hashes | **D4** |
| `SIAC_CriptografarSenha` | `internal/domain/auth.go` (`EncryptLegacyPassword`) | Funcao pura em Go (~25 linhas) para manter compatibilidade com `LoginTecnicoArqBase` | **D4** |
| FastReport `.fr3` (`RelatorioFichaCadastro.fr3`) | `johnfercher/maroto/v2` (PDF) + `qax-os/excelize` (XLSX) ou template HTML->PDF | `.fr3` e proprietario do FastReport; em Go gera-se PDF e XLSX nativamente sem depender do runtime FastReport | - |
| `CreateProcess('cmd.exe /K ...')` | `os/exec.CommandContext(ctx, binPath, args...)` | Passa argumentos como slice (sem `cmd.exe`), evitando injecao de comando (SEG-015) e permitindo cancelamento | - |
| `CreatePipe`/`ReadFile` | `cmd.StdoutPipe()` / `cmd.CombinedOutput()` + `bufio.Scanner` | Substitui 65 linhas de WinAPI por ~10 linhas da stdlib Go com streaming em tempo real | - |
| `TFileOpenDialog`/`TFileSaveDialog` | Dialogo nativo do Wails/Fyne (`sqweek/dialog`) ou flag/seletor TUI | - | **D1** |
| `TProgressHelper` + overlay | Goroutine + `chan ProgressEvent` + `context.Context` (`charmbracelet/bubbles/progress` na TUI ou eventos Wails) | Nao trava a thread de UI (elimina `Application.ProcessMessages`) | - |
| `TStringList`/`TClientDataSet` | `[]string`, `map[string]struct{}` (set), `slices` / `maps` (stdlib) | `map[string]struct{}` com `strings.TrimSpace(strings.ToUpper(s))` elimina duplicatas e espacos (corrige BUG-008) | - |
| `TRegEx` (`System.RegularExpressions`) | `regexp` (stdlib nativa do Go) | Compilado uma vez com `regexp.MustCompile` | - |
| `_Biblioteca`/`VarGlobal`/`TelaAguarde` | `internal/domain/`, `internal/app/state.go` | Elimina dependencia do repositorio Delphi externo | - |
| `ACBrEnterTab` | Nativo do framework de UI escolhido | - | **D1** |
| Logs em `C:\SiacDBManagerLogs` | `log/slog` (stdlib Go 1.21+) + `gopkg.in/natefinch/lumberjack.v2` | Logs estruturados (JSON/texto) em diretorio configuravel (corrige CFG-001..005) | **D8** |
| Config hardcoded | `knadh/koanf` ou `spf13/viper` + variaveis de ambiente | Corrige SEG-001/002 | **D8** |
| Testes inexistentes | `testing` (stdlib), `stretchr/testify`, `DATA-DOG/go-sqlmock`, `net/http/httptest` | Testes rapidos nativos com `go test ./...` | - |

## Destaque arquitetural: por que Go se encaixa neste sistema

1. **Driver Oracle Pure Go (`go-ora/v2`):** replica a maior vantagem do ODAC (`Options.Direct := True`), produzindo um `.exe` verdadeiramente standalone sem precisar instalar ou configurar Oracle Instant Client nas maquinas dos tecnicos.
2. **Stdlib completa para as integracoes do projeto:** `database/sql`, `net/http`, `encoding/xml`, `crypto/tls`, `os/exec`, `regexp`, `log/slog` e `testing` ja vem na biblioteca padrao do Go.
3. **Concorrencia simples para operacoes DBA longas:** `goroutines` + `channels` + `context.Context` resolvem naturalmente o progresso de `TRUNCATE`, `DELETE` em lote e `expdp`/`impdp` sem travar a interface grafica.
