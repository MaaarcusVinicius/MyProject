---
type: Business Rule
title: "RN-000007 - Exclusao de empresa e EMPRESA_PADRAO"
description: "DELETE dinamico por EMPRESA_ID/SIAC_EMPRESA_ID, com exclusoes fixas e ajuste da empresa padrao quando necessario."
id: RN-000007
tags: [siac-dbmanager, 06-regras-de-negocio, rn, empresas]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: mgr
    resource: ../../Fontes/classe.ManagerDeleteEmpresa.pas
    title: "SQL (55-73) / ValidarEmpresaPadrao (159-190)"
  - id: src
    resource: ../../Fontes/uViewMain.pas
    title: "btn_deletandoEmpresasClick (1023-1129)"
---

# RN-000007 - Exclusao de empresa e EMPRESA_PADRAO

## 1. SQL gerado

Tres blocos `UNION ALL` sobre `COLS C, USER_TABLES T`, `C.COLUMN_NAME IN ('EMPRESA_ID','SIAC_EMPRESA_ID')`:

| Bloco | Filtro de tabela |
|---|---|
| 1 | `NOT IN ('CADASTROS','EMPRESAS','PROMOCOES','FUNCIONARIOS')` e `NOT LIKE '%PARAMETRO%'` |
| 2 | `LIKE '%PARAMETRO%'` |
| 3 | `= 'EMPRESAS'` |

Resultado: `DELETE FROM <tab> WHERE <col> = '<id>';`.

> Na tela legada (`classe.uScriptGeneratorDeleteEmpresas.pas:40`) a exclusao **nao** contem `FUNCIONARIOS`. Diferenca confirmada entre as duas implementacoes.

## 2. Regra da empresa padrao

`ValidarEmpresaPadrao(AEmpresaID)` (`:159-190`):
1. `SELECT EMPRESA_ID FROM EMPRESA_PADRAO`; se vazio -> `Exit`.
2. Se `SameText(EmpresaPadraoAtual, Trim(AEmpresaID))`:
   ```sql
   UPDATE EMPRESA_PADRAO E
      SET E.EMPRESA_ID = (
        SELECT EMP.EMPRESA_ID FROM EMPRESAS EMP
         WHERE EMP.EMPRESA_ID <> :pEMPRESA_ID AND ROWNUM = 1)
   ```
3. Comentario explicito na tela (`uViewMain.pas:1070-1075`): "Sera setado a primeira empresa_id, **sem regra pre estabelecida**".

## 3. Tabelas preservadas

`CADASTROS` e `FUNCIONARIOS` nao sao deletados: devem ser transferidos por [RN-000008](RN-000008-transferencia.md) (que contem BUG-012 para funcionarios). `PROMOCOES` e sempre preservada.

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| SEG-011 | `EMPRESA_ID` concatenado como literal no SQL final | 56-73 |
| BUG-038 | Sem transacao | `uViewMain.pas:1081-1087` |
| DERIVADO | `ROWNUM = 1` sem `ORDER BY`: empresa padrao escolhida de forma nao deterministica | 180-184 |
| DERIVADO | Nao ha `DELETE` de `EMPRESA_PADRAO` - apenas UPDATE | 177-188 |

## 5. Evidencias

- `classe.ManagerDeleteEmpresa.pas:55-73`, `:159-190`; `uViewMain.pas:1023-1129`.
- `classe.uScriptGeneratorDeleteEmpresas.pas:35-53` (versao legada).
