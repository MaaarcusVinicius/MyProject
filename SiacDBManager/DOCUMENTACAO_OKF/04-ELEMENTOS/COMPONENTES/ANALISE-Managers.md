---
type: Code Analysis
title: "ANALISE - Managers (Delete/Troca de empresa)"
description: "Comparacao entre os 2 Managers usados pela tela principal e os geradores legados, com o fluxo de execucao linha a linha."
tags: [siac-dbmanager, 04-elementos, analise, empresas]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: md
    resource: ../../../Fontes/classe.ManagerDeleteEmpresa.pas
    title: "classe.ManagerDeleteEmpresa.pas (202 linhas)"
  - id: mt
    resource: ../../../Fontes/classe.ManagerTrocaEmpresas.pas
    title: "classe.ManagerTrocaEmpresas.pas (124 linhas)"
---

# ANALISE - Managers (Delete/Troca de empresa)

## 1. Por que existem dois conjuntos

| Conjunto | Unidades | Tela consumidora | No `.dproj`? |
|---|---|---|---|
| **Managers** | `classe.ManagerDeleteEmpresa`, `classe.ManagerTrocaEmpresas` | `uViewMain` (principal) | SIM |
| **Geradores legados** | `classe.uScriptGeneratorDeleteEmpresas`, `classe.uScriptGeneratorTrocaEmpresas` | `unit_empresasDados` (legada, nao instanciada) | NAO |

**Classificacao:** DERIVADO - os Managers sao a evolucao usada no fluxo principal; os geradores sao a versao anterior mantida por uma tela que nao e criada pelo `.dpr`.

## 2. Fluxo de execucao na tela principal (CONFIRMADO)

Ambos os botoes (`btn_deletandoEmpresasClick`, `btn_trocandoEmpresasClick`) seguem o mesmo roteiro em `uViewMain.pas`:

1. `ValidaAtivacaoProcedimentos` (linha 1034 / via action).
2. `Manager.Create(DmModule.orsConexao)` + `TStringList` + `TProgressHelper`.
3. `Manager.Gerar('''' + vGbl_Empresa_id + '''')` (ou antigo/novo CNPJ) - **valor entre aspas literais**.
4. `Scripts.Text := Manager.GetScripts`.
5. `Progress.Start(N, 'Gerando scripts...')` e um `Step` por script.
6. Confirmacao modal `fnc_criar_menssagem(..., 'ESTA ACAO NAO PODERA SER REVERTIDA.', ..., 'ERRO')`.
7. (So na exclusao) `Manager.ValidarEmpresaPadrao(vGbl_Empresa_id)`.
8. Loop: `OraScript.SQL.Text := Scripts[i]; OraScript.Execute; Progress.Step(...)`.
9. Mensagem de sucesso + `Email.EnviarLogOperacao(...)`.
10. Salvamento opcional em `C:\SiacDBManagerLogs\sqlExport_*.txt`.
11. `AtualizarTelaEmpresas`, `LimparVariaveisGlobais`, `prcLimparCamposEditaveis`, volta para aba 0.

> **Ausencia de transacao (CONFIRMADO):** diferente do financeiro, aqui cada `Execute` e autonomo. Uma falha no meio deixa a base parcialmente alterada. Registrado como **BUG-038**.

## 3. `TManagerDeleteEmpresa` - exclusividades

| Metodo | Observacao |
|---|---|
| `ValidarEmpresaPadrao` | Se `EMPRESA_PADRAO.EMPRESA_ID` = empresa excluida, escolhe `ROWNUM = 1` de `EMPRESAS` sem criterio (comentario explicito em `uViewMain.pas:1070-1075`) |
| `TransferirCadastros` | `UPDATE CADASTROS SET EMPRESA_ID = ... [, SITUACAO='Inativo']` - chamado por `btn_execCadastrosClick` |
| `TransferirFuncionarios` | **BUG-012**: `WHERE EMPRESA_ID = :vEMPRESA_ID AND C.EMPRESA_ID IS NULL` -> nunca casa |
| `Create` | Usa `DmModule.orsConexao` global em vez do `AConnection` recebido (BUG-013) |

## 4. `TManagerTrocaEmpresa` - exclusividades

| Aspecto | Detalhe |
|---|---|
| Validacao de CNPJ | Feita na **tela**: `fnc_sonumeros(medt_cpf_cnpj.Text)` com `Length = 14` e `newEmpresa_id <> vEmpresa_id` (`uViewMain.pas:1688-1707`) |
| Colunas | `EMPRESA_ID`, `SIAC_EMPRESA_ID`, `EMPRESA_ALTERACAO` |
| Efeito colateral | `vGbl_Empresa_id := newEmpresa_id` (linha 1751) antes da mensagem final |
| Script | `C:\SiacDBManagerLogs\sqlExportObjetos.txt` (sem `ForceDirectories` - BUG-014) |

## 5. Achados consolidados

| ID | Achado | Linha |
|---|---|---|
| BUG-012 | Transferencia de funcionarios nunca atualiza | `ManagerDeleteEmpresa.pas:148` |
| BUG-014 | Diretorio de log nao garantido | `ManagerTrocaEmpresas.pas:101` |
| BUG-038 | Sem transacao nos fluxos de exclusao/troca | `uViewMain.pas:1081-1087, 1741-1748` |
| SEG-011 | Literais concatenados no SQL final | ambos |
| TECH-003 | Duplicacao Managers x Geradores | comparacao de fontes |

## 6. Evidencias

- `classe.ManagerDeleteEmpresa.pas:42-199` e `classe.ManagerTrocaEmpresas.pas:36-121` (integral).
- `uViewMain.pas:1023-1129` (exclusao), `:1386-1456` (transferencias), `:1678-1803` (troca).
