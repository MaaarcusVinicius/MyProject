---
type: Controller
title: "DOC-000003 - TClasseBancoDados"
description: "Wrapper de TOraQuery/TDataSource com builder de SQL, log opcional e controle de transacao delegado a TOraSession."
id: DOC-000003
tags: [siac-dbmanager, 04-elementos, doc, dados]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/classe.BancoDados.pas
    title: "classe.BancoDados.pas (243 linhas)"
---

# DOC-000003 - TClasseBancoDados

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TClasseBancoDados = class` |
| Unidade | `Classe.BancoDados` |
| Arquivo | `Fontes\classe.BancoDados.pas` |
| Declaracao | linhas 10-48 |
| Campos privados | `FQuery: TOraQuery`, `FDataSource: TDataSource`, `FLogEnabled: Boolean`, `FLogFile: string` |
| Instanciada por | 9 classes (ex.: `TClasseConsultaBD` cria 9 instancias; `TConsultaEmpresa` cria 2; `TClasseMovimentoFinanceiro` cria 2) |

## 2. Finalidade

Unico ponto de acesso a dados do projeto (alem de `TOraQuery` diretos em `Classe.funcoes`, `uViewOracle*`, `unit_RelCadastros` e nos geradores). Encapsula query, datasource, montagem de SQL e transacao.

## 3. Membros

| Metodo | Decl./Impl. | Comportamento |
|---|---|---|
| `Create(AConnection: TOraSession)` | 19 / 54 | Cria `TOraQuery` com `Session`, `CachedUpdates := True`; cria `TDataSource` ligado a query |
| `Destroy` | 20 / 64 | Libera query e datasource |
| `EnableLog(AFilePath)` / `DisableLog` | 23 / 71, 24 / 77 | Liga/desliga log em arquivo texto |
| `Log(AMsg)` (privado) | 17 / 82 | `Append`/`Rewrite` com `dd/mm/yyyy hh:nn:ss`; **silencia excecoes** |
| `SetSQL(ASQL)` | 27 / 103 | `SQL.Clear` + `SQL.Add` |
| `AddSQL(ASQL)` | 28 / 113 | Fecha query se ativa e acrescenta linha de SQL |
| `AddWhere(ACond)` | 29 / 122 | Detecta `WHERE` no SQL atual e acrescenta `WHERE` ou `AND` |
| `AddDateBetween(...)` | 30 / 136 | `BETWEEN`, `>=` ou `<=` conforme datas informadas; cria binds `AParamIni/Fim` |
| `AddParam(AParamName, AValue)` | 33 / 161 | So atribui se o parametro **ja existe**; caso contrario apenas loga |
| `ClearParams` | 34 / 169 | **Corpo vazio** (linha 171 comentada) |
| `ExecutarConsulta` | 37 / 174 | `Close` + `Open`, re-raise com log |
| `ExecutarComando` | 38 / 189 | `ExecSQL`, re-raise com log |
| `IniciarTransacao` / `ConfirmarTransacao` / `CancelarTransacao` | 41-43 / 215-240 | `StartTransaction` / `Commit` / `Rollback` na sessao, se nao estiver em transacao |
| `GetDataSource` / `GetQuery` | 46 / 203, 47 / 208 | Exposicao dos objetos internos |

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| TECH-006 | `EnableLog` nunca e chamado em nenhum construtor do projeto (todas as linhas comentadas): `C:\SiacDBManagerLogs\Banco.log` nunca e escrito por esta via | ver `Classe.DBA.Oracle.pas:76-85` |
| BUG-029 | `ClearParams` nao limpa nada; parametros de execucoes anteriores podem persistir | 169-172 |
| BUG-030 | `AddParam` depende de parametro previamente criado pelo parser do SQL; `AddDateBetween` chama `AddWhere` (que adiciona o texto) **antes** de `AddParam` - ordem correta, mas sem garantia de parse ativo | 145-158, 161-167 |
| DERIVADO | `SetSQL` nao fecha a query ativa (diferente de `AddSQL`), podendo deixar dataset inconsistente | 103-111 |

## 5. Evidencias

- `classe.BancoDados.pas:54-62` (Create), `:103-167` (builder), `:174-201` (execucao), `:215-240` (transacoes).
- `Classe.MovimentoFinanceiro.pas:423, 444, 449` - uso de transacao em lote.
