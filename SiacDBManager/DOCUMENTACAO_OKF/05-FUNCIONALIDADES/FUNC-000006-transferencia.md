---
type: Feature
title: "FUNC-000006 - Transferencia de cadastros e funcionarios"
description: "Antes de excluir uma empresa, move CADASTROS/FUNCIONARIOS para outra empresa e opcionalmente os desativa."
id: FUNC-000006
tags: [siac-dbmanager, 05-funcionalidades, func]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/uViewMain.pas
    title: "btn_execCadastrosClick / btn_execFuncionariosClick"
  - id: mgr
    resource: ../../Fontes/classe.ManagerDeleteEmpresa.pas
    title: "TransferirCadastros / TransferirFuncionarios"
---

# FUNC-000006 - Transferencia de cadastros e funcionarios

## 1. Identificacao

| Campo | Valor |
|---|---|
| Modulo | Manutencao de empresa |
| Pontos de entrada | `btn_execCadastrosClick` (`uViewMain.pas:1386`), `btn_execFuncionariosClick` (`:1422`) |
| Classe | [DOC-000008](../04-ELEMENTOS/CLASSES/DOC-000008-tmanagerdeleteempresa.md) |
| Regra | [RN-000008](../06-REGRAS-DE-NEGOCIO/RN-000008-transferencia.md) |
| Controles | `chk_transferirCadastros`/`cbb_trocaEmpresaCadastros`/`chk_desativaCadastros`; `chk_transferirFuncionarios`/`cbb_trocaEmpresaFuncionarios`/`chk_desativaFuncionarios` |

## 2. Fluxo (identico para os dois botoes)

1. Se o checkbox de transferencia nao estiver marcado -> `Exit`.
2. Se `ComboBox.ItemIndex < 0` -> `ShowMessage('Selecione a empresa de destino...')` + `Exit`.
3. `TManagerDeleteEmpresa.Create`, chama `Transferir*` com `(destino, vGbl_Empresa_id, desativar)`.
4. `qryEmpresas.Close/Open` e `ShowMessage('Transferencia ... executada com sucesso.')`.

> Os ComboBox sao carregados no duplo clique do grid ([FUNC-000003](FUNC-000003-empresas.md), `uViewMain.pas:2904-2953`).

## 3. SQL

| Metodo | SQL |
|---|---|
| `TransferirCadastros` | `UPDATE CADASTROS C SET C.EMPRESA_ID = :vSetEmpresaID [, C.SITUACAO = 'Inativo'] WHERE C.EMPRESA_ID = :vEMPRESA_ID` |
| `TransferirFuncionarios` | `UPDATE FUNCIONARIOS C SET C.EMPRESA_ID = :vSetEmpresaID [, C.ATIVO = 'N'] WHERE C.EMPRESA_ID = :vEMPRESA_ID AND C.EMPRESA_ID IS NULL` |

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| **BUG-012** | `TransferirFuncionarios` contem `AND C.EMPRESA_ID IS NULL`, condicao contraditoria: **nunca atualiza nenhum registro**, mas a tela sempre exibe "Transferencia de Funcionarios executada com sucesso" | `ManagerDeleteEmpresa.pas:148`, `uViewMain.pas:1450` |
| TECH-022 | Mensagem de sucesso e exibida mesmo quando o UPDATE afeta 0 linhas (nao ha `RowsAffected`) | 1414, 1450 |
| DERIVADO | `SITUACAO = 'Inativo'` e `ATIVO = 'N'` sao literais de dominio do ERP, nao validados contra o banco | 121, 145 |
| SEG-004 | Sem verificacao de permissao | - |

## 5. Evidencias

- `uViewMain.pas:1386-1456`, `:1872-1894` (checkboxes habilitam combos).
- `classe.ManagerDeleteEmpresa.pas:109-157`.
