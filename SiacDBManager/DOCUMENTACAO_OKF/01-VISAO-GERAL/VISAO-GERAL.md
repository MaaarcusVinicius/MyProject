---
type: Overview
title: "VISAO GERAL DO SISTEMA - SIAC DBMANAGER"
description: "Ferramenta administrativa desktop VCL para manutencao destrutiva de bases Oracle do ERP SIAC: empresas, movimento, financeiro, usuarios e dumps."
tags: [siac-dbmanager, 01-visao-geral]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: dpr
    resource: ../../Fontes/SiacDBManager.dpr
    title: "Programa principal Delphi"
  - id: main
    resource: ../../Fontes/uViewMain.pas
    title: "Formulario principal (3.070 linhas)"
---

# VISAO GERAL DO SISTEMA - SIAC DBMANAGER

Nivel de profundidade: **estrutural** (a documentacao funcional pertence as Fases 4 e 6).

## 1. Identificacao

| Campo | Valor |
|---|---|
| Nome | SiacDBManager (tambem referenciado como `SiacCleanBase` no executavel Release) |
| Tipo | Aplicacao desktop Windows, VCL, 32/64-bit declarado, Win32 efetivo |
| Fabricante | SIAC Sistemas (`www.siacsistemas.com.br`, `(62) 4005-8550`) |
| Versao exibida | `1.1.5.3 - R08 - @2026` - `uViewMain.pas:1810` |
| Versao no `.dproj` | `1.0.0.0` (`VerInfo_Keys`) - divergencia registrada como `TECH-002` |
| Linguagem | Object Pascal (Delphi) |
| Banco | Oracle (acesso direto via ODAC/Devart) |
| Autenticacao | Login de tecnico via SOAP 1.2 em `WebServiceSS.asmx` |
| Publico-alvo | Analistas de sistemas, implantacao, suporte e gerentes (9 usuarios na lista estatica) |

## 2. Ideia do projeto (uma frase)

Uma **"caixa de ferramentas DBA"** embarcada no ecossistema SIAC: depois de autenticar o tecnico e conectar ao Oracle, o operador escolhe uma empresa (CNPJ) e executa operacoes irreversiveis sobre a base - troca de CNPJ, exclusao de empresa, limpesa de movimento (`TRUNCATE` em lote), exclusao/alteracao de titulos financeiros e creditos, desativacao de constraints, criacao/remocao de usuarios e sessoes, e exportacao/importacao de dumps - com **log automatico por e-mail** para suporte/implantacao/TI.

> Classificacao: **DERIVADO** de `uViewMain.pas` (captions dos botoes no `.dfm`), `Classe.LimparMovimento.pas`, `Classe.MovimentoFinanceiro.pas`, `Classe.EmailLogs.pas` e dos geradores de script.

## 3. Modulos funcionais aparentes (8)

| # | Modulo | Evidencia | Funcionalidades |
|---:|---|---|---|
| 1 | Autenticacao e permissoes | `uViewlogin.pas`, `Api.Base.pas`, `uViewMain.pas:3026-3068` | [FUNC-000001](../05-FUNCIONALIDADES/FUNC-000001-login-soap.md), [FUNC-000018](../05-FUNCIONALIDADES/FUNC-000018-permissoes.md) |
| 2 | Conexao e empresas | `uDataModule.pas`, `Classe.ConsultaEmpresa.pas`, `Classe.AtualizaComponentesTela.pas` | [FUNC-000002](../05-FUNCIONALIDADES/FUNC-000002-conexao-oracle.md), [FUNC-000003](../05-FUNCIONALIDADES/FUNC-000003-empresas.md) |
| 3 | Manutencao de empresa (CNPJ) | `classe.ManagerTrocaEmpresas.pas`, `classe.ManagerDeleteEmpresa.pas` | [FUNC-000004](../05-FUNCIONALIDADES/FUNC-000004-troca-cnpj.md), [FUNC-000005](../05-FUNCIONALIDADES/FUNC-000005-exclusao-empresa.md), [FUNC-000006](../05-FUNCIONALIDADES/FUNC-000006-transferencia.md) |
| 4 | Administracao Oracle | `Classe.DBA.Oracle.pas`, `classe.uScriptGeneratorTriggers.pas` | [FUNC-000008](../05-FUNCIONALIDADES/FUNC-000008-dba-oracle.md), [FUNC-000009](../05-FUNCIONALIDADES/FUNC-000009-kill-drop.md), [FUNC-000010](../05-FUNCIONALIDADES/FUNC-000010-criar-usuario.md), [FUNC-000007](../05-FUNCIONALIDADES/FUNC-000007-desativar-objetos.md) |
| 5 | Backup Oracle (exp/imp) | `Classe.OracleExp.pas`, `Classe.OracleImp.pas`, `uViewOracleEXP.pas`, `uViewOracleIMP.pas` | [FUNC-000011](../05-FUNCIONALIDADES/FUNC-000011-export-backup.md), [FUNC-000012](../05-FUNCIONALIDADES/FUNC-000012-import-backup.md) |
| 6 | Limpeza de movimento | `Classe.LimparMovimento.pas` | [FUNC-000013](../05-FUNCIONALIDADES/FUNC-000013-limpeza-movimento.md) |
| 7 | Financeiro e creditos | `Classe.MovimentoFinanceiro.pas` | [FUNC-000014](../05-FUNCIONALIDADES/FUNC-000014-titulos-financeiro.md), [FUNC-000015](../05-FUNCIONALIDADES/FUNC-000015-creditos.md) |
| 8 | Relatorios e auditoria | `unit_RelCadastros.pas`, `Classe.EmailLogs.pas` | [FUNC-000016](../05-FUNCIONALIDADES/FUNC-000016-relatorio-cadastros.md), [FUNC-000017](../05-FUNCIONALIDADES/FUNC-000017-email-log.md) |

## 4. Atores

| Ator | Como interage | Evidencia |
|---|---|---|
| Tecnico SIAC | login SOAP + menus SplitView + confirmacoes modais | `uViewlogin.pas:109-180`, `uViewMain.pas:945-981` |
| Servico `WebServiceSS` | valida `LoginTecnicoArqBase`, devolve `FuncionarioId`, `Nome`, `Ativo` | `Api.Base.pas:102-149` |
| Instancia Oracle | DML/DDL, dicionario `USER_TABLES`/`COLS`, `V$`/`DBA_*` | `Classe.DBA.Oracle.pas`, geradores |
| CLI Oracle (`exp`/`imp`/`expdp`/`impdp`) | subprocesso `cmd.exe /K` com janela visivel | `Classe.OracleExp.pas:191-224`, `Classe.OracleImp.pas:387-423` |
| SMTP KingHost | e-mail HTML de log a cada operacao destrutiva | `Classe.EmailLogs.pas:53-64, 237-452` |
| FastReport | `RelatorioFichaCadastro.fr3` (PDF/XLSX) | `unit_RelCadastros.pas` |

## 5. Superficie de integracao (resumo)

| Entrada/Saida | Mecanismo | Detalhe |
|---|---|---|
| Autenticacao | HTTPS SOAP 1.2 | [INT-000001](../08-INTEGRACOES/INT-000001-webservicess.md) |
| Banco | ODAC `TOraSession` (`Options.Direct := True`) | [INT-000002](../08-INTEGRACOES/INT-000002-odac-oracle.md) |
| Dump | processos externos via `CreateProcess` | [INT-000003](../08-INTEGRACOES/INT-000003-cli-oracle.md) |
| E-mail | Indy SMTP + STARTTLS + OpenSSL 1.1 | [INT-000004](../08-INTEGRACOES/INT-000004-smtp.md) |
| Relatorio | FastReport 29 | [INT-000005](../08-INTEGRACOES/INT-000005-fastreport.md) |
| TNS | `tnsnames.ora` / `ORACLE_HOME` / `DBA_DIRECTORIES` | [INT-000006](../08-INTEGRACOES/INT-000006-tnsnames.md) |

## 6. O que NAO e o sistema

- **Nao e** um servidor, servico Windows ou API: e um executavel VCL de janela unica (`SiacDBManager.dpr:43`).
- **Nao e** multiempresa transacional: a empresa e um **contexto global** (`vGbl_Empresa_id`) selecionado num grid (`Classe.AtualizaComponentesTela.pas:65-69`).
- **Nao ha** camada de servico/REST propria: todo acesso e direto ao Oracle do cliente.
- **Nao ha** migrations, ORM ou controle de schema: o schema e descoberto em runtime pelo dicionario Oracle (`COLS`, `USER_TABLES`).
- **Nao ha** testes, CI ou empacotamento reproduzivel confirmados.

**Classificacao geral:** CONFIRMADO (estrutura) / DERIVADO (intencao de uso).
