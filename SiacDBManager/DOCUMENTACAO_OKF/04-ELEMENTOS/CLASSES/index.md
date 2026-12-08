# 04-ELEMENTOS/CLASSES

## Entity / Controller / Integration

* [DOC-000001 - TApi](DOC-000001-tapi.md) - Cliente HTTP/SOAP (`THTTPClient`), usado no login tecnico.
* [DOC-000002 - TClasseAtualizaComponentesTela](DOC-000002-tclasseatualizacomponentestela.md) - Atualiza DBGrid e variaveis globais da empresa selecionada.
* [DOC-000003 - TClasseBancoDados](DOC-000003-tclassebancodados.md) - Wrapper de `TOraQuery`, builder de SQL e transacoes.
* [DOC-000004 - TConsultaEmpresa](DOC-000004-tconsultaempresa.md) - `EMPRESAS` + `CIDADES` e atualizacao de `STATUS`.
* [DOC-000005 - TClasseConsultaBD](DOC-000005-tclasseconsultabd.md) - Versao, start, sessoes, tablespaces, usuarios, parametros, DROP/KILL.
* [DOC-000006 - TClasseEmailLogs](DOC-000006-tclasseemaillogs.md) - SMTP KingHost, HTML de log e credencial hardcoded.
* [DOC-000007 - TClasseLimparMovimento](DOC-000007-tclasselimparmovimento.md) - Whitelist de tabelas, contagem e TRUNCATE em lote.
* [DOC-000008 - TManagerDeleteEmpresa](DOC-000008-tmanagerdeleteempresa.md) - DELETE dinamico + transferencias + EMPRESA_PADRAO.
* [DOC-000009 - TManagerTrocaEmpresa](DOC-000009-tmanagertrocaempresa.md) - UPDATE dinamico para troca de CNPJ.
* [DOC-000010 - TClasseMovimentoFinanceiro](DOC-000010-tclassemovimentofinanceiro.md) - Consulta, alteracao em lote, exclusao de titulos e creditos.
* [DOC-000011 - TOracleExp](DOC-000011-toracleexp.md) - Detecta exp/expdp, seleciona destino, executa comando visivel.
* [DOC-000012 - TOracleImpExp](DOC-000012-toracleimpexp.md) - Detecta imp/impdp, seleciona dump, le TNSNAMES.
* [DOC-000013 - TProgressHelper](DOC-000013-tprogresshelper.md) - Wraper de `TfrmProgressBar`.
* [DOC-000014 - TScriptGeneratorDeleteEmpresas](DOC-000014-tscriptgeneratordeleteempresas.md) - Gerador legado de DELETE por empresa.
* [DOC-000015 - TScriptGeneratorTriggers](DOC-000015-tscriptgeneratortriggers.md) - Desativa triggers e constraints do owner.
* [DOC-000016 - TScriptGeneratorTrocaEmpresa](DOC-000016-tscriptgeneratortrocaempresa.md) - Gerador legado de UPDATE por CNPJ.
* [DOC-000017 - TDmModule](DOC-000017-tdmmodule.md) - `TOraSession` + `TOraTransaction`, conexao Direct.
