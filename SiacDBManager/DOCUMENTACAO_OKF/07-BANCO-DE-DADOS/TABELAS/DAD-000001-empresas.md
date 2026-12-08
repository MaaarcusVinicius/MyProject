---
type: Database Table
title: "DAD-000001 - EMPRESAS"
description: "Cadastro de empresas (CNPJ). Objeto central: origem da selecao global, alvo de troca de CNPJ, exclusao, status e empresa padrao."
id: DAD-000001
tags: [siac-dbmanager, 07-banco-de-dados, dad]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: qry
    resource: ../../../Fontes/Classe.ConsultaEmpresa.pas
    title: "SELECT EMPRESAS + CIDADES (93-113)"
  - id: dfm
    resource: ../../../Fontes/uViewMain.dfm
    title: "qryEmpresas.SQL.Strings (12016-12040)"
---

# DAD-000001 - EMPRESAS

## 1. Identificacao

| Campo | Valor |
|---|---|
| Objeto | `EMPRESAS` (alias `E`) |
| Chave inferida | `EMPRESA_ID` - `TStringField Required=True, Size=18` no DFM |
| Papeis | empresa selecionada (`vGbl_Empresa_id`), destino de transferencia, empresa padrao |
| Protecao | esta na whitelist de [RN-000002](../../06-REGRAS-DE-NEGOCIO/RN-000002-tabelas-protegidas.md) (nao truncada) |

## 2. Colunas citadas no codigo

| Coluna | Tipo inferido | Onde |
|---|---|---|
| `EMPRESA_ID` | string(18) | `Classe.ConsultaEmpresa.pas:94`, DFM |
| `RAZAO_SOCIAL` | string(40) | `:96`, DFM |
| `FANTASIA` | string(40) | `:97`, DFM |
| `RAZAO_SOCIAL_NFE` | string | `:98`, `:151` |
| `INSC_MUNICIPAL`, `INSC_ESTADUAL` | string | `:95, :147-148` |
| `CEP`, `ENDERECO`, `BAIRRO`, `CIDADE_ID` | string | `:99-102, :152-155` |
| `DDD`, `FONE_VOZ`, `FONE_FAX`, `FONE_DADOS`, `FONE_WHATSAPP`, `E_MAIL` | string | `:105-110, :158-163` |
| `ATIVO` | char(1) (`FixedChar=True`) | `Principal.pas:117`, DFM |
| `STATUS` | string | `Classe.ConsultaEmpresa.pas:169` (`UPDATE ... SET STATUS = :PSTATUS`) |

## 3. SQL de listagem (DFM, verbatim resumido)

```sql
SELECT EMPRESA_ID, RAZAO_SOCIAL, FANTASIA, E.ATIVO,
       (SELECT COUNT(*) FROM CADASTROS C WHERE C.EMPRESA_ID = E.EMPRESA_ID) QTD_CADASTROS,
       (SELECT COUNT(*) FROM FUNCIONARIOS C WHERE C.EMPRESA_ID = E.EMPRESA_ID) QTD_FUNCIONARIOS,
       (SELECT COUNT(*) FROM FINANCEIRO F WHERE F.EMPRESA_ID = E.EMPRESA_ID) QTD_FINANCEIRO_EMPRESA,
       (SELECT COUNT(*) FROM PRODUTOS PR, PRODUTOS_EMPRESAS PE WHERE PR.PRODUTO_ID = PE.PRODUTO_ID AND PE.EMPRESA_ID = E.EMPRESA_ID) QTD_PRODUTOS_EMPRESA,
       (SELECT NVL(TRUNC(SUM(ESTOQUE_ATUAL),4),0) FROM ESTOQUES ET WHERE ET.EMPRESA_ID = E.EMPRESA_ID AND ET.ESTOQUE_ATUAL > 0) QTD_ESTOQUE_EMPRESA
  FROM EMPRESAS E
 ORDER BY RAZAO_SOCIAL
```

## 4. Operacoes

| Operacao | SQL | Origem |
|---|---|---|
| Consulta detalhada | `SELECT ... FROM EMPRESAS E, CIDADES CI WHERE E.CIDADE_ID = CI.CIDADE_ID AND E.EMPRESA_ID = :vEMPRESA_ID` | `Classe.ConsultaEmpresa.pas:93-113` |
| Atualizar status | `UPDATE EMPRESAS SET STATUS = :PSTATUS WHERE EMPRESA_ID = :PID` | `:169` |
| Trocar CNPJ | `UPDATE EMPRESAS SET EMPRESA_ID = <novo> WHERE EMPRESA_ID = <antigo>` | geradores (bloco 3) |
| Excluir | `DELETE FROM EMPRESAS WHERE EMPRESA_ID = <id>` | geradores (bloco 3) |
| Empresa padrao | subconsulta `WHERE EMPRESA_ID <> :pEMPRESA_ID AND ROWNUM = 1` | `classe.ManagerDeleteEmpresa.pas:180-184` |

## 5. Achados

| ID | Achado |
|---|---|
| BUG-039 | `Principal.pas:118` conta `CADASTROS` **sem** filtro de empresa (query divergente) |
| CFG-009 | `EMPRESA_ID` e tratado como CNPJ (14 digitos na validacao) mas o campo tem `Size=18` (mascara) - ver BUG-040 |
| NAO IDENTIFICADO | Semantica de `ATIVO` e `STATUS` |

## 6. Evidencias

- `Classe.ConsultaEmpresa.pas:93-113, 146-173`; `uViewMain.dfm:12016-12040`; `Principal.pas:114-133`; `classe.ManagerDeleteEmpresa.pas:159-190`.
