---
type: Index
title: "INTEGRACOES-INDEX - SIAC DBMANAGER"
description: "Seis integracoes confirmadas, contratos observados no cliente e limitacoes por falta de execucao/WSDL."
tags: [siac-dbmanager, 08-integracoes]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fontes
    resource: ../../Fontes/
    title: "Codigo-fonte analisado"
---

# INTEGRACOES-INDEX - SIAC DBMANAGER

| ID | Integracao | Protocolo | Biblioteca | Contrato | Classificacao |
|---|---|---|---|---|---|
| 000001 | `WebServiceSS.asmx` | HTTPS + SOAP 1.2 | `System.Net.HttpClient` | envelope `LoginTecnicoArqBase` | CONFIRMADO no cliente / WSDL NAO ACESSIVEL |
| 000002 | Oracle | ODAC Direct (`TOraSession`) | Devart `odac290` | SQL/DDL dinamico | CONFIRMADO / schema NAO ACESSIVEL |
| 000003 | CLI Oracle | `cmd.exe /C` e `/K` | WinAPI `CreateProcess` | linhas `exp`/`imp`/`expdp`/`impdp` | CONFIRMADO |
| 000004 | SMTP | STARTTLS :587 | Indy + OpenSSL 1.1 | e-mail HTML | CONFIRMADO (credencial hardcoded) |
| 000005 | FastReport | arquivo `.fr3` | `frx29` | `RelatorioFichaCadastro.fr3` | CONFIRMADO / arquivo AUSENTE |
| 000006 | TNS | arquivo / dicionario | `tnsnames.ora`, `DBA_DIRECTORIES` | pares `ALIAS | HOST` | CONFIRMADO |

## Observacoes

- **Nao existe** integracao REST propria: `TApi.Get/GetFile/Put` ([DOC-000001](../04-ELEMENTOS/CLASSES/DOC-000001-tapi.md)) estao implementados mas nao sao chamados.
- **Nao existe** barramento, fila, webhook ou API de terceiros alem do SOAP de login e do SMTP.
- **FireDAC** aparece em `uses` de 4 unidades, mas nenhum componente FireDAC e usado: nao e uma integracao efetiva (TECH-009).
- **ACBr** e usado apenas para `TACBrEnterTab` (navegacao por Enter), nao para documentos fiscais.
- Contratos externos (WSDL, schema real, servidor SMTP) nao foram consultados: 4 bloqueadores em [STATUS-ANALISE](../STATUS-ANALISE.md).

## Riscos transversais

| Risco | Integracoes afetadas |
|---|---|
| Segredo em texto claro (senha Oracle / SMTP) | 000002, 000003, 000004 |
| Injecao por concatenacao | 000002 (SQL), 000003 (cmd) |
| Dependencia de ferramentas instaladas no PATH | 000003, 000006 |
| Dependencia de arquivos relativos ao EXE (`Arquivos\icones`, `Relatorios\`) | 000005 |
| Exposicao de dados de ambiente | 000004 |
