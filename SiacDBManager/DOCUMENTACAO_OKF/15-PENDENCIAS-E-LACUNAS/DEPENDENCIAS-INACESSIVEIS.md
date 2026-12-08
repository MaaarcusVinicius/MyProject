---
type: Defect Register
title: "DEPENDENCIAS INACESSIVEIS (B1-B4)"
description: "Os quatro bloqueadores que impedem a reconstrucao fiel e o que obter para resolve-los."
tags: [siac-dbmanager, 15-pendencias]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: status
    resource: ../STATUS-ANALISE.md
    title: "Status da analise"
---

# DEPENDENCIAS INACESSIVEIS (B1-B4)

| # | Recurso ausente | O que falta | Como resolver (PROPOSTA) |
|---:|---|---|---|
| **B1** | Base Oracle real | DDL das tabelas, tipos/colunas, PK/FK, checks, indices, triggers/procedures, volumes, versao real | Executar `DBMS_METADATA.GET_DDL`, `USER_TAB_COLUMNS`, `USER_CONSTRAINTS`, `USER_SOURCE` (ver [07-BANCO-DE-DADOS/export/LEIA-ME.md](../07-BANCO-DE-DADOS/export/LEIA-ME.md)) |
| **B2** | Servico SOAP | WSDL de `WebServiceSS.asmx`, codigos de falha, semantica de `<Ativo>`, politica de senha | Obter `?WSDL` ou contrato com a equipe SIAC; decidir D4 (cifra legada vs hash moderno) |
| **B3** | Execucao do sistema | Confirmar fluxos em runtime, efeito de DDL, comportamento de `TRUNCATE` com constraints, envio de e-mail | Rodar o `.exe` em base de homologacao **com backup** e registrar logs |
| **B4** | Capturas de tela | Layout real das 12 telas, cores, textos, posicionamento | Capturar telas ou gerar a partir dos `.dfm` com o IDE Delphi |

## Dependencias de codigo fora do escopo

| Unidade | Caminho | Situacao |
|---|---|---|
| `_Biblioteca.pas` | `C:\sistemas\Repositorio\` | cabecalho lido (504.983 bytes); conteudo nao analisado |
| `VarGlobal.pas` | `C:\sistemas\Repositorio\` | cabecalho lido (1.794 bytes) |
| `TelaAguarde.pas` | `C:\sistemas\Repositorio\` | cabecalho lido (6.008 bytes); `Inicio/FimTelaAguarde` usados |
| `EditNumber` | nao localizado no escopo | referenciado por `_Biblioteca`/`.dproj` |
| `siacPack` | pacote Delphi | referenciado no `.dproj` |

## Impacto na migracao

Enquanto B1-B4 persistirem, qualquer implementacao Go de [FUNC-000013](../05-FUNCIONALIDADES/FUNC-000013-limpeza-movimento.md), [FUNC-000004](../05-FUNCIONALIDADES/FUNC-000004-troca-cnpj.md), [FUNC-000005](../05-FUNCIONALIDADES/FUNC-000005-exclusao-empresa.md) e [FUNC-000007](../05-FUNCIONALIDADES/FUNC-000007-desativar-objetos.md) deve ser considerada **PROPOSTA**, nao reconstrucao fiel.
