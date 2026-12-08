---
type: Feature
title: "FUNC-000015 - Exclusao de creditos financeiros"
description: "Trunca CREDITOS/CREDITOS_MOVIMENTOS (sem filtro) ou exclui por periodo (DATA_CADASTRO), com confirmacao e progresso."
id: FUNC-000015
tags: [siac-dbmanager, 05-funcionalidades, func, financeiro]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/uViewMain.pas
    title: "btn_deletarCreditosClick (1141-1183)"
  - id: cls
    resource: ../../Fontes/Classe.MovimentoFinanceiro.pas
    title: "CarregarCreditosFinanceiro / ExcluirCreditosFinanceiro"
---

# FUNC-000015 - Exclusao de creditos financeiros

## 1. Identificacao

| Campo | Valor |
|---|---|
| Modulo | Financeiro e creditos |
| Ponto de entrada | `btn_deletarCreditosClick` (`uViewMain.pas:1141`); botao so habilitado se `chk_deletarCredito.Checked` (`:1836-1846`) |
| Classe | [DOC-000010](../04-ELEMENTOS/CLASSES/DOC-000010-tclassemovimentofinanceiro.md) |
| Regra | [RN-000015](../06-REGRAS-DE-NEGOCIO/RN-000015-exclusao-financeira.md) |
| E-mail | `Email.EnviarLogOperacao('Exclusao de Creditos Financeiros')` (`:1181`) |

## 2. Controles

| Controle | Funcao |
|---|---|
| `chk_filtroDataCredito` | habilita `edt_dataInicialCredito`/`edt_dataFinalCredito` (`:1848-1860`) |
| `chk_deletarCredito` | habilita `btn_deletarCreditos` |
| `edt_dataInicialCredito`/`edt_dataFinalCredito` | `TryStrToDate` com mensagem de erro e `SetFocus` (`:1153-1167`) |

## 3. Dois caminhos (`ExcluirCreditosFinanceiro`, 571-678)

| Caminho | Condicao | Acao |
|---|---|---|
| **Sem filtro** | `FiltroData = False` | Confirmacao "Voce optou por excluir TODOS os creditos" -> `TRUNCATE TABLE CREDITOS_MOVIMENTOS` + `TRUNCATE TABLE CREDITOS` dentro de `IniciarTransacao`; 2 passos de progresso |
| **Com filtro** | `FiltroData = True` | `CarregarCreditosFinanceiro(vGbl_Empresa_id, True, ini, fim)` -> `SELECT CREDITO_ID FROM CREDITOS WHERE EMPRESA_ID = ... AND DATA_CADASTRO BETWEEN ...`; para cada `CREDITO_ID`: `DELETE FROM CREDITOS_MOVIMENTOS` + `DELETE FROM CREDITOS` |

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| **BUG-032** | `TRUNCATE` e DDL com COMMIT implicito: `CancelarTransacao` nao desfaz; a transacao e illusoria | `:597-607` |
| BUG-033 | O loop com filtro itera e deleta no mesmo dataset (`FCarregarCreditoFinanceiro.GetQuery`) | `:626-670` |
| BUG-031 | Filtro desativado acrescenta comentario SQL na query | `:325` |
| DERIVADO | Sem filtro, a exclusao **ignora `vGbl_Empresa_id`**: trunca as tabelas inteiras, nao apenas a empresa selecionada | `:599-604` |
| SEG-004 | Sem verificacao de permissao | - |
| SEG-017 | Confirmacao generica nao informa que todas as empresas serao afetadas | `:584-589` |

## 5. Evidencias

- `uViewMain.pas:1141-1183`, `:1836-1860`.
- `Classe.MovimentoFinanceiro.pas:300-333`, `:571-678`.
