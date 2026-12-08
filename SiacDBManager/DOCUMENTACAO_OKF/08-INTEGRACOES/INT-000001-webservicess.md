---
type: Integration
title: "INT-000001 - WebServiceSS.asmx (LoginTecnicoArqBase)"
description: "Autenticacao do tecnico via SOAP 1.2 em https://host.siacsistemas.com.br/WsSiacSistemas/WebServiceSS.asmx."
id: INT-000001
tags: [siac-dbmanager, 08-integracoes, int, soap]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: login
    resource: ../../Fontes/uViewlogin.pas
    title: "Montagem do envelope (109-180)"
  - id: api
    resource: ../../Fontes/Api.Base.pas
    title: "TApi.Post (78-163)"
---

# INT-000001 - WebServiceSS.asmx (LoginTecnicoArqBase)

## 1. Contrato observado

| Campo | Valor |
|---|---|
| Endpoint | `https://host.siacsistemas.com.br/WsSiacSistemas/WebServiceSS.asmx` |
| Transporte | HTTPS (sem configuracao explicita de TLS no cliente) |
| SOAP | 1.2 (`http://www.w3.org/2003/05/soap-envelope`) |
| Content-Type | `application/soap+xml; charset=utf-8` |
| Accept | `application/soap+xml` |
| Namespace da operacao | `http://tempuri.org` |
| Operacao | `LoginTecnicoArqBase` |
| Entrada | `<Login>string</Login>`, `<Senha>90 digitos</Senha>` |
| Saida (inferida) | `<LoginTecnicoArqBaseResult>`, `<FuncionarioId>`, `<Nome>`, `<Ativo>` |
| Autenticacao | Nenhuma (`Api.Authorization := ''`) |
| Timeout | Nao configurado no `Post` |
| Cliente | `THTTPClient` (`System.Net.HttpClient`) |

## 2. Envelope (verbatim, `uViewlogin.pas:137-148`)

```xml
<?xml version="1.0" encoding="utf-8"?>
<soap12:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
 xmlns:xsd="http://www.w3.org/2001/XMLSchema"
 xmlns:soap12="http://www.w3.org/2003/05/soap-envelope">
 <soap12:Body>
  <LoginTecnicoArqBase xmlns="http://tempuri.org">
   <Login>...</Login>
   <Senha>...</Senha>
  </LoginTecnicoArqBase>
 </soap12:Body>
</soap12:Envelope>
```

## 3. Processamento da resposta

Parse manual por `Pos`/`Copy` (sem parser XML): `Api.Base.pas:102-149`. O `FuncionarioId`/`Nome` alimentam globais; `<Ativo>` decide o `Boolean` final (BUG-002).

## 4. Achados

| ID | Achado |
|---|---|
| BUG-002 | Resultado do login sobrescrito por `<Ativo>` |
| SEG-005 | Sem token, sem validacao explicita de certificado, sem timeout |
| SEG-006 | Senha cifrada por algoritmo deterministico reversivel |
| NAO ACESSIVEL | WSDL, codigos de erro, politica de bloqueio, contrato completo de `Ativo` |
| DERIVADO | O mesmo web service (`WebServiceSS`) aparece no acervo SiacAtendimento com 52 operacoes; aqui apenas 1 e usada |

## 5. Evidencias

- `uViewlogin.pas:128-151`; `Api.Base.pas:78-163`.
