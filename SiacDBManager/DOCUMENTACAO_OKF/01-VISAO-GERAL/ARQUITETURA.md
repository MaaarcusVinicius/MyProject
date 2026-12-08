---
type: Overview
title: "ARQUITETURA - SIAC DBMANAGER"
description: "Arquitetura efetiva de 4 camadas, God Form, padrao de SQL dinamico por dicionario Oracle e fronteiras de confianca."
tags: [siac-dbmanager, 01-visao-geral, arquitetura]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: main
    resource: ../../Fontes/uViewMain.pas
    title: "Orquestrador de interface"
  - id: db
    resource: ../../Fontes/classe.BancoDados.pas
    title: "Camada de acesso a dados"
---

# ARQUITETURA - SIAC DBMANAGER

Nivel: **estrutural**. Fluxos funcionais detalhados pertencem a [FASE 4](../05-FUNCIONALIDADES/FUNC-INDEX.md).

## 1. Arquitetura efetiva (CONFIRMADO)

```mermaid
flowchart TB
  UI["uViewMain (TViewMain) - 3.070 linhas / ~420 componentes"]
  Outras["uViewlogin, uViewMensagens, uViewProgressBar,\nuViewOracleEXP, uViewOracleIMP, unit_RelCadastros,\nPrincipal, unit_empresasDados"]
  Classes["Classes de negocio (17 DOC-)\nTClasseBancoDados, TClasseLimparMovimento,\nTClasseMovimentoFinanceiro, TClasseConsultaBD,\nManagers, ScriptGenerators, TApi, TClasseEmailLogs"]
  DM["uDataModule.TDmModule (TOraSession + TOraTransaction)"]
  Oracle[(Oracle - ESQUEMA DO CLIENTE)]
  SOAP[[WebServiceSS.asmx - SOAP 1.2]]
  CLI[[cmd.exe -> exp/imp/expdp/impdp]]
  SMTP[[smtp.kinghost.net:587]]

  UI --> Outras
  UI --> Classes
  Outras --> Classes
  Classes --> DM
  Classes --> SOAP
  Classes --> CLI
  Classes --> SMTP
  DM --> Oracle
  CLI --> Oracle
```

| Camada | Unidades | Responsabilidade real |
|---|---|---|
| **Apresentacao** | `uViewMain`, `uViewlogin`, `uViewMensagens`, `uViewProgressBar`, `uViewOracleEXP`, `uViewOracleIMP`, `unit_RelCadastros`, `Principal`, `unit_empresasDados`, `unit_containerLogin` | Eventos de clique, validacao de tela, progresso, confirmacoes, e **parte da regra de negocio** (ex.: `uViewMain.pas:1678-1803` monta e executa o fluxo de troca de CNPJ) |
| **Orquestracao de caso de uso** | `uViewMain` (majoritariamente) | `ValidaAtivacaoProcedimentos`, geracao/execucao de scripts, disparo de e-mail, atualizacao de globais |
| **Dominio / servicos** | 17 classes em `Classe.*` / `classe.*` | SQL, listas protegidas, transacoes, geracao de DDL/DML, e-mail, HTTP, subprocessos |
| **Infraestrutura** | `uDataModule`, `TClasseBancoDados`, `_Biblioteca`, `VarGlobal`, `TelaAguarde` | Conexao Oracle, log (desabilitado), globais, tela de aguarde |

> **Achado arquitetural (CONFIRMADO):** nao existe separacao real entre UI e dominio. `TViewMain` contem regras de negocio (confirmacoes, globais, orquestracao de scripts, envio de e-mail) e 8 `TTabSheet` com ~420 componentes declarados (`uViewMain.pas:17-422`). Classificacao do impacto na migracao: **DERIVADO** - exige extracao explicita para Go (`internal/domain` e `internal/app`).

## 2. Padrao de implementacao dominante: SQL dinamico por dicionario

Tres familias de operacoes constroem o SQL **em runtime** consultando `COLS`/`USER_TABLES` e concatenando o valor do parametro dentro do texto SQL (sem bind no comando final):

| Familia | Unidade | SQL gerado |
|---|---|---|
| Troca de CNPJ | `classe.uScriptGeneratorTrocaEmpresas.pas:43-65`, `classe.ManagerTrocaEmpresas.pas:45-67` | `UPDATE <tabela> SET <coluna> = <novo> WHERE <coluna> = <antigo>;` para colunas `EMPRESA_ID`, `SIAC_EMPRESA_ID`, `EMPRESA_ALTERACAO` |
| Exclusao de empresa | `classe.uScriptGeneratorDeleteEmpresas.pas:35-53`, `classe.ManagerDeleteEmpresa.pas:55-73` | `DELETE FROM <tabela> WHERE <coluna> = <empresa>;` excluindo `CADASTROS`/`EMPRESAS`/`PROMOCOES`(`/FUNCIONARIOS`) |
| Desativacao de objetos | `classe.uScriptGeneratorTriggers.pas:35-43` | `ALTER TRIGGER ... DISABLE;` + `ALTER TABLE <owner>.<tabela> DISABLE CONSTRAINT <nome>;` |

O `TOraScript` resultante e executado **comando a comando** pela tela (`uViewMain.pas:1081-1087`, `1741-1748`, `1235-1242`), com `TProgressHelper` e confirmacao modal previa. Implicacao: a integridade depende inteiramente da ordem e da lista de exclusao do dicionario; **nao ha transacao** nesses fluxos (diferente de `TClasseMovimentoFinanceiro`, que usa `IniciarTransacao`/`ConfirmarTransacao`/`CancelarTransacao`).

## 3. Padrao de acesso a dados

| Elemento | Implementacao | Evidencia |
|---|---|---|
| Sessao unica | `TDmModule.orsConexao: TOraSession`, `Options.Direct := True` | `uDataModule.pas:36-54` |
| Query wrapper | `TClasseBancoDados` cria `TOraQuery` + `TDataSource`, `CachedUpdates := True` | `classe.BancoDados.pas:54-62` |
| Builder de SQL | `SetSQL` / `AddSQL` / `AddWhere` / `AddDateBetween` / `AddParam` | `classe.BancoDados.pas:103-167` |
| Transacao | delegada a `TOraSession.StartTransaction/Commit/Rollback` | `classe.BancoDados.pas:215-240` |
| Log de SQL | `Log()` grava em arquivo texto, mas **`EnableLog` nunca e chamado** (todas as linhas comentadas) | `classe.BancoDados.pas:71-101`, `Classe.DBA.Oracle.pas:76-85` |
| Multiplas consultas | cada classe cria N `TClasseBancoDados` independentes (9 em `TClasseConsultaBD`) | `Classe.DBA.Oracle.pas:65-74` |

## 4. Estado global (DERIVADO do codigo)

Variaveis declaradas **no `var` da unit `uViewMain`** (e nao em `VarGlobal.pas`):

| Variavel | Uso |
|---|---|
| `vGbl_Empresa_id`, `vGbl_RazaoSocial` | empresa selecionada; setada em `Classe.AtualizaComponentesTela.pas:65-69` |
| `vGbl_UserLogin`, `vGbl_FuncionarioId`, `vGbl_FuncionarioNome`, `vGbl_FuncionarioAtivo` | preenchidos por `Api.Base.pas:137-139` e `uViewlogin.pas:161` |
| `vGbl_FListaUsuarios`, `vGbl_UsuarioAutorizado` | lista de autorizados e flag de permissao |
| `FConsultaBD: TClasseConsultaBD` | instancia global de DBA (criada em `btn_detalhesBDClick`, nunca liberada) |
| `ViewMain`, `ViewMensagens`, `DmModule`, `form_login`, ... | singletons de form VCL |

> Em Go, esse estado precisa virar `AppState` explicito (ver [17-MIGRACAO-GO/MAPA-MIGRACAO.md](../17-MIGRACAO-GO/MAPA-MIGRACAO.md)).

## 5. Fronteiras de confianca (para a migracao)

| Fronteira | Risco confirmado | Achado |
|---|---|---|
| Cliente -> SOAP | retorno de login ignorado; `Ativo` decide o resultado | BUG-002, SEG-005 |
| UI -> SQL dinamico | concatenacao de `EMPRESA_ID`/usuario/tabela | SEG-008, SEG-010, SEG-011 |
| UI -> `cmd.exe` | senha Oracle em texto claro na linha de comando e no log | SEG-002 |
| App -> e-mail | dados da maquina e do Oracle enviados a destinatarios fixos | SEG-012 |
| Lista de usuarios no cliente | autorizacao burlavel | SEG-003, SEG-004 |

## 6. Evidencias

- `SiacDBManager.dpr:3-29` - grafo de `uses` do programa.
- `uViewMain.pas:569-584` - `uses` da implementacao (23 unidades).
- `classe.BancoDados.pas:54-62` - wrapper de query.
- `Classe.DBA.Oracle.pas:250-379` - consulta de parametros Oracle com ~30 `UNION ALL`.
- `Classe.LimparMovimento.pas:104-174` - whitelist estatica de tabelas protegidas.
