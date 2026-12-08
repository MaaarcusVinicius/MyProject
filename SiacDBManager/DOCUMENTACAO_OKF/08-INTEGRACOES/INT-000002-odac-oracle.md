---
type: Integration
title: "INT-000002 - ODAC / Oracle (acesso direto)"
description: "Acesso exclusivo ao Oracle via Devart ODAC (TOraSession/TOraQuery/TOraScript), modo Direct, sessao unica no DataModule."
id: INT-000002
tags: [siac-dbmanager, 08-integracoes, int, oracle]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: dm
    resource: ../../Fontes/uDataModule.pas
    title: "uDataModule.pas (36-72)"
  - id: db
    resource: ../../Fontes/classe.BancoDados.pas
    title: "classe.BancoDados.pas"
---

# INT-000002 - ODAC / Oracle (acesso direto)

## 1. Configuracao

| Item | Valor |
|---|---|
| Biblioteca | Devart ODAC (pacotes `odac290`, `odacvcl290`, `dac290`, `dacvcl290` no `.dproj`) |
| Componentes | `TOraSession`, `TOraQuery`, `TOraScript`, `TOraDataSource`, `TOraTransaction` (declarado, nao usado) |
| Sessao | `DmModule.orsConexao` - **unica**, criada no `.dpr:49` |
| Modo | `orsConexao.Options.Direct := True` (`uDataModule.pas:43`) - conexao sem Oracle Client completo |
| Parametros | usuario/senha/servidor vindos dos `TEdit` da tela (sem arquivo de configuracao) |
| Transacao | `TOraSession.StartTransaction/Commit/Rollback` via `TClasseBancoDados` |
| SQL | majoritariamente dinamico, montado em runtime |

## 2. Padrao de uso

- `TClasseBancoDados` cria um `TOraQuery` + `TDataSource` por instancia; cada classe de dominio cria varias instancias (9 em `TClasseConsultaBD`, 2 em `TConsultaEmpresa`, 2 em `TClasseMovimentoFinanceiro`).
- `TOraScript` executa os scripts gerados (`DELETE`/`UPDATE`/`ALTER`/`CREATE USER`).
- Consultas diretas com `TOraQuery` tambem existem em `Classe.funcoes.pas` (`fnc_contar_registros_tabela`, `fnc_proximo_codigo`), `uViewOracleEXP/IMP` (`DBA_USERS`, `DBA_DIRECTORIES`) e `unit_RelCadastros` (`qry_relCadastros`).

## 3. Sintaxe Oracle legada (CONFIRMADO)

`(+)` para outer join, `ROWNUM = 1`, `NVL`, `TRUNC`, `||`, `ROWID`, `USER_TABLES`/`COLS`, `V$`/`DBA_*`. Ver [MODELO-DADOS](../07-BANCO-DE-DADOS/MODELO-DADOS.md).

## 4. Achados

| ID | Achado |
|---|---|
| TECH-016 | Excecao de conexao engolida em `ConectarBd` |
| SEG-002 | `orsConexao.Password` reutilizado em texto claro em comandos CLI |
| SEG-010/011 | SQL dinamico concatenado sem bind no comando final |
| BUG-029 | `ClearParams` vazio; `AddParam` so funciona se o parametro ja existir |
| NAO ACESSIVEL | Versao do Oracle, privilegios, schema real, PK/FK |

## 5. Alternativas para Go / Golang (PROPOSTA)

Ver [17-MIGRACAO-GO/EQUIVALENCIAS-TECNOLOGICAS.md](../17-MIGRACAO-GO/EQUIVALENCIAS-TECNOLOGICAS.md): **`sijms/go-ora/v2`** (driver 100% Pure Go para `database/sql`) replica diretamente o `Options.Direct := True` do ODAC **sem exigir Oracle Client/Instant Client**. `godror/godror` (ODPI-C) fica disponivel como alternativa caso deseje usar cliente nativo (decisao D2).
