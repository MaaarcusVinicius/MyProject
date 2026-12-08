---
type: Integration
title: "DOC-000001 - TApi"
description: "Cliente HTTP/SOAP baseado em THTTPClient: POST do envelope LoginTecnicoArqBase, GET/GETFILE/PUT JSON com Bearer."
id: DOC-000001
tags: [siac-dbmanager, 04-elementos, doc, integracao]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/Api.Base.pas
    title: "Api.Base.pas (193 linhas)"
---

# DOC-000001 - TApi

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TApi = class(TComponent)` |
| Unidade | `Api.Base` |
| Arquivo | `Fontes\Api.Base.pas` |
| Declaracao | linhas 10-21 |
| Implementacao | linhas 32-191 |
| Usada por | `uViewlogin.pas:111,131-151` (login) |
| Dependencias | `System.JSON`, `System.Net.HttpClient`, `System.Net.URLClient`, `uViewMain` (globais) |

## 2. Finalidade

Centralizar chamadas HTTP da aplicacao. Na pratica, **apenas `Post` e utilizado** (login SOAP 1.2); `Get`, `GetFile`, `Put` e a propriedade `Authorization` nao tem chamada identificada no projeto (codigo preparado para uma API REST nao usada). **Classificacao:** CONFIRMADO (varredura de referencias).

## 3. Membros

| Membro | Assinatura | Linha | Comportamento |
|---|---|---|---|
| `FURL` | `string` (privado) | 12 | URL base; **mutada** pelos metodos (`FURL := FURL + '/' + pChave`) |
| `FAuthorization` | `string` (privado) | 13 | token Bearer (nao usado no login: `Api.Authorization := ''`) |
| `Get` | `function Get(pChave: string): TJSonValue` | 16 / 32 | `GET` com header `authorization: Bearer ...`; `ParseJSONValue` |
| `GetFile` | `function GetFile(pChave: string): TMemoryStream` | 17 / 53 | `GET` para stream; `vArquivo.Free` **comentado** (linha 74) |
| `Post` | `function Post(const pChave: string): Boolean` | 15 / 78 | `POST` SOAP (`application/soap+xml`), parse manual de XML |
| `Put` | `function Put(const pJson, pId: string): TJSonValue` | 18 / 167 | `PUT` JSON com Bearer |
| `URL` | property | 19 | read/write `FURL` |
| `Authorization` | property | 20 | read/write `FAuthorization` |

## 4. Logica de `Post` (linhas 78-163)

1. `ContentType := 'application/soap+xml; charset=utf-8'`; `Accept := 'application/soap+xml'`.
2. Envia `pChave` (envelope XML montado em `uViewlogin.pas:137-148`) via `TStringStream` UTF-8.
3. Extrai por `Pos`/`Copy`: `<LoginTecnicoArqBaseResult>` (`true`/`false`), `<FuncionarioId>`, `<Nome>`, `<Ativo>`.
4. Grava `vGbl_FuncionarioId` e `vGbl_FuncionarioNome` (linhas 137-139).
5. **Sobrescreve** `Result`: se `UpperCase(FuncionarioAtivo) = 'FALSE'` -> `False`, senao `True` (linhas 151-154). O valor de `LoginTecnicoArqBaseResult` e descartado.

## 5. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-002 | Resultado do login ignorado; `<Ativo>` ausente => `'False'` => nega login | 105-154 |
| BUG-003 | `FURL` acumula sufixos a cada chamada (`Get`/`GetFile`/`Put`) | 42, 66, 175 |
| BUG-004 | `GetFile` nao libera `TMemoryStream` (linha comentada) | 74 |
| SEG-005 | Sem validacao de certificado/TLS alem do padrao do `THTTPClient`; sem token no SOAP | 93-98 |
| TECH-009 | `Get`/`GetFile`/`Put` sao codigo morto no projeto | 32-76, 167-191 |

## 6. Evidencias

- `Api.Base.pas:10-21` (declaracao), `:32-51` (`Get`), `:53-76` (`GetFile`), `:78-163` (`Post`), `:167-191` (`Put`).
- `uViewlogin.pas:133` - URL `https://host.siacsistemas.com.br/WsSiacSistemas/WebServiceSS.asmx`.
