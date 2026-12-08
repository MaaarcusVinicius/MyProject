---
type: Business Rule
title: "RN-000003 - Determinacao das tabelas deletaveis"
description: "Tabelas deletaveis = USER_TABLES (UpperCase) menos protegidas fixas menos protegidas personalizadas."
id: RN-000003
tags: [siac-dbmanager, 06-regras-de-negocio, rn]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/Classe.LimparMovimento.pas
    title: "CarregarTodasTabelasBanco / GerarListaTabelasDeletaveis / ExecutarAnaliseTabelas"
---

# RN-000003 - Determinacao das tabelas deletaveis

## 1. Definicao

```
FListaTodasTabelas := UpperCase(SELECT TABLE_NAME FROM USER_TABLES ORDER BY TABLE_NAME)
FListaDeletaveis   := FListaTodasTabelas
                      - FListaProtegidas
                      - FListaProtegidasPersonalizadas
```

`GerarListaTabelasDeletaveis` (`:220-236`) usa `IndexOf(...) = -1` nas duas listas. `ExecutarAnaliseTabelas` (`:242-264`) faz backup das personalizadas, regenera a lista fixa, recarrega `USER_TABLES`, reinsere as personalizadas e so entao recalcula as deletaveis.

## 2. Pre-condicao de conexao

`CarregarTodasTabelasBanco` (`:179-214`) exibe `MessageDlg('Conexao com o banco de dados nao esta ativa...')` e `Exit` se `DmModule`/`orsConexao` nao estiverem conectados; nesse caso `FListaTodasTabelas` fica vazia.

## 3. Uso

- `CarregarTabelasComDados` (`:414-518`) **nao usa** `FListaDeletaveis` para montar o SQL de contagem: usa `FListaProtegidas` diretamente (`:398`), e depois filtra novamente por ambas as listas ao popular o `TClientDataSet` (`:483-484`). Isso significa que a lista "deletaveis" e usada apenas por getters/rotulos, nao pelo fluxo de execucao.
- `btn_excluirMovimentoClick` (`uViewMain.pas:1357-1384`) reconstrói `FBtnLimpar.GetListaDeletaveis` a partir de **todas as linhas do grid**, ignorando a analise anterior.

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-009 | Comparacao case-sensitive em `GerarSQLContagemTabelas` (sem `UpperCase/Trim`) | 398 |
| BUG-008 | Whitelist com espacos/duplicatas compromete a subtracao | RN-000002 |
| DERIVADO | `FListaDeletaveis` e derivada duas vezes por caminhos diferentes (analise e botao excluir) | `:220-236` vs `uViewMain.pas:1364-1369` |
| SEG-010 | Qualquer tabela nova no schema (nao listada) entra automaticamente no conjunto a truncar | - |

## 5. Evidencias

- `Classe.LimparMovimento.pas:179-214`, `:220-236`, `:242-264`, `:414-518`.
- `uViewMain.pas:1357-1384`.
