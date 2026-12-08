---
type: Defect Register
title: "BUGS, DIVIDA TECNICA E CONFIGURACAO - SIAC DBMANAGER"
description: "Registro consolidado de 46 BUG, 29 TECH e 11 CFG confirmados por leitura estatica, com arquivo+linha e impacto na migracao."
tags: [siac-dbmanager, 15-pendencias, bugs]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fontes
    resource: ../../Fontes/
    title: "28 unidades .pas + .dproj + .dfm"
---

# BUGS, DIVIDA TECNICA E CONFIGURACAO

> **Regra:** nenhum item abaixo foi observado em execucao. Todos sao **CONFIRMADO** por leitura de codigo. Onde o efeito em runtime e inferido, esta marcado como DERIVADO no documento de origem. Nenhum arquivo do legado foi alterado.

## 1. BUG (46 itens: `BUG-001`..`BUG-047`, sem `BUG-015`, mais `BUG-034b`)

| ID | Titulo | Evidencia |
|---|---|---|
| 001 | `fnc_proximo_codigo` usa `QryConsulta` antes de `Create` (AV) e contem credenciais literais | `Classe.funcoes.pas:190-195` |
| 002 | Resultado `<LoginTecnicoArqBaseResult>` descartado; `<Ativo>` decide o login | `Api.Base.pas:105-154` |
| 003 | `FURL` mutado e acumula sufixos em `Get/GetFile/Put` | `Api.Base.pas:42,66,175` |
| 004 | `TMemoryStream` de `GetFile` nunca liberado | `Api.Base.pas:74` |
| 005 | `FBancoUpdate` nunca instanciado, mas usado em `AtualizarEmpresaStatus` | `Classe.DBA.Oracle.pas:71,590` |
| 006 | `ExecutarKillSession` sobrescreve `DISCONNECT` com `KILL` e usa o wrapper errado | `Classe.DBA.Oracle.pas:462-466` |
| 007 | `DROP USER` concatena nome sem validacao | `Classe.DBA.Oracle.pas:449` |
| 008 | Whitelist com 3 nomes com espaco a direita e 4 duplicatas | `Classe.LimparMovimento.pas:109-172` |
| 009 | `IndexOf` sem `UpperCase/Trim`; lista personalizada ignorada na contagem | `Classe.LimparMovimento.pas:398` |
| 010 | `TClientDataSet`/`TDataSource` locais nunca liberados | `Classe.LimparMovimento.pas:457-500` |
| 011 | `FConsulta` usado sem checagem de nil | `Classe.LimparMovimento.pas:597,664` |
| **012** | `TransferirFuncionarios` tem `AND C.EMPRESA_ID IS NULL` (nunca atualiza) | `classe.ManagerDeleteEmpresa.pas:148` |
| 013 | `if ... then` sem `begin/end` (2 geradores/managers); `Create` ignora `AConnection` | `ManagerTrocaEmpresas.pas:86-88`, `ManagerDeleteEmpresa.pas:45` |
| 014 | `SaveToFile` em `C:\SiacDBManagerLogs\` sem `ForceDirectories` | `ManagerTrocaEmpresas.pas:101` |
| 016 | `FConsultaBD` criado e nunca liberado; `btn_bindsOracleClick` sem `Assigned` | `uViewMain.pas:1274,1301,2017` |
| 017 | `ConsultaFinan.Free` comentado | `uViewMain.pas:1618` |
| 018 | `if BtnCancel.ModalResult = mrOk` (condicao impossivel) | `uViewMain.pas:2284` |
| 019 | `TotalLinhas` nao inicializado; `EnableControls` nao chamado no early-exit | `uViewMain.pas:2667-2695` |
| 020 | `AlternaSplitViewClose` abre e `AlternaSplitViewOpen` fecha (nomes invertidos) | `uViewMain.pas:2351-2379` |
| 021 | `Delete(IndexOf(...))` sem checar `-1` (IMP/EXP); texto de exemplo `TABELA1..4` entra na whitelist | `uViewOracleIMP.pas:405`, `uViewMain.pas:2254-2259` |
| 022 | Pares de handlers duplicados em `uViewOracleEXP` | `uViewOracleEXP.pas:145-274,417-460` |
| 023 | Caminho escolhido no seletor substituido por `EXPORT_<U>.dmp` | `uViewOracleEXP.pas:610` |
| 024 | Senha da sessao usada para exportar outro schema | `uViewOracleEXP.pas:620,636` |
| 025 | `EnviarLog` v1 inteiro comentado (~150 linhas) | `Classe.EmailLogs.pas:86-235` |
| 026 | `chk_UtilizarImpDPClick` remove item sem checar `-1` | `uViewOracleIMP.pas:155` |
| 027 | `Executar` dos Managers nao e usado pela tela | `ManagerDeleteEmpresa.pas:193`, `ManagerTrocaEmpresas.pas:115` |
| **028** | `TfrmPrincipal`/`Tform_empresaDados` nunca instanciados; `FormClose` usa global nil | `SiacDBManager.dpr`, `unit_empresasDados.pas:350` |
| 029 | `ClearParams` vazio; modal de mensagem nao liberado explicitamente | `classe.BancoDados.pas:169`, `Classe.funcoes.pas:60` |
| 030 | `AddParam` so funciona se o parser ja criou o parametro | `classe.BancoDados.pas:161-167` |
| 031 | Comentario SQL `'-- Filtro de data desativado'` inserido na query | `Classe.MovimentoFinanceiro.pas:325` |
| **032** | `TRUNCATE` (DDL) dentro de transacao: rollback ineficaz | `Classe.MovimentoFinanceiro.pas:597-607` |
| 033 | Loop de exclusao filtrada deleta no mesmo dataset que itera | `Classe.MovimentoFinanceiro.pas:626-670` |
| 034 | `DetectarFerramentaOracle` de EXP exige `exp.exe` mesmo com `expdp` | `Classe.OracleExp.pas:179-180` |
| 034b | `while Contains('\\\\')` compara 4 barras literais | `Classe.OracleImp.pas:210` |
| 035 | `FOraclePath`/`GetOracleBinPath` declarados e nunca usados | `Classe.OracleExp.pas:13,226`, `Classe.OracleImp.pas:13,146` |
| 036 | `GetTnsAliases` duplicado (~109 linhas) entre EXP e IMP | `Classe.OracleExp.pas:241-349`, `Classe.OracleImp.pas:277-385` |
| 037 | `DBA_CONSTRAINTS.OWNER = :vUSER` usa texto digitado na UI | `uScriptGeneratorTriggers.pas:43`, `uViewMain.pas:1204` |
| 038 | Fluxos de troca/exclusao/desativacao **sem transacao** | `uViewMain.pas:1081,1235,1741` |
| 039 | Query da tela legada conta `CADASTROS` globalmente | `Principal.pas:118` |
| 040 | Valida 14 digitos mas grava CNPJ **com mascara** | `uViewMain.pas:1688,1694,1714` |
| 041 | `FConsultaBD.CarregarUsuarios` sem garantia de instancia | `uViewMain.pas:1015` |
| 042 | `FormCreate` do relatorio abre query sem checar conexao | `unit_RelCadastros.pas:76-78` |
| 043 | Remocao do ultimo `UNION ALL` por posicao fixa, fragil com quebra de linha | `Classe.LimparMovimento.pas:406-407` |
| 044 | `img_icone.Picture.LoadFromFile` sem `FileExists` | `uViewMensagens.pas:84` |
| 045 | `AddParam('pDataIni')` logo apos `AddSQL`, dependendo de parse previo | `Classe.MovimentoFinanceiro.pas:279-280` |
| 046 | Updates em lote capturam excecoes sem relancar: transacao confirma mesmo com falha | `Classe.MovimentoFinanceiro.pas:348,367,404` |
| 047 | `ExcluirCreditosFinanceiro` com filtro sem `try..except` externo | `Classe.MovimentoFinanceiro.pas:580-677` |

## 2. TECH (29 itens, `TECH-002`..`TECH-032`)

| ID | Titulo | Evidencia |
|---|---|---|
| 002 | Versao do binario (`1.0.0.0`) diverge da UI (`1.1.5.3 R08`) | `.dproj` vs `uViewMain.pas:1810` |
| 003 | 5 unidades ausentes do `.dproj`; 2 forms nunca instanciados | `.dproj` vs `.pas` |
| 004 | DFMs gigantes por bitmaps embutidos (1,77 MB / 1,56 MB) | estrutura fisica |
| 005 | 2 `.exe` + 2 `.dll` versionados | `Win32\`, `Dll Email\` |
| 006 | `EnableLog` nunca chamado: `Banco.log` nunca escrito | `Classe.DBA.Oracle.pas:76-85` |
| 007 | God Form: 3.070 linhas, ~420 componentes, regra de negocio na UI | `uViewMain.pas` |
| 009 | FireDAC/MySQL em `uses` sem uso | 4 unidades |
| 010 | Textos divergentes de "nenhuma empresa selecionada" | `Classe.AtualizaComponentesTela.pas:56,85` |
| 011 | `Api.Free` fora do `finally`; comportamento de UI por arrays posicionais; `ModalResult` ignorado | `uViewlogin.pas:179`, `Classe.MovimentoFinanceiro.pas:145`, `.dpr` |
| 012 | Overlay translucido com `Enabled := True` nao bloqueia | `uViewProgressBar.pas:46` |
| 014 | `EnsureEventBindings` religa eventos manualmente | `uViewMain.pas:588-599` |
| 015 | Caminhos absolutos `C:\...` | varios |
| 016 | Excecoes de conexao/DDL engolidas | `uDataModule.pas:48`, `uViewMain.pas:3013` |
| 017 | `MakeRounded` aplicado apos `ShowModal` | `uViewMain.pas:1484,1497` |
| 018 | 5 funcoes de `Classe.funcoes` sem uso | varredura |
| 019 | 4 handlers de teste/debug | `uViewMain.pas:1580,1668,1673,2221` |
| 020 | `btn_inserirTabelasExcecaoClick` comentado (52 linhas) | `uViewMain.pas:1524-1575` |
| 021 | `UsuarioAutorizado`/`GetFListaUsuarios` sem chamada | `uViewlogin.pas` |
| 022 | Sucesso incondicional sem `RowsAffected` | `uViewMain.pas:1414,1450` |
| 023 | Outer join `(+)` e `ROWNUM=1` sem ordem | `Classe.DBA.Oracle.pas:583` |
| 024 | Cada acao DBA cria nova `TClasseConsultaBD` | `uViewMain.pas:2746,2758` |
| 025 | `AdicionarTabelaPersonalizada` sem chamada | `uViewOracleEXP.pas:882` |
| 026 | `StartTime` medido e nao usado | `uViewOracleIMP.pas:618` |
| 027 | Exports PDF/XLSX declarados e nao usados | `unit_RelCadastros.dfm` |
| 028 | Rotulos prefixo/sufixo invertidos entre tela e classe | `uViewMain.pas:1467` vs `Classe.MovimentoFinanceiro.pas:392` |
| 029 | SQL de parametros com ~30 `UNION ALL` e sort duplo | `Classe.DBA.Oracle.pas:378-379` |
| 030 | `IniciarProcesso`/`FinalizarProcesso` sem chamada | `uViewProgressBar.pas:89-109` |
| 031 | `unit_containerLogin` e esqueleto de 24 linhas | integral |
| 032 | `CustomSort` com funcao local `stdcall` | `Classe.DBA.Oracle.pas:231-246` |

## 3. CFG (11 itens, `CFG-001`..`CFG-011`)

| ID | Titulo | Evidencia |
|---|---|---|
| 001 | `C:\SiacDBManagerLogs\Banco.log` | `Classe.ConsultaEmpresa.pas:55` |
| 002 | Sem arquivo de configuracao de conexao | varredura |
| 003 | Scripts `.txt` em `C:\SiacDBManagerLogs\` (tela principal) | `uViewMain.pas` |
| 004 | Scripts `.txt` em `C:\` (tela legada) | `unit_empresasDados.pas` |
| 005 | Dois padroes de caminho para `sqlExportObjetos.txt` | geradores vs managers |
| 006 | Pasta `Arquivos\icones\` incompleta no build Debug | `Win32\Debug\Arquivos\icones\` |
| 007 | `.fr3` esperado ausente (so `Old_...`) | `unit_RelCadastros.pas:63` |
| 008 | `DCC_HppOutput` com caminho de maquina do desenvolvedor | `.dproj` |
| 009 | `CREATE USER` sem clausula `IDENTIFIED BY` | `uViewMain.dfm:13696` |
| 010 | Destinatario de debug com email pessoal comentado | `Classe.EmailLogs.pas:62` |
| 011 | Dependencia de `TNS_ADMIN`/`ORACLE_HOME`/`DBA_DIRECTORIES` | `Classe.OracleExp/Imp.pas` |

## 4. Decisao necessaria (D5)

O solicitante deve decidir se a migracao Go **replica fielmente** estes defeitos ou **corrige** cada um. Recomendacao (PROPOSTA): corrigir todos os `SEG-*`, `BUG-001/002/006/008/012/032/038/040` e `CFG-*`, e manter apenas a semantica de negocio (RN) intacta. Ver [17-MIGRACAO-GO/RISCOS-E-DECISOES.md](../17-MIGRACAO-GO/RISCOS-E-DECISOES.md).
