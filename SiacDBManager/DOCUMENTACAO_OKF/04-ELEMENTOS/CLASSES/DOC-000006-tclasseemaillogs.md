---
type: Integration
title: "DOC-000006 - TClasseEmailLogs"
description: "Envia e-mail HTML de auditoria via SMTP KingHost (Indy/STARTTLS) com dados do funcionario, empresa, maquina e Oracle."
id: DOC-000006
tags: [siac-dbmanager, 04-elementos, doc, seguranca]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/Classe.EmailLogs.pas
    title: "Classe.EmailLogs.pas (456 linhas)"
---

# DOC-000006 - TClasseEmailLogs

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TClasseEmailLogs = class` |
| Unidade | `Classe.EmailLogs` |
| Arquivo | `Fontes\Classe.EmailLogs.pas` |
| Declaracao | linhas 12-30 |
| Campos | `FSMTPHost`, `FSMTPPort`, `FUserName`, `FPassword`, `FFrom`, `FTo`, `FUseTLS` |
| Instancia | `Email: TClasseEmailLogs` criada no `FormCreate` de `uViewMain.pas:611`, liberada em `:618` |

## 2. Finalidade

Registrar por e-mail cada operacao destrutiva executada (`EnviarLogOperacao`) e permitir um e-mail de teste manual (`btn_enviarEmailClick`). O corpo HTML inclui **informacoes de ambiente** coletadas em runtime.

## 3. Membros

| Metodo | Decl./Impl. | Comportamento |
|---|---|---|
| `Create` / `Destroy` | 25 / 39, 26 / 45 | Apenas `ConfigurarParametrosPadrao` |
| `ConfigurarParametrosPadrao` (privado) | 22 / 53 | **Hardcoded**: host `smtp.kinghost.net`, porta 587, usuario/remetente `cliente@siacsistemas.com.br`, senha `Siac@123`, destinatarios `suporte@;implantacao@;ti@gruposiac.com.br`, TLS `True` |
| `SMTPStatus` (privado) | 23 / 69 | `OutputDebugString` + `Email_Debug.txt` no diretorio do EXE |
| `EnviarLog(Assunto, Corpo)` | 28 / 237 | "Versao 2.0": monta HTML com CSS, `TIdSMTP` + `TIdSSLIOHandlerSocketOpenSSL` (TLSv1_2, `utUseExplicitTLS`), timeouts 15 s; em erro escreve `Email_Erro.txt` |
| `EnviarLogOperacao(NomeAcao)` | 29 / 430 | Assunto `[Siac DBManager] <acao> executada em dd/mm/yyyy hh:nn`; corpo padrao com nome da acao em vermelho; chama `EnviarLog` |

## 4. Dados coletados para o corpo (linhas 254-353)

| Grupo | Dados |
|---|---|
| Execucao | data/hora |
| Funcionario | `vGbl_FuncionarioId`, `vGbl_FuncionarioNome` (do login SOAP) |
| Empresa | `vGbl_Empresa_id`, `vGbl_RazaoSocial` |
| Maquina | `USERNAME`, `COMPUTERNAME`, `GStack.LocalAddress`, `%OS%` |
| Oracle | `DmModule.orsConexao.Username`, `.Server` |

## 5. Pontos de disparo (CONFIRMADO)

`uViewMain.pas:1098` (Deleta Empresa), `:1181` (Exclusao de Creditos), `:1352` (Exclusao de titulos), `:1383` (Limpeza da Base), `:1761` (Troca Empresa), `:1949` (Alteracao de Titulos), `:1319` (e-mail de teste manual via `btn_enviarEmailClick`).

## 6. Achados

| ID | Achado | Linha |
|---|---|---|
| SEG-001 | Senha SMTP hardcoded `Siac@123` e credenciais fixas | 56-61 |
| SEG-012 | Envio de IP/usuario/computador/schema Oracle para 3 destinatarios externos fixos | 345-352 |
| SEG-013 | Dependencia de OpenSSL 1.1 obtida de dll-files.com | `Dll Email\README.txt` |
| BUG-025 | Versao 1 de `EnviarLog` inteira comentada (linhas 86-235, ~150 linhas de codigo morto) | 86-235 |
| TECH-015 | Caminhos de log relativos ao EXE (`Email_Debug.txt`, `Email_Erro.txt`) | 75, 413 |

## 7. Evidencias

- `Classe.EmailLogs.pas:53-64` (config), `:69-81` (status), `:237-424` (envio v2), `:430-452` (operacao).
- `uViewMain.pas:611,618,1098,1181,1313-1326,1352,1383,1761,1949`.
