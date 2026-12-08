---
type: Index
title: "FUNC-INDEX - SIAC DBMANAGER"
description: "Indice das 18 funcionalidades, mapa de dependencia, ordem recomendada de reconstrucao em Go (Golang) e cobertura por regra/tela/classe."
tags: [siac-dbmanager, 05-funcionalidades]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: main
    resource: ../../Fontes/uViewMain.pas
    title: "Orquestrador de eventos"
---

# FUNC-INDEX - SIAC DBMANAGER

## 1. Indice

| ID | Funcionalidade | Regras | Classes | Tela | Integracao |
|---|---|---|---|---|---|
| [000001](FUNC-000001-login-soap.md) | Login tecnico via SOAP | 011 | DOC-001, DOC-017 | FORM-000002 | INT-000001 |
| [000002](FUNC-000002-conexao-oracle.md) | Conexao/desconexao Oracle | 001 | DOC-017 | FORM-000001 | INT-000002 |
| [000003](FUNC-000003-empresas.md) | Consulta e selecao de empresas | 001 | DOC-002, DOC-004 | FORM-000001 | INT-000002 |
| [000004](FUNC-000004-troca-cnpj.md) | Troca de CNPJ | 005, 006 | DOC-009 | FORM-000001 | INT-000002 |
| [000005](FUNC-000005-exclusao-empresa.md) | Exclusao de empresa | 007 | DOC-008 | FORM-000001 | INT-000002 |
| [000006](FUNC-000006-transferencia.md) | Transferencia de cadastros/funcionarios | 008 | DOC-008 | FORM-000001 | INT-000002 |
| [000007](FUNC-000007-desativar-objetos.md) | Desativar triggers/constraints | 009 | DOC-015 | FORM-000001 | INT-000002 |
| [000008](FUNC-000008-dba-oracle.md) | Painel DBA (versao, sessoes, tablespaces, usuarios, parametros) | 016 | DOC-005 | FORM-000001 | INT-000002 |
| [000009](FUNC-000009-kill-drop.md) | KILL SESSION / DROP USER | 009 | DOC-005 | FORM-000001 | INT-000002 |
| [000010](FUNC-000010-criar-usuario.md) | Criacao de usuario Oracle | 010 | (script no DFM) | FORM-000001 | INT-000002 |
| [000011](FUNC-000011-export-backup.md) | Exportacao exp/expdp | 016 | DOC-011 | FORM-000005 | INT-000003, INT-000006 |
| [000012](FUNC-000012-import-backup.md) | Importacao imp/impdp | 016 | DOC-012 | FORM-000006 | INT-000003, INT-000006 |
| [000013](FUNC-000013-limpeza-movimento.md) | Limpeza de movimento | 002, 003, 004, 005 | DOC-007, DOC-013 | FORM-000001 | INT-000002 |
| [000014](FUNC-000014-titulos-financeiro.md) | Titulos financeiros | 013, 014, 015 | DOC-010 | FORM-000001 | INT-000002 |
| [000015](FUNC-000015-creditos.md) | Creditos financeiros | 015 | DOC-010 | FORM-000001 | INT-000002 |
| [000016](FUNC-000016-relatorio-cadastros.md) | Relatorio de cadastros | - | - | FORM-000007 | INT-000005 |
| [000017](FUNC-000017-email-log.md) | E-mail de log | 016 | DOC-006 | FORM-000001 | INT-000004 |
| [000018](FUNC-000018-permissoes.md) | Permissoes por usuario | 012 | DOC-001 | FORM-000001 | INT-000001 |

## 2. Mapa de dependencia

```mermaid
flowchart TD
  L[000001 Login] --> P[000018 Permissoes]
  L --> C[000002 Conexao]
  C --> E[000003 Empresas]
  E --> T[000004 Troca CNPJ]
  E --> X[000005 Exclusao empresa]
  E --> TR[000006 Transferencia]
  E --> M[000013 Limpeza movimento]
  E --> F[000014 Titulos]
  E --> CR[000015 Creditos]
  C --> D[000008 Painel DBA]
  D --> K[000009 Kill/Drop]
  D --> U[000010 Criar usuario]
  C --> EX[000011 Exportar]
  C --> IM[000012 Importar]
  T --> LOG[000017 E-mail]
  X --> LOG
  M --> LOG
  F --> LOG
  CR --> LOG
  P -.protege apenas menus.-> T
```

## 3. Ordem recomendada de reconstrucao (PROPOSTA)

1. **000002** (conexao) + **000003** (empresas) - base de estado.
2. **000001** + **000018** - autenticacao e autorizacao (com correcao SEG-004).
3. **000008** (leitura de dicionario) - necessario para entender o schema.
4. **000013** (limpeza) e **000014/000015** (financeiro) - regras de negocio centrais, com transacoes.
5. **000004/000005/000006/000007** - scripts dinamicos (maior risco; exigem decision D5).
6. **000011/000012** (CLI), **000016** (relatorio), **000017** (observabilidade) - periferia.

## 4. Cobertura

| Metrica | Valor |
|---|---:|
| Funcionalidades documentadas | 18 |
| Com evidencia de linha | 18 / 18 |
| Com regra associada | 16 / 18 |
| Com confirmacao modal antes de acao destrutiva | 9 (000004, 000005, 000007, 000009, 000013, 000014, 000015, 000011, 000012) |
| Sem verificacao de permissao (SEG-004) | 14 |
| Fluxos nao executados | 18 / 18 (NAO ACESSIVEL) |
