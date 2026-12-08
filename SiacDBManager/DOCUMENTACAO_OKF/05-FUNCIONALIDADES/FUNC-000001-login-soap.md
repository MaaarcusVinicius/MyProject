---
type: Feature
title: "FUNC-000001 - Login tecnico via SOAP"
description: "Autentica o tecnico no WebServiceSS.asmx com usuario e senha cifrada pelo algoritmo SIAC; guarda matricula/nome em globais."
id: FUNC-000001
tags: [siac-dbmanager, 05-funcionalidades, func]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/uViewlogin.pas
    title: "uViewlogin.pas"
  - id: api
    resource: ../../Fontes/Api.Base.pas
    title: "Api.Base.pas"
---

# FUNC-000001 - Login tecnico via SOAP

## 1. Identificacao

| Campo | Valor |
|---|---|
| Modulo | Autenticacao |
| Ponto de entrada | `SiacDBManager.dpr:37` -> `Tform_login.ShowModal` -> `btn_confirmaLoginClick` (`uViewlogin.pas:109`) |
| Regra | [RN-000011](../06-REGRAS-DE-NEGOCIO/RN-000011-login-siac.md) |
| Tela | [FORM-000002](../09-INTERFACES-VISUAIS/FORMULARIOS/FORM-000002-uviewlogin.md) |
| Integracao | [INT-000001](../08-INTEGRACOES/INT-000001-webservicess.md) |

## 2. Entrada de dados

| Campo | Controle | Transformacao |
|---|---|---|
| Usuario | `edt_userName` | `Trim` |
| Senha | `edt_userSenha` | `SIAC_CriptografarSenha` -> 90 digitos (`Classe.funcoes.pas:322-357`) |

## 3. Pre-condicoes

- Ambos os campos nao vazios (`uViewlogin.pas:117-125`).
- Conectividade de rede para `host.siacsistemas.com.br` (**NAO ACESSIVEL** nesta analise).

## 4. Fluxo

```mermaid
sequenceDiagram
    participant U as Tecnico
    participant L as Tform_login
    participant F as Classe.funcoes
    participant A as TApi
    participant W as WebServiceSS.asmx
    U->>L: usuario + senha
    L->>F: SIAC_CriptografarSenha(senha)
    F-->>L: 90 digitos
    L->>A: URL + Authorization='' + Post(XML SOAP 1.2)
    A->>W: POST LoginTecnicoArqBase
    W-->>A: XML (Result, FuncionarioId, Nome, Ativo)
    A->>A: Pos/Copy + LowerCase
    A->>A: grava vGbl_FuncionarioId / vGbl_FuncionarioNome
    A-->>L: Boolean (decidido por <Ativo>)
    alt true
        L->>L: vGbl_UserLogin := usuario; ModalResult := mrOk
    else false
        L->>L: ShowMessage('Usuario ou senha invalidos...')
    end
```

## 5. Pos-condicoes

- `vGbl_UserLogin`, `vGbl_FuncionarioId`, `vGbl_FuncionarioNome` preenchidos.
- `vGbl_FListaUsuarios` criada em `FormCreate` (54-63).
- `ModalResult := mrOk` **nao e verificado** pelo `.dpr` (o encerramento se da por `Application.Terminate`).

## 6. Achados

| ID | Achado |
|---|---|
| BUG-002 | `<LoginTecnicoArqBaseResult>` e ignorado; `<Ativo>` decide |
| SEG-005 | Sem token/validacao explicita de TLS; sem timeout no `Post` |
| SEG-006 | Cifra reversivel, nao hash |
| TECH-011 | `Api.Free` fora do `finally` |

## 7. Evidencias

- `SiacDBManager.dpr:36-41`; `uViewlogin.pas:109-180`; `Api.Base.pas:78-163`; `Classe.funcoes.pas:322-357`.
