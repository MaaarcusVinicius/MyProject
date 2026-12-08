---
type: Integration
title: "INT-000004 - SMTP KingHost (Indy + STARTTLS)"
description: "Envio de e-mail HTML de log via smtp.kinghost.net:587 com TLS explicito e credenciais hardcoded."
id: INT-000004
tags: [siac-dbmanager, 08-integracoes, int, seguranca]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/Classe.EmailLogs.pas
    title: "Classe.EmailLogs.pas (53-64, 237-424)"
  - id: dll
    resource: ../../Dll Email/README.txt
    title: "Origem das DLLs OpenSSL"
---

# INT-000004 - SMTP KingHost (Indy + STARTTLS)

## 1. Configuracao (verbatim, `Classe.EmailLogs.pas:53-64`)

| Campo | Valor |
|---|---|
| Host | `smtp.kinghost.net` |
| Porta | `587` |
| Usuario | `cliente@siacsistemas.com.br` |
| Senha | `Siac@123` (**SEG-001**, hardcoded) |
| From | `cliente@siacsistemas.com.br` (nome `SIAC Sistemas - Log Automatico`) |
| To | `suporte@gruposiac.com.br;implantacao@gruposiac.com.br;ti@gruposiac.com.br` |
| TLS | `utUseExplicitTLS` (STARTTLS), `sslvTLSv1_2`, `sslmClient` |
| Autenticacao | `satDefault` |
| Timeouts | `ConnectTimeout`/`ReadTimeout` = 15.000 ms |
| Bibliotecas | `TIdSMTP`, `TIdMessage`, `TIdSSLIOHandlerSocketOpenSSL`, `IdSSLOpenSSL` |
| DLLs | `libssl-1_1.dll`, `libcrypto-1_1.dll` (OpenSSL 1.1) |

## 2. Mensagem

`ContentType = 'text/html'`, `CharSet = 'utf-8'`, assunto `[Siac DBManager] <acao> executada em dd/mm/yyyy hh:nn`. Corpo HTML com CSS embutido (`.header`, `.body`, `.highlight`, `.footer`) e 5 blocos de informacao (execucao, funcionario, empresa, maquina, Oracle).

## 3. Diagnostico

- `SMTPStatus` grava `Email_Debug.txt` (OutputDebugString + arquivo).
- Falhas: `MessageDlg('Falha ao enviar e-mail: ...')` + `Email_Erro.txt` no diretorio do EXE.
- **Nao ha registro local da operacao**: se o SMTP falhar, a auditoria da acao destrutiva se perde (apenas o erro).

## 4. Achados

| ID | Achado |
|---|---|
| SEG-001 | Senha hardcoded no codigo-fonte |
| SEG-012 | Envia IP local, `USERNAME`, `COMPUTERNAME`, `%OS%`, usuario/servidor Oracle para 3 destinatarios externos |
| SEG-013 | DLLs OpenSSL 1.1 obtidas de dll-files.com (`Dll Email\README.txt`), sem controle de origem/versao |
| BUG-025 | Implementacao v1 de `EnviarLog` inteira comentada (~150 linhas) |
| CFG-010 | Destinatario de debug `maaarcus.vinicius@gmail.com` comentado na linha 62 |
| NAO ACESSIVEL | Servidor SMTP real, politica de TLS, entrega |

## 5. Evidencias

- `Classe.EmailLogs.pas:53-64, 69-81, 237-424, 430-452`; `Dll Email\README.txt`; `Fontes\Win32\Debug\libssl-1_1.dll`, `libcrypto-1_1.dll`.
