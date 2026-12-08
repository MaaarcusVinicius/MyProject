---
type: Business Rule
title: "RN-000011 - Cifra SIAC da senha e decisao de login"
description: "Senha e codificada em 90 digitos por algoritmo deterministico; o resultado do login e decidido pelo campo Ativo do XML."
id: RN-000011
tags: [siac-dbmanager, 06-regras-de-negocio, rn, seguranca]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fn
    resource: ../../Fontes/Classe.funcoes.pas
    title: "SIAC_CriptografarSenha (322-357)"
  - id: api
    resource: ../../Fontes/Api.Base.pas
    title: "Post (78-163)"
---

# RN-000011 - Cifra SIAC da senha e decisao de login

## 1. Cifra (CONFIRMADO)

`SIAC_CriptografarSenha(Senha)`:
1. `Senha := SIAC_Padr(Senha, 15)` - completa com espacos a direita (ou trunca).
2. Para `i = 0..14`, com `Complemento` acumulado:
   `n = 17*i + 13*Ord(c) + 259 + i*Ord(c) + (i^4 - i^2) + (i par ? 3i : i+7) + Complemento`.
3. Cada `n` e formatado com `FormatFloat('000000', n)` e concatenado -> **90 caracteres numericos**.

`SIAC_IIfInt`/`SIAC_IIf` implementam o condicional; `SIAC_Repetir` o padding. Nao ha chave, salt nem hash: e uma **codificacao deterministica reversivel** (SEG-006). Compatibilidade com o legado `CisBiblioteca`/`_Biblioteca` e **DERIVADA** (o algoritmo replica o padrao SIAC citado no acervo de referencia).

## 2. Decisao de login (BUG-002)

`Api.Base.pas:102-154`:

| Etapa | Codigo | Efeito |
|---|---|---|
| 1 | `Pos('<LoginTecnicoArqBaseResult>', ...)` -> `ValorTag = 'true'` | `Result := (ValorTag = 'true')` |
| 2 | Extrai `<FuncionarioId>`, `<Nome>` | grava globais |
| 3 | Extrai `<Ativo>`; se ausente -> `'False'` | `Result := (UpperCase(FuncionarioAtivo) <> 'FALSE')` |

O valor da etapa 1 e **sempre sobrescrito** pela etapa 3. Consequencia: um SOAP que retorne `<LoginTecnicoArqBaseResult>false</...>` mas `<Ativo>True</Ativo>` **autentica**; e um login valido sem a tag `<Ativo>` **falha**.

## 3. Achados

| ID | Achado |
|---|---|
| BUG-002 | Resultado do login ignorado |
| SEG-006 | Cifra reversivel sem salt (nao e hash) |
| SEG-005 | Sem token/validacao explicita de TLS |
| NAO ACESSIVEL | Contrato WSDL real e semantica de `Ativo` |

## 4. Evidencias

- `Classe.funcoes.pas:322-394`; `Api.Base.pas:102-154`; `uViewlogin.pas:128, 137-151`.
