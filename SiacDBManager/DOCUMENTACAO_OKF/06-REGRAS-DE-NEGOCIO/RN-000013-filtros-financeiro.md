---
type: Business Rule
title: "RN-000013 - Filtros de titulos financeiros"
description: "Tipo de conta (CR/CP), status (A/B/C/D/P) e periodo com 4 tipos de data mutuamente exclusivos; apenas o primeiro par valido e aplicado."
id: RN-000013
tags: [siac-dbmanager, 06-regras-de-negocio, rn, financeiro]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/Classe.MovimentoFinanceiro.pas
    title: "CarregarMovimentoFinanceiro (199-297)"
---

# RN-000013 - Filtros de titulos financeiros

## 1. Tipo de conta (`ATipoContaIndex`, `:231-235`)

| Indice | SQL |
|---:|---|
| 0 | `AND F.TIPO_CONTA IN ('CR','CP')` |
| 1 | `AND F.TIPO_CONTA = 'CR'` |
| 2 | `AND F.TIPO_CONTA = 'CP'` |

## 2. Status (`AStatusIndex`, `:238-243`)

| Indice | SQL | Semantica |
|---:|---|---|
| 0 | (nenhum filtro) | todos |
| 1 | `F.STATUS = 'A'` | **NAO IDENTIFICADO** (provavel "Aberto" - HIPOTESE) |
| 2 | `F.STATUS IN ('B','C')` | **NAO IDENTIFICADO** |
| 3 | `F.STATUS = 'D'` | **NAO IDENTIFICADO** |
| 4 | `F.STATUS = 'P'` | **NAO IDENTIFICADO** |

## 3. Periodo (`AFiltroPeriodoIndex = 1`, `:246-292`)

- `TClasseMovimentoFinanceiro.InicializarComportamentos` (`:145-175`) liga 4 checkboxes (`chk_dtCadastramento`, `chk_dtEmissao`, `chk_dtVencimento`, `chk_dtBaixa`) com **mutua exclusividade** (`HandleCheckBoxClick`, `:105-130`) e 8 `TMaskEdit` (par inicial/final por check).
- Exige pelo menos um check marcado (`MessageDlg('Selecione pelo menos um tipo de data.')`).
- Para o primeiro check marcado com `TryStrToDate` valido nas duas datas, acrescenta `AND F.DT_<tipo> BETWEEN :pDataIni AND :pDataFim` e faz `Break` - **apenas um tipo de data e usado**.
- `ObterPeriodoSelecionado` (`:188-197`) retorna `CADASTRAMENTO`/`EMISSAO`/`VENCIMENTO`/`BAIXA` (nao tem chamada identificada no projeto).
- `rg_filtroPeriodoFinanceiroClick` (`uViewMain.pas:2211-2218`) habilita/desabilita `grp_periodoExclusao`.

## 4. Ordenacao e colunas

`ORDER BY F.DT_VENCTO` (`:294`). A consulta sempre filtra `F.EMPRESA_ID = :vEMPRESA_ID` (`:226`) e traz `F.ROWID` para as operacoes posteriores.

## 5. Achados

| ID | Achado | Linha |
|---|---|---|
| DERIVADO | Indices de radio group sao literais magicos; sem enumeracao (ver `ENUMS/`) | - |
| NAO IDENTIFICADO | Semantica dos status A/B/C/D/P | - |
| TECH-011 | Comportamento depende de `FInstance` (singleton de UI); se `InicializarComportamentos` nao foi chamado, o filtro de periodo e **ignorado silenciosamente** | 248 |
| BUG-045 | `AddParam('pDataIni'/'pDataFim')` e chamado logo apos `AddSQL`, dependendo de o parser ODAC ja ter criado os parametros | 279-280 |

## 6. Evidencias

- `Classe.MovimentoFinanceiro.pas:145-197, 199-297`; `uViewMain.pas:667-677` (FormShow), `:2211-2218`.
