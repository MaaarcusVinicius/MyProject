---
type: Index
title: "REGRAS-INDEX - SIAC DBMANAGER"
description: "Indice das 16 regras de negocio, origem de evidencia, classificacao e vinculo com funcionalidades."
tags: [siac-dbmanager, 06-regras-de-negocio]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fontes
    resource: ../../Fontes/
    title: "Codigo-fonte analisado"
---

# REGRAS-INDEX - SIAC DBMANAGER

| ID | Regra | Origem principal | Classificacao | FUNC |
|---|---|---|---|---|
| 000001 | Empresa selecionada + conexao ativa | `uViewMain.pas:737-772` | CONFIRMADO | 000002-000015 |
| 000002 | Whitelist estatica de tabelas protegidas | `Classe.LimparMovimento.pas:104-174` | CONFIRMADO | 000013 |
| 000003 | Deletaveis = USER_TABLES - protegidas - personalizadas | `:220-236` | CONFIRMADO | 000013 |
| 000004 | SQL dinamico de contagem (`QTD_LINHAS > 0`) | `:366-411`, `:445-448` | CONFIRMADO | 000013 |
| 000005 | Confirmacao modal antes de acao irreversivel | `:306-314`, `Classe.MovimentoFinanceiro.pas:479-487` | CONFIRMADO | 9 funcionalidades |
| 000006 | Troca de CNPJ: 14 digitos, diferente, 3 colunas | `uViewMain.pas:1688-1707`, `ManagerTrocaEmpresas.pas:45-67` | CONFIRMADO | 000004 |
| 000007 | DELETE dinamico + validacao EMPRESA_PADRAO | `ManagerDeleteEmpresa.pas:55-73, 159-190` | CONFIRMADO | 000005 |
| 000008 | Transferencia com destino e desativacao opcional | `ManagerDeleteEmpresa.pas:109-157` | CONFIRMADO (com BUG-012) | 000006 |
| 000009 | Desativar triggers do schema + constraints do owner | `uScriptGeneratorTriggers.pas:35-43` | CONFIRMADO | 000007 |
| 000010 | Criar usuario: regex + DDL com grants | `uViewMain.pas:2979-3024`, DFM:13696 | CONFIRMADO | 000010 |
| 000011 | Cifra SIAC da senha + decisao por `<Ativo>` | `Classe.funcoes.pas:322-357`, `Api.Base.pas:102-154` | CONFIRMADO | 000001 |
| 000012 | Lista de 9 usuarios autorizados | `uViewlogin.pas:81-90`, `uViewMain.pas:3026-3068` | CONFIRMADO | 000018 |
| 000013 | Filtros de titulos (tipo/status/periodo exclusivo) | `Classe.MovimentoFinanceiro.pas:230-294` | CONFIRMADO | 000014 |
| 000014 | Alteracao em lote de 3 campos com transacao | `:335-455` | CONFIRMADO | 000014 |
| 000015 | Exclusao em 2 passos + creditos (TRUNCATE/DELETE) | `:457-678` | CONFIRMADO | 000014, 000015 |
| 000016 | Parametros Oracle criticos, logs e e-mail | `Classe.DBA.Oracle.pas:129-188`, `Classe.EmailLogs.pas` | CONFIRMADO | 000008, 000011, 000012, 000017 |

## Observacoes metodologicas

- **Nenhuma regra esta implementada em PL/SQL no repositorio**: todas estao em codigo Delphi ou em SQL montado em runtime. Objetos de banco (triggers, constraints) sao apenas **alvo** de `ALTER ... DISABLE` (RN-000009), nao fonte de regra.
- **Classificacao das regras:** 16 CONFIRMADO. Nenhuma HIPOTESE foi promovida a regra; onde a semantica de um valor e desconhecida (ex.: `STATUS` de `FINANCEIRO`), o documento marca **NAO IDENTIFICADO**.
- **Regras com defeito associado:** 000002 (BUG-008), 000004 (BUG-009), 000008 (BUG-012), 000009 (BUG-037), 000011 (BUG-002), 000012 (SEG-003/004), 000015 (BUG-032/033).
