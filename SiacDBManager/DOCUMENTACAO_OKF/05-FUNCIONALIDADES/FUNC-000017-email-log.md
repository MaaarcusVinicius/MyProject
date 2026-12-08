---
type: Feature
title: "FUNC-000017 - E-mail de log de operacoes"
description: "Registra cada operacao destrutiva por e-mail HTML (SMTP KingHost) com dados do funcionario, empresa, maquina e Oracle; ha tambem envio de teste manual."
id: FUNC-000017
tags: [siac-dbmanager, 05-funcionalidades, func, seguranca]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: cls
    resource: ../../Fontes/Classe.EmailLogs.pas
    title: "Classe.EmailLogs.pas"
  - id: src
    resource: ../../Fontes/uViewMain.pas
    title: "Pontos de disparo"
---

# FUNC-000017 - E-mail de log de operacoes

## 1. Identificacao

| Campo | Valor |
|---|---|
| Modulo | Relatorios e auditoria (transversal) |
| Classe | [DOC-000006](../04-ELEMENTOS/CLASSES/DOC-000006-tclasseemaillogs.md) |
| Integracao | [INT-000004](../08-INTEGRACOES/INT-000004-smtp.md) |
| Regra | [RN-000016](../06-REGRAS-DE-NEGOCIO/RN-000016-parametros-e-logs.md) |
| Instancia | `Email` criada em `uViewMain.FormCreate` (`:611`), liberada em `FormDestroy` (`:618`) |

## 2. Disparos automaticos (`EnviarLogOperacao`)

| # | Ponto | Assunto |
|---:|---|---|
| 1 | `:1098` (apos exclusao de empresa) | `Deleta Empresa` |
| 2 | `:1181` (apos exclusao de creditos) | `Exclusao de Creditos Financeiros` |
| 3 | `:1352` (apos exclusao de titulos) | `Exclusao de titulos Financeiro` |
| 4 | `:1383` (apos limpeza) | `Limpeza da Base de Dados` |
| 5 | `:1761` (apos troca de CNPJ) | `Troca Empresa, CNPJ Original: <id>` |
| 6 | `:1949` (apos alteracao de titulos) | `Alteracao de Titulos Financeiro` |

Assunto: `[Siac DBManager] <acao> executada em dd/mm/yyyy hh:nn`. Corpo: "A rotina <acao> foi executada com sucesso" + HTML com dados de execucao, funcionario, empresa, maquina e Oracle.

## 3. Disparo manual

`btn_enviarEmailClick` (`:1313-1326`) cria **outra** `TClasseEmailLogs` e chama `EnviarLog('Siac DBManager - SIAC Sistemas', 'Este e um e-mail de teste automatico...')`. Botao com caption "Enviar E-mail Teste" no DFM.

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| SEG-001 | Senha SMTP hardcoded `Siac@123` | `Classe.EmailLogs.pas:59` |
| SEG-012 | Dados de ambiente enviados a 3 destinatarios externos | `:345-352` |
| SEG-013 | OpenSSL 1.1 de fonte externa (dll-files.com) | `Dll Email\README.txt` |
| BUG-025 | `EnviarLog` v1 inteiro comentado (~150 linhas) | `:86-235` |
| DERIVADO | **Nao ha log local equivalente**: se o SMTP falhar, a operacao ja foi executada e o registro se perde (apenas `Email_Erro.txt` com a mensagem) | `:409-416` |
| DERIVADO | Mensagens dizem "executada com sucesso" mesmo quando o loop de `TRUNCATE` capturou erros internos (`FUNC-000013`) | `Classe.LimparMovimento.pas:344-347` |
| SEG-004 | Botao de teste sem verificacao de permissao | `:1313` |

## 5. Evidencias

- `Classe.EmailLogs.pas:53-64, 237-452`.
- `uViewMain.pas:611, 618, 1098, 1181, 1313-1326, 1352, 1383, 1761, 1949`.
