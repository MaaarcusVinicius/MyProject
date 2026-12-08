---
type: Database Table
title: "DAD-000008 - EMPRESA_PADRAO"
description: "Registro unico com a empresa padrao do sistema; reatribuido quando a empresa excluida e a padrao."
id: DAD-000008
tags: [siac-dbmanager, 07-banco-de-dados, dad]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/classe.ManagerDeleteEmpresa.pas
    title: "ValidarEmpresaPadrao (159-190)"
---

# DAD-000008 - EMPRESA_PADRAO

## 1. Identificacao

| Campo | Valor |
|---|---|
| Objeto | `EMPRESA_PADRAO` (alias `E`) |
| Coluna citada | `EMPRESA_ID` |
| Protecao | whitelist RN-000002 |
| Cardinalidade inferida | 1 registro (`SELECT ... FROM EMPRESA_PADRAO` sem WHERE e `IsEmpty`) |

## 2. Regra (RN-000007)

```sql
SELECT EMPRESA_ID FROM EMPRESA_PADRAO;
-- se igual a empresa excluida:
UPDATE EMPRESA_PADRAO E
   SET E.EMPRESA_ID = (
     SELECT EMP.EMPRESA_ID
       FROM EMPRESAS EMP
      WHERE EMP.EMPRESA_ID <> :pEMPRESA_ID
        AND ROWNUM = 1)
```

## 3. Achados

| ID | Achado |
|---|---|
| DERIVADO | `ROWNUM = 1` sem `ORDER BY`: escolha nao deterministica (comentario do proprio codigo admite "sem regra pre estabelecida") |
| NAO IDENTIFICADO | O que acontece se `EMPRESAS` nao tiver outra empresa (subconsulta retorna NULL) |
| NAO ACESSIVEL | Constraint/unique que garante 1 registro |

## 4. Evidencias

- `classe.ManagerDeleteEmpresa.pas:159-190`; `uViewMain.pas:1070-1077`.
