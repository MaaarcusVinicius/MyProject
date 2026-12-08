---
type: Overview
title: "DIAGRAMAS - SIAC DBMANAGER"
description: "Oito diagramas Mermaid construidos a partir de evidencias em .dpr, .pas, .dproj e .dfm (inicializacao, camadas, conexao, scripts, limpeza, financeiro, e-mail, migracao)."
tags: [siac-dbmanager, 01-visao-geral, diagramas]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fontes
    resource: ../../Fontes/
    title: "Codigo-fonte analisado"
---

# DIAGRAMAS - SIAC DBMANAGER

Todos os diagramas foram construidos a partir de evidencias em `.dpr`, `.pas`, `.dproj` e `.dfm`. Diagramas de fluxo funcional detalhados estao na [FASE 4](../05-FUNCIONALIDADES/FUNC-INDEX.md).

## 1. Inicializacao (`SiacDBManager.dpr`)

```mermaid
sequenceDiagram
    participant OS as Windows
    participant App as Application
    participant L as Tform_login
    participant W as TViewMain
    participant M as TViewMensagens
    participant A as TFormTelaAguarde
    participant D as TDmModule

    OS->>App: executa SiacDBManager.exe
    App->>App: Initialize / MainFormOnTaskbar
    App->>L: Create(nil) + ShowModal
    L->>L: SIAC_CriptografarSenha + TApi.Post (SOAP)
    L-->>App: ModalResult = mrOk
    App->>L: Hide + Free
    App->>W: CreateForm(TViewMain)
    App->>M: CreateForm(TViewMensagens)
    App->>A: CreateForm(TFormTelaAguarde)
    App->>D: CreateForm(TDmModule)
    App->>App: Run
    W->>W: FormShow (PageControl.ActivePageIndex := 2)
```

> `DmModule` e criado **depois** de `TViewMain`, mas `FormShow` nao abre conexao: a conexao so ocorre em `BtConectarClick`.

## 2. Camadas e dependencias

```mermaid
flowchart LR
  subgraph UI["Apresentacao VCL"]
    VM[uViewMain]
    VL[uViewlogin]
    VOE[uViewOracleEXP]
    VOI[uViewOracleIMP]
    VMG[uViewMensagens]
    VPB[uViewProgressBar]
    RC[unit_RelCadastros]
    PR[Principal / unit_empresasDados]
  end
  subgraph DOM["Dominio"]
    CB[TClasseBancoDados]
    CL[TClasseLimparMovimento]
    CF[TClasseMovimentoFinanceiro]
    CD[TClasseConsultaBD]
    MD[TManagerDeleteEmpresa]
    MT[TManagerTrocaEmpresa]
    SG[3 ScriptGenerators]
    API[TApi]
    EM[TClasseEmailLogs]
    ORE[TOracleExp]
    ORI[TOracleImpExp]
  end
  subgraph INF["Infraestrutura"]
    DM[TDmModule / TOraSession]
    FUN[Classe.funcoes]
    ACT[Classe.AtualizaComponentesTela]
    PH[TProgressHelper]
    BIB[_Biblioteca / VarGlobal / TelaAguarde]
  end
  VM --> DOM
  VOE --> ORE
  VOI --> ORI
  DOM --> DM
  VM --> FUN
  VM --> ACT
  DOM --> PH
```

## 3. Conexao Oracle

```mermaid
sequenceDiagram
    participant U as Tecnico
    participant V as TViewMain.BtConectarClick
    participant D as TDmModule
    participant S as TOraSession
    participant Q as qryEmpresas (DFM)
    U->>V: usuario + senha + servidor
    V->>V: valida 3 campos nao vazios (2384-2412)
    V->>D: ConectarBd(user, password, server)
    D->>S: Username/Password/Server + Options.Direct := True + Connected := True
    S-->>D: conectado (ou excecao silenciosa -> False)
    D-->>V: Boolean
    alt sucesso
        V->>Q: Open (SELECT EMPRESAS + 5 subconsultas de contagem)
        V->>V: CtrlBotoes(True) + mensagem + imagem de conexao
    else falha
        V->>V: mensagem de erro + CtrlBotoes(False)
    end
```

## 4. Geracao e execucao de scripts dinamicos (troca/exclusao de empresa)

```mermaid
flowchart TD
  A[Usuario aciona Troca/Exclusao] --> B[ValidaAtivacaoProcedimentos]
  B --> C{empresa selecionada e conexao ativa?}
  C -- nao --> D[mensagem + redireciona para aba]
  C -- sim --> E[Manager.Gerar com CNPJ/EMPRESA_ID entre aspas]
  E --> F[SELECT em COLS + USER_TABLES monta UPDATE/DELETE como texto]
  F --> G[TOraScript.SQL recebe N linhas]
  G --> H[Preview no ProgressBar]
  H --> I[fnc_criar_menssagem confirma acao irreversivel]
  I --> J[loop: OraScript.SQL.Text := Scripts i; Execute]
  J --> K[mensagem de sucesso + Email.EnviarLogOperacao]
  K --> L[opcional: salva .txt em C:\\SiacDBManagerLogs]
```

## 5. Limpeza de movimento (analise + TRUNCATE)

```mermaid
flowchart TD
  A[btn_analisarExcluirMovimentoClick] --> B[ExecutarAnaliseTabelas]
  B --> C[GerarListaTabelasProtegidas - lista estatica]
  B --> D[CarregarTodasTabelasBanco - USER_TABLES]
  B --> E[GerarListaTabelasDeletaveis = todas - protegidas - personalizadas]
  E --> F[CarregarTabelasComDados - UNION ALL de COUNT * por tabela]
  F --> G[ClientDataSet com TABELA/QTD_LINHAS/TIPO_ITEM -> DBGrid]
  G --> H[btn_excluirMovimentoClick]
  H --> I[confirmacao modal]
  I --> J[TRUNCATE TABLE nome para cada linha do grid]
  J --> K[Email.EnviarLogOperacao 'Limpeza da Base de Dados']
```

## 6. Financeiro (consulta -> acao em lote)

```mermaid
sequenceDiagram
    participant U as Tecnico
    participant V as TViewMain
    participant F as TClasseMovimentoFinanceiro
    participant Q as TOraQuery
    participant DB as Oracle
    U->>V: Processar (filtros: tipo conta/status/periodo)
    V->>F: CarregarMovimentoFinanceiro(...)
    F->>Q: SELECT FINANCEIRO + CADASTROS (+) com WHERE dinamico
    Q->>DB: executa
    DB-->>V: grid com ROWID, DOCUMENTO_ID, PEDIDO_ID, ...
    U->>V: Excluir ou Alterar Titulos
    V->>F: ExcluirRegistrosFinanceiro / AplicarAlteracoesEmLote
    F->>DB: IniciarTransacao
    loop cada ROWID
        F->>DB: DELETE FINANCEIRO_FLUXO; DELETE FINANCEIRO / UPDATE FINANCEIRO
    end
    F->>DB: ConfirmarTransacao (ou CancelarTransacao)
    V->>V: Email.EnviarLogOperacao(...)
```

## 7. Exportacao/Importacao de dump

```mermaid
sequenceDiagram
    participant U as Tecnico
    participant V as TViewOracleEXP/IMP
    participant C as TOracleExp / TOracleImpExp
    participant W as WinAPI CreateProcess
    participant CMD as cmd.exe /K
    participant ORA as exp/imp/expdp/impdp
    U->>V: define arquivo, schema, alias TNS, tabelas
    V->>C: GetTnsAliases (tnsnames.ora / ORACLE_HOME)
    V->>V: monta CmdPreview (com senha em texto claro)
    V->>V: AppendToFile(LogFileSIAC, cabecalho + CmdPreview)
    U->>V: confirma preview
    V->>W: ExecutarComandoVisivel(CmdPreview)
    W->>CMD: CREATE_NEW_CONSOLE
    CMD->>ORA: executa ferramenta Oracle
    V->>V: AppendToFile(rodape) + ShowMessage
```

## 8. Mapa de migracao para Go / Golang (PROPOSTA)

```mermaid
flowchart LR
  Delphi[uViewMain.pas 3.070 linhas] --> GoUI[internal/ui + internal/app (Wails/Fyne ou Bubbletea)]
  DB[TClasseBancoDados] --> GoDB[internal/db - database/sql + go-ora/v2 Pure Go]
  Scripts[ScriptGenerators + Managers] --> GoSQL[internal/domain/scripts.go - builder tipado + bind]
  Limpar[TClasseLimparMovimento] --> GoClean[internal/domain/cleanup.go - whitelist explicita]
  Fin[TClasseMovimentoFinanceiro] --> GoFin[internal/domain/finance.go - transacoes sql.Tx]
  SOAP[TApi + SIAC_CriptografarSenha] --> GoAuth[internal/infra/soap_auth.go - net/http + encoding/xml]
  SMTP[TClasseEmailLogs] --> GoLog[internal/infra/notify_smtp.go - log/slog + crypto/tls]
  CLI[TOracleExp/ImpExp] --> GoCLI[internal/infra/oracle_cli.go - exec.CommandContext]
  FR[FastReport .fr3] --> GoRep[internal/infra/report.go - maroto PDF + excelize XLSX]
```

> Diagrama 8 e **PROPOSTA** (status draft): descreve uma divisao possivel de pacotes Go, nao comportamento do legado. Detalhes em [17-MIGRACAO-GO](../17-MIGRACAO-GO/index.md).
