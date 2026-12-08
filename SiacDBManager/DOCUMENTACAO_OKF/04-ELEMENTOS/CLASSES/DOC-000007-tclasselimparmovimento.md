---
type: Controller
title: "DOC-000007 - TClasseLimparMovimento"
description: "Analisa USER_TABLES, mantem whitelist de tabelas protegidas, conta linhas e executa TRUNCATE em lote nas tabelas de movimento."
id: DOC-000007
tags: [siac-dbmanager, 04-elementos, doc, limpeza]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/Classe.LimparMovimento.pas
    title: "Classe.LimparMovimento.pas (668 linhas)"
---

# DOC-000007 - TClasseLimparMovimento

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TClasseLimparMovimento = class` |
| Unidade | `Classe.LimparMovimento` |
| Arquivo | `Fontes\Classe.LimparMovimento.pas` |
| Declaracao | linhas 12-57 |
| Estado interno | `FConsulta`, `FQueryTela`, `FDataSourceTela`, `FClientDataSetProtegidas`, `FDataSourceProtegidas`, 4 `TStringList`, `FSQLTodasTabelas`, `FSQLProtegidas` |
| Instancias | `FLimpar` e `FBtnLimpar` criadas em `uViewMain.pas:609-610` (duas instancias distintas) |

## 2. Finalidade

Implementar a funcionalidade **"Limpar Movimento"**: descobrir todas as tabelas do schema, subtrair as protegidas (fixas + personalizadas), contar registros, exibir em grid e truncar tudo que tiver dados. E a rotina de maior risco do sistema.

## 3. Membros

| Metodo | Decl./Impl. | Comportamento |
|---|---|---|
| `Create` / `Destroy` | 39 / 67, 40 / 89 | Cria 4 listas; so cria `FConsulta` se `DmModule.orsConexao.Connected` |
| `GerarListaTabelasProtegidas` (privado) | 33 / 104 | **Whitelist estatica** de ~140 nomes (linhas 109-172), com dominios: parametros, produtos/estoque, cadastros, financeiro basico, relatorios, autorizacoes |
| `CarregarTodasTabelasBanco` (privado) | 34 / 179 | `SELECT TABLE_NAME FROM USER_TABLES ORDER BY TABLE_NAME` -> `FListaTodasTabelas` (UpperCase) |
| `GerarListaTabelasDeletaveis` (privado) | 35 / 220 | Diferenca: todas - protegidas - personalizadas |
| `GerarSQLContagemTabelas` (privado) | 36 / 366 | Constroi `SELECT COUNT(*) AS QTD_LINHAS, '<tab>' AS TABELA FROM <tab> UNION ALL ...` e remove o ultimo `UNION ALL` |
| `ExecutarAnaliseTabelas` | 43 / 242 | Faz backup das personalizadas, regenera listas, recarrega tabelas, reinsere personalizadas, recalcula deletaveis |
| `TruncarTabelasDeletaveis(ADBGrid)` | 44 / 270 | Confirmacao modal, `TProgressHelper`, `TRUNCATE TABLE %s` para cada linha do grid; erros sao apenas mostrados no progresso |
| `CarregarTabelasComDados(ADBGrid)` | 45 / 414 | Executa SQL de contagem, filtra `QTD_LINHAS > 0`, monta `TClientDataSet` (`TABELA`, `QTD_LINHAS`, `TIPO_ITEM='SISTEMA'`) e liga ao grid |
| `CarregarListaProtegidas(ADBGrid)` | 46 / 523 | `TClientDataSet` (`TABELA_PROTEGIDA`, `TIPO_ORIGEM`), personalizadas primeiro, sistema depois |
| `AtualizarResumoLabels` | 47 / 588 | Labels "Tabelas protegidas: N" e "Tabelas deletaveis: N \| Total de linhas: N" |
| `AdicionarTabelasProtegidasPersonalizadas` | 48 / 619 | Trim + UpperCase, evita duplicatas, adiciona em ambas as listas |
| Getters (4) | 51-54 / 642-660 | Exposicao direta das listas internas |
| `FecharQuery` | 56 / 662 | `FConsulta.GetQuery.Close` (sem checagem de nil) |

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-008 | 3 nomes com espacos a direita (`'CAPA_KITS '`, `'ITENS_KITS '`, `'CONFIG_LISTAPRECO  '`) nunca casam com `USER_TABLES`; 4 nomes duplicados | 127, 143, 119, 151-152, 170 |
| BUG-009 | `GerarSQLContagemTabelas` compara sem `UpperCase/Trim` e ignora a lista personalizada | 398 |
| BUG-010 | `CDS`/`DS` criados localmente e nunca liberados a cada analise | 457-500 |
| BUG-011 | `AtualizarResumoLabels` e `FecharQuery` usam `FConsulta` sem checar nil -> AV se sem conexao no Create | 597, 664 |
| SEG-010 | `TRUNCATE TABLE %s` por concatenacao a partir de nome de tabela do dataset | 339 |
| TECH-015 | Confirmação de truncamento antiga comentada (299-304) substituida por modal customizado | 299-310 |
| DERIVADO | `FQueryTela`, `FDataSourceTela`, `FSQL*` declarados mas nunca usados | 16-17, 29-30 |

## 5. Evidencias

- `Classe.LimparMovimento.pas:104-174` (whitelist), `:179-236` (descoberta/diferenca), `:242-264` (analise), `:270-360` (truncate), `:366-411` (SQL contagem), `:414-518` (grid), `:523-585` (protegidas), `:588-637` (resumo/adicao).
- `uViewMain.pas:1953-2012` - orquestracao da analise; `:1357-1384` - orquestracao do truncate.
