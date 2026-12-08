---
type: Code Analysis
title: "ANALISE - Api.Base (HTTP/SOAP)"
description: "Cliente THTTPClient: envelope SOAP 1.2 de LoginTecnicoArqBase, parse manual de XML, globais de funcionario e metodos REST nao usados."
tags: [siac-dbmanager, 04-elementos, analise, integracao]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: api
    resource: ../../../Fontes/Api.Base.pas
    title: "Api.Base.pas (193 linhas)"
  - id: login
    resource: ../../../Fontes/uViewlogin.pas
    title: "uViewlogin.pas (217 linhas)"
---

# ANALISE - Api.Base (HTTP/SOAP)

## 1. Contrato observado (CONFIRMADO no cliente)

| Item | Valor |
|---|---|
| URL | `https://host.siacsistemas.com.br/WsSiacSistemas/WebServiceSS.asmx` (`uViewlogin.pas:133`) |
| Metodo | `POST` |
| Content-Type | `application/soap+xml; charset=utf-8` |
| Accept | `application/soap+xml` |
| SOAP | 1.2 (`http://www.w3.org/2003/05/soap-envelope`) |
| Operacao | `LoginTecnicoArqBase` no namespace `http://tempuri.org` |
| Parametros | `<Login>` (texto) + `<Senha>` (cifra SIAC de 90 digitos) |
| Retorno esperado | `<LoginTecnicoArqBaseResult>true/false</...>`, `<FuncionarioId>`, `<Nome>`, `<Ativo>` |
| Autenticacao | Nenhuma (`Api.Authorization := ''`, comentario "SOAP nao usa Bearer Token") |

Envelope montado em `uViewlogin.pas:137-148` (verbatim):

```xml
<?xml version="1.0" encoding="utf-8"?>
<soap12:Envelope xmlns:xsi="..." xmlns:xsd="..." xmlns:soap12="http://www.w3.org/2003/05/soap-envelope">
  <soap12:Body>
    <LoginTecnicoArqBase xmlns="http://tempuri.org">
      <Login>usuario</Login>
      <Senha>000000...</Senha>
    </LoginTecnicoArqBase>
  </soap12:Body>
</soap12:Envelope>
```

## 2. Parse do retorno

Nao ha parser XML: `Api.Base.pas:102-149` usa `Pos` + `Copy` + `Trim(LowerCase(...))`. O resultado do login e **descartado** pelas linhas 151-154 (BUG-002). `FuncionarioId`/`Nome` alimentam `vGbl_FuncionarioId`/`vGbl_FuncionarioNome`, exibidos no topo da tela (`uViewMain.pas:698-702`) e no e-mail de log.

## 3. Metodos REST nao usados

| Metodo | Header | Corpo | Uso |
|---|---|---|---|
| `Get(pChave)` | `authorization: Bearer <token>` | `ParseJSONValue(ContentAsString)` | nenhum |
| `GetFile(pChave)` | idem | `TMemoryStream` | nenhum |
| `Put(pJson, pId)` | `Authorization: Bearer <token>` | JSON | nenhum |

**Classificacao:** CONFIRMADO por varredura de referencias. Indica uma API REST planejada ou reaproveitamento de codigo de outro projeto (HIPOTESE).

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-002 | `<Ativo>` sobrescreve `<LoginTecnicoArqBaseResult>`; ausencia de `<Ativo>` = `'False'` | 105-154 |
| BUG-003 | `FURL` mutado (`FURL := FURL + '/' + pChave`) em 3 metodos | 42, 66, 175 |
| BUG-004 | `vArquivo.Free` comentado | 74 |
| SEG-005 | Sem validacao explicita de TLS/certificado, sem timeout configurado no `Post`, sem protecao contra XML externo | 78-163 |
| TECH-011 | `Api.Free` fora do `try..finally` em `uViewlogin.pas:131-179` -> vazamento em excecao | 179 |
| NAO ACESSIVEL | WSDL real, codigos de falha, politica de bloqueio e contrato de `Ativo` | - |

## 5. Evidencias

- `Api.Base.pas:32-191` (integral).
- `uViewlogin.pas:109-180` (`btn_confirmaLoginClick`).
- `uViewMain.pas:698-702` (exibicao de matricula/nome).
