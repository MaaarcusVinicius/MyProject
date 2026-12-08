---
type: Traceability Matrix
title: "MATRIZ DE FUNCIONALIDADES"
description: "18 FUNC x RN x unidade principal x DAD x FORM x INT x defeitos."
tags: [siac-dbmanager, 13-matriz]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: bundle
    resource: ../
    title: "Conceitos do bundle"
---

# MATRIZ DE FUNCIONALIDADES

| FUNC | RN | Unidade principal | DOC | DAD | FORM | INT | Defeitos |
|---|---|---|---|---|---|---|---|
| 000001 Login SOAP | 011, 012 | `uViewlogin.pas` | 001, 017 | — | 000002 | 000001 | BUG-002, SEG-003/005/006 |
| 000002 Conexao | 001 | `uViewMain.pas` | 017 | 001 | 000001 | 000002 | TECH-016, CFG-002 |
| 000003 Empresas | 001 | `Classe.ConsultaEmpresa.pas` | 002, 004 | 001, 009 | 000001 | 000002 | BUG-039 |
| 000004 Troca CNPJ | 005, 006 | `classe.ManagerTrocaEmpresas.pas` | 009 | 001, 011 | 000001 | 000002 | BUG-014/040, SEG-011 |
| 000005 Exclusao empresa | 005, 007 | `classe.ManagerDeleteEmpresa.pas` | 008, 014 | 001, 002, 008 | 000001 | 000002 | BUG-038, SEG-011 |
| 000006 Transferencia | 008 | `classe.ManagerDeleteEmpresa.pas` | 008 | 002, 003 | 000001 | 000002 | **BUG-012**, TECH-022 |
| 000007 Desativar objetos | 005, 009 | `classe.uScriptGeneratorTriggers.pas` | 015 | 011 | 000001 | 000002 | BUG-037, SEG-008 |
| 000008 Painel DBA | 016 | `Classe.DBA.Oracle.pas` | 005 | 011, 012 | 000001 | 000002 | BUG-016, BUG-005 |
| 000009 Kill/Drop | 009 | `Classe.DBA.Oracle.pas` | 005 | 012 | 000001 | 000002 | **BUG-006**, BUG-007, SEG-008 |
| 000010 Criar usuario | 010 | `uViewMain.pas` + DFM | — | 011 | 000001 | 000002 | SEG-009/016, BUG-041 |
| 000011 Exportar | 016 | `uViewOracleEXP.pas` | 011 | 011, 012 | 000005 | 000003, 000006 | BUG-022/023/024/034, SEG-002/015 |
| 000012 Importar | 016 | `uViewOracleIMP.pas` | 012 | 011, 012 | 000006 | 000003, 000006 | BUG-021/026/034b, SEG-002/015 |
| 000013 Limpeza | 002,003,004,005 | `Classe.LimparMovimento.pas` | 007, 013 | 011 | 000001 | 000002 | BUG-008/009/010/011/019/021, SEG-010 |
| 000014 Titulos | 013,014,015 | `Classe.MovimentoFinanceiro.pas` | 010 | 002,004,005 | 000001 | 000002 | BUG-017/031/046, TECH-028 |
| 000015 Creditos | 015 | `Classe.MovimentoFinanceiro.pas` | 010 | 006,007 | 000001 | 000002 | **BUG-032/033**, SEG-017 |
| 000016 Relatorio | — | `unit_RelCadastros.pas` | — | 002, 009 | 000007 | 000005 | CFG-007, BUG-042 |
| 000017 E-mail log | 016 | `Classe.EmailLogs.pas` | 006 | — | 000001 | 000004 | SEG-001/012/013, BUG-025 |
| 000018 Permissoes | 012 | `uViewMain.pas` | 001 | — | 000001 | 000001 | SEG-003/004, TECH-021 |

## Leitura

- `DOC-000000` = sem classe dedicada (logica no form ou em script do DFM).
- Coluna "Defeitos" lista apenas os principais; o registro completo esta em [15-PENDENCIAS-E-LACUNAS/BUGS-IDENTIFICADOS.md](../15-PENDENCIAS-E-LACUNAS/BUGS-IDENTIFICADOS.md).
