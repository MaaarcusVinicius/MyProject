---
type: Module Catalog
title: "INDICE DE MODULOS - SIAC DBMANAGER"
description: "Oito modulos funcionais aparentes do monolito VCL, com vinculo para funcionalidades, regras, classes, objetos de banco e telas."
tags: [siac-dbmanager, 03-modulos]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: main
    resource: ../../Fontes/uViewMain.pas
    title: "Formulario principal e captions do DFM"
---

# INDICE DE MODULOS - SIAC DBMANAGER

> O sistema nao possui modulos Delphi (packages) nem namespaces formais: e um unico executavel. Os 8 "modulos" abaixo sao **agrupamentos funcionais derivados** dos menus, abas (`TTabSheet`) e classes. Decisao de escopo: sem `MOD-` individuais.

| # | Modulo | Delimitacao no codigo | `FUNC` | `RN` | Classes (`DOC-`) | Objetos (`DAD-`) | Telas (`FORM-`) |
|---:|---|---|---|---|---|---|---|
| 1 | Autenticacao e permissoes | `uViewlogin.pas`, `Api.Base.pas`, `uViewMain.pas:3026-3068` | [000001](../05-FUNCIONALIDADES/FUNC-000001-login-soap.md), [000018](../05-FUNCIONALIDADES/FUNC-000018-permissoes.md) | 011, 012 | 001, 017 | - | 000002, 000001 |
| 2 | Conexao e empresas | `uDataModule.pas`, `Classe.ConsultaEmpresa.pas`, `Classe.AtualizaComponentesTela.pas` | [000002](../05-FUNCIONALIDADES/FUNC-000002-conexao-oracle.md), [000003](../05-FUNCIONALIDADES/FUNC-000003-empresas.md) | 001 | 002, 004, 017 | 001, 009 | 000001, 000008 |
| 3 | Manutencao de empresa | `classe.ManagerTrocaEmpresas.pas`, `classe.ManagerDeleteEmpresa.pas`, 2 geradores | [000004](../05-FUNCIONALIDADES/FUNC-000004-troca-cnpj.md), [000005](../05-FUNCIONALIDADES/FUNC-000005-exclusao-empresa.md), [000006](../05-FUNCIONALIDADES/FUNC-000006-transferencia.md) | 006, 007, 008 | 008, 009, 014, 016 | 001, 002, 003, 008, 011 | 000001, 000010 |
| 4 | Administracao Oracle | `Classe.DBA.Oracle.pas`, `classe.uScriptGeneratorTriggers.pas` | [000007](../05-FUNCIONALIDADES/FUNC-000007-desativar-objetos.md), [000008](../05-FUNCIONALIDADES/FUNC-000008-dba-oracle.md), [000009](../05-FUNCIONALIDADES/FUNC-000009-kill-drop.md), [000010](../05-FUNCIONALIDADES/FUNC-000010-criar-usuario.md) | 009, 010, 016 | 005, 015 | 011, 012 | 000001 |
| 5 | Backup Oracle | `Classe.OracleExp.pas`, `Classe.OracleImp.pas` | [000011](../05-FUNCIONALIDADES/FUNC-000011-export-backup.md), [000012](../05-FUNCIONALIDADES/FUNC-000012-import-backup.md) | 016 | 011, 012 | 011, 012 | 000005, 000006 |
| 6 | Limpeza de movimento | `Classe.LimparMovimento.pas`, `Classe.ProgressHelper.pas` | [000013](../05-FUNCIONALIDADES/FUNC-000013-limpeza-movimento.md) | 002, 003, 004, 005 | 007, 013 | 011 | 000001, 000004 |
| 7 | Financeiro e creditos | `Classe.MovimentoFinanceiro.pas` | [000014](../05-FUNCIONALIDADES/FUNC-000014-titulos-financeiro.md), [000015](../05-FUNCIONALIDADES/FUNC-000015-creditos.md) | 013, 014, 015 | 010 | 004, 005, 006, 007 | 000001 |
| 8 | Relatorios e auditoria | `unit_RelCadastros.pas`, `Classe.EmailLogs.pas` | [000016](../05-FUNCIONALIDADES/FUNC-000016-relatorio-cadastros.md), [000017](../05-FUNCIONALIDADES/FUNC-000017-email-log.md) | 016 | 006 | 002 | 000003, 000007 |

## Observacoes de fronteira

- **Modulo 3 e 4 compartilham o mesmo mecanismo**: `TOraScript` + SQL gerado por dicionario. A diferenca e o alvo (dados de empresa vs objetos do schema).
- **Modulo 6 e o mais perigoso**: `TRUNCATE TABLE` em todas as tabelas nao protegidas com dados (`Classe.LimparMovimento.pas:270-360`, `414-518`). A whitelist esta em `RN-000002`.
- **Modulo 8 e transversal**: `Email.EnviarLogOperacao` e chamado em 6 pontos de `uViewMain.pas` (`1098`, `1181`, `1352`, `1383`, `1761`, `1949`) - ver [MATRIZ-FUNCIONALIDADES](../13-MATRIZ-DE-RASTREABILIDADE/MATRIZ-FUNCIONALIDADES.md).
- **Modulo 1 e o unico com integracao de rede externa obrigatoria** antes de qualquer operacao (login SOAP).

## Evidencias

- `uViewMain.dfm`: captions de `act_Empresas`, `act_Movimentacao`, `act_Configuracao`, `act_Conversao`, `PageInicial`..`PageConversaoCadastros`.
- `uViewMain.pas:774-894` - mapeamento de `Action` para `ActivePageIndex` (0..7).
- `uViewMain.pas:867-893` - abas 4 (movimento), 5 (financeiro), 6/7 (conversao, sem logica implementada).
