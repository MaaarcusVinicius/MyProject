---
type: Business Rule
title: "RN-000008 - Transferencia de cadastros e funcionarios"
description: "Move CADASTROS/FUNCIONARIOS para empresa destino antes da exclusao, com desativacao opcional (SITUACAO='Inativo' / ATIVO='N')."
id: RN-000008
tags: [siac-dbmanager, 06-regras-de-negocio, rn, empresas]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: mgr
    resource: ../../Fontes/classe.ManagerDeleteEmpresa.pas
    title: "TransferirCadastros (109-132) / TransferirFuncionarios (134-157)"
  - id: src
    resource: ../../Fontes/uViewMain.pas
    title: "btn_execCadastrosClick / btn_execFuncionariosClick"
---

# RN-000008 - Transferencia de cadastros e funcionarios

## 1. Definicao

| Metodo | SQL base | Desativacao opcional |
|---|---|---|
| `TransferirCadastros(SetEmpresaId, AEmpresaID, DesativarCadastros)` | `UPDATE CADASTROS C SET C.EMPRESA_ID = :vSetEmpresaID WHERE C.EMPRESA_ID = :vEMPRESA_ID` | `, C.SITUACAO = 'Inativo'` |
| `TransferirFuncionarios(..., DesativarFuncionarios)` | `UPDATE FUNCIONARIOS C SET C.EMPRESA_ID = :vSetEmpresaID WHERE C.EMPRESA_ID = :vEMPRESA_ID AND C.EMPRESA_ID IS NULL` | `, C.ATIVO = 'N'` |

## 2. Validacoes na tela (`uViewMain.pas:1386-1456`)

- `chk_transferirCadastros`/`chk_transferirFuncionarios` marcado;
- `cbb_trocaEmpresa*.ItemIndex >= 0` (destino selecionado);
- destino = `Trim(ComboBox.Items[ItemIndex])`, origem = `Trim(vGbl_Empresa_id)`;
- apos executar: `qryEmpresas.Close/Open` + `ShowMessage('... executada com sucesso.')`.

## 3. Achados

| ID | Achado | Linha |
|---|---|---|
| **BUG-012** | `TransferirFuncionarios` contem `AND C.EMPRESA_ID IS NULL`, que contradiz `C.EMPRESA_ID = :vEMPRESA_ID`: **nenhuma linha e atualizada**, mas a UI sempre reporta sucesso | `ManagerDeleteEmpresa.pas:148` |
| TECH-022 | Nao ha checagem de `RowsAffected`; sucesso e incondicional | `uViewMain.pas:1414, 1450` |
| DERIVADO | Combo de destino e preenchido com todos os `EMPRESA_ID` exceto o selecionado (inclusive empresas inativas - `ATIVO` nao e filtrado) | `uViewMain.pas:2912-2928` |
| NAO IDENTIFICADO | Semantica real dos valores `'Inativo'` (SITUACAO) e `'N'` (ATIVO) no ERP | - |

## 4. Vinculo

Complementa [RN-000007](RN-000007-exclusao-empresa.md): `CADASTROS` e `FUNCIONARIOS` ficam fora do `DELETE` dinamico justamente para serem transferidos.

## 5. Evidencias

- `classe.ManagerDeleteEmpresa.pas:109-157`; `uViewMain.pas:1386-1456`, `:1872-1894`, `:2904-2953`.
