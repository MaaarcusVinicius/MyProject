---
type: Index
title: "INDICE GERAL - SIAC DBMANAGER"
description: "Indice navegavel de todos os conceitos do bundle: projeto, elementos, funcionalidades, regras, banco, integracoes, telas e auditoria."
tags: [siac-dbmanager]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fontes
    resource: ../Fontes/
    title: "Diretorio de codigo-fonte Delphi analisado"
---

# INDICE GERAL - SIAC DBMANAGER

**Base documental extraida por engenharia reversa estatica** · **Data:** 2026-11-23 · **Fases concluidas:** 8 de 8 (mapeamento).

---

## 1. Ponto de partida

| Documento | Conteudo |
|---|---|
| [README](README.md) | escopo, regras, classificacao das informacoes, como retomar |
| [STATUS-ANALISE](STATUS-ANALISE.md) | estado, cobertura, identificadores usados, bloqueadores, decisoes D1-D8 |
| [COBERTURA](12-INVENTARIO/COBERTURA-ANALISE.md) | numeros reais de cobertura por fase |

## 2. Visao geral e arquitetura

| Documento | Conteudo |
|---|---|
| [VISAO-GERAL](01-VISAO-GERAL/VISAO-GERAL.md) | o que e o sistema, modulos aparentes, superficie de integracao |
| [ARQUITETURA](01-VISAO-GERAL/ARQUITETURA.md) | camadas efetivas, God Form, fluxo de dados, padrao de script dinamico |
| [TECNOLOGIAS](01-VISAO-GERAL/TECNOLOGIAS.md) | Delphi/VCL, ODAC 290, Indy, FastReport 29, ACBr, FireDAC |
| [ESTRUTURA-SOLUCAO](01-VISAO-GERAL/ESTRUTURA-SOLUCAO.md) | `.dpr` linha a linha, `.dproj`, 23 `DCCReference`, 5 unidades implicitas |
| [DIAGRAMAS](01-VISAO-GERAL/DIAGRAMAS.md) | 8 diagramas Mermaid (inicializacao, camadas, conexao, limpeza, scripts, e-mail) |

## 3. Projeto (1)

| ID | Projeto | Documento |
|---|---|---|
| PROJ-0001 | SiacDBManager | [abrir](02-PROJETOS/PROJ-0001-SiacDBManager.md) |

## 4. Modulos (FASE 2)

Os 8 modulos aparentes estao consolidados em [INDICE-MODULOS](03-MODULOS/INDICE-MODULOS.md), com o vinculo de cada um para `FUNC`, `RN`, classes, tabelas e telas. Decisao de escopo: sem `MOD-` individuais.

## 5. Elementos tecnicos (FASE 3)

| Documento | Conteudo |
|---|---|
| [INDICE-ELEMENTOS](04-ELEMENTOS/INDICE-ELEMENTOS.md) | indice dos elementos documentados |
| [CLASSES/](04-ELEMENTOS/CLASSES/index.md) | **17 classes/DataModules** - `DOC-000001` a `DOC-000017` |
| [COMPONENTES/](04-ELEMENTOS/COMPONENTES/index.md) | **7 analises** de unidades e subsistemas |
| [ANALISE-Classe.funcoes](04-ELEMENTOS/COMPONENTES/ANALISE-Classe.funcoes.md) | 15 funcoes utilitarias, cifra SIAC, validacoes |
| [ANALISE-ScriptGenerators](04-ELEMENTOS/COMPONENTES/ANALISE-ScriptGenerators.md) | 3 geradores de SQL dinamico por dicionario Oracle |
| [ANALISE-Managers](04-ELEMENTOS/COMPONENTES/ANALISE-Managers.md) | 2 managers (delete/troca de empresa) |
| [ANALISE-Api.Base](04-ELEMENTOS/COMPONENTES/ANALISE-Api.Base.md) | HTTP/SOAP `THTTPClient` |
| [ANALISE-OracleExpImp](04-ELEMENTOS/COMPONENTES/ANALISE-OracleExpImp.md) | execucao de `cmd.exe` via `CreateProcess` |
| [ANALISE-uViewMain](04-ELEMENTOS/COMPONENTES/ANALISE-uViewMain.md) | orquestrador de 3.070 linhas |
| [ANALISE-Permissoes](04-ELEMENTOS/COMPONENTES/ANALISE-Permissoes.md) | login, lista de autorizados, `vGbl_UsuarioAutorizado` |
| [INVENTARIO-ELEMENTOS](12-INVENTARIO/INVENTARIO-ELEMENTOS.md) | contagem de classes, funcoes, eventos, componentes |

## 6. Funcionalidades (FASE 4)

| Documento | Conteudo |
|---|---|
| [FUNC-INDEX](05-FUNCIONALIDADES/FUNC-INDEX.md) | indice, mapa de dependencia e cobertura |
| FUNC-000001..000018 | login SOAP, conexao, empresas, troca/exclusao de empresa, DBA Oracle, exp/imp, limpeza, financeiro, creditos, relatorio, e-mail, permissoes |

Indice completo: [FUNC-INDEX](05-FUNCIONALIDADES/FUNC-INDEX.md).

## 7. Regras de negocio (FASE 4)

| ID | Regra | Documento |
|---|---|---|
| RN-000001 | Empresa selecionada + conexao ativa | [abrir](06-REGRAS-DE-NEGOCIO/RN-000001-pre-condicoes.md) |
| RN-000002 | Lista estatica de tabelas protegidas | [abrir](06-REGRAS-DE-NEGOCIO/RN-000002-tabelas-protegidas.md) |
| RN-000003 | Tabelas deletaveis = USER_TABLES - protegidas | [abrir](06-REGRAS-DE-NEGOCIO/RN-000003-tabelas-deletaveis.md) |
| RN-000004 | SQL dinamico de contagem de linhas | [abrir](06-REGRAS-DE-NEGOCIO/RN-000004-contagem-linhas.md) |
| RN-000005 | Confirmacao modal obrigatoria | [abrir](06-REGRAS-DE-NEGOCIO/RN-000005-confirmacao.md) |
| RN-000006 | Troca de CNPJ (14 digitos) | [abrir](06-REGRAS-DE-NEGOCIO/RN-000006-troca-cnpj.md) |
| RN-000007 | DELETE dinamico por empresa + EMPRESA_PADRAO | [abrir](06-REGRAS-DE-NEGOCIO/RN-000007-exclusao-empresa.md) |
| RN-000008 | Transferencia de cadastros/funcionarios | [abrir](06-REGRAS-DE-NEGOCIO/RN-000008-transferencia.md) |
| RN-000009 | Desativacao de triggers/constraints | [abrir](06-REGRAS-DE-NEGOCIO/RN-000009-desativar-objetos.md) |
| RN-000010 | Criacao de usuario Oracle | [abrir](06-REGRAS-DE-NEGOCIO/RN-000010-criar-usuario.md) |
| RN-000011 | Cifra SIAC da senha + login SOAP | [abrir](06-REGRAS-DE-NEGOCIO/RN-000011-login-siac.md) |
| RN-000012 | Autorizacao por lista de 9 usuarios | [abrir](06-REGRAS-DE-NEGOCIO/RN-000012-permissoes.md) |
| RN-000013 | Filtros de titulos financeiros | [abrir](06-REGRAS-DE-NEGOCIO/RN-000013-filtros-financeiro.md) |
| RN-000014 | Alteracao em lote de titulos | [abrir](06-REGRAS-DE-NEGOCIO/RN-000014-alteracao-titulos.md) |
| RN-000015 | Exclusao de titulos e creditos | [abrir](06-REGRAS-DE-NEGOCIO/RN-000015-exclusao-financeira.md) |
| RN-000016 | Parametros Oracle, logs e auditoria | [abrir](06-REGRAS-DE-NEGOCIO/RN-000016-parametros-e-logs.md) |

## 8. Banco de dados (FASE 5)

| Documento | Conteudo |
|---|---|
| [MODELO-DADOS](07-BANCO-DE-DADOS/MODELO-DADOS.md) | 13 objetos/tabelas mapeados no codigo, lacunas de schema |
| [INVENTARIO-BANCO](07-BANCO-DE-DADOS/INVENTARIO-BANCO.md) | inventario de objetos por origem de evidencia |
| [OBJETOS-PLSQL](07-BANCO-DE-DADOS/OBJETOS-PLSQL.md) | NAO ACESSIVEL - nao ha PL/SQL no repositorio |
| [TABELAS/](07-BANCO-DE-DADOS/TABELAS/index.md) | 13 dicionarios `DAD-` |
| [TABELAS-CATALOGO.csv](07-BANCO-DE-DADOS/TABELAS-CATALOGO.csv) | catalogo de 13 objetos + origem |

## 9. Integracoes (FASE 7)

| Documento | Conteudo |
|---|---|
| [INTEGRACOES-INDEX](08-INTEGRACOES/INTEGRACOES-INDEX.md) | indice + limitacoes de contrato |
| INT-000001..000006 | SOAP, ODAC/Oracle, CLI exp/imp, SMTP, FastReport, TNSNAMES |

## 10. Interfaces visuais (FASE 6)

| Documento | Conteudo |
|---|---|
| [NAVEGACAO-DESKTOP](09-INTERFACES-VISUAIS/MENUS-E-NAVEGACAO/NAVEGACAO-DESKTOP.md) | mapa de navegacao, 8 abas, 6 SplitViews |
| [FORMULARIOS/](09-INTERFACES-VISUAIS/FORMULARIOS/index.md) | 12 `FORM-` (11 `.dfm` + formularios dinamicos) |

**Cobertura:** 11 de 11 `.dfm` documentados por leitura do `.pas`/`.dfm`; **0 capturas de tela** no repositorio.

## 11. Configuracoes e seguranca

| Documento | Conteudo |
|---|---|
| [CONFIGURACOES](10-CONFIGURACOES-E-SEGURANCA/CONFIGURACOES.md) | caminhos absolutos, versao divergente, 11 achados CFG |

## 12. Dependencias e execucao

| Documento | Conteudo |
|---|---|
| [INICIALIZACAO](11-DEPENDENCIAS-E-EXECUCAO/INICIALIZACAO.md) | `SiacDBManager.dpr` linha a linha |
| [DEPENDENCIAS-INTERNAS](11-DEPENDENCIAS-E-EXECUCAO/DEPENDENCIAS-INTERNAS.md) | grafo de `uses` entre 28 unidades |
| [DEPENDENCIAS-EXTERNAS](11-DEPENDENCIAS-E-EXECUCAO/DEPENDENCIAS-EXTERNAS.md) | pacotes `*_290`, bibliotecas do repositorio SIAC |
| [AMBIENTE](11-DEPENDENCIAS-E-EXECUCAO/AMBIENTE.md) | requisitos, caminhos, perfil de execucao |
| [PROVIDERS-ORACLE](11-DEPENDENCIAS-E-EXECUCAO/PROVIDERS-ORACLE.md) | ODAC Direct + CLI, comparacao de abordagens |

## 13. Inventarios

| Documento | Conteudo |
|---|---|
| [INVENTARIO-ARQUIVOS](12-INVENTARIO/INVENTARIO-ARQUIVOS.md) | 107 arquivos, 19 extensoes, exclusoes justificadas |
| [INVENTARIO-ARQUIVOS.csv](12-INVENTARIO/INVENTARIO-ARQUIVOS.csv) | 107 linhas, uma por arquivo |
| [INVENTARIO-ELEMENTOS](12-INVENTARIO/INVENTARIO-ELEMENTOS.md) | classes, funcoes, eventos, SQL |
| [COBERTURA-ANALISE](12-INVENTARIO/COBERTURA-ANALISE.md) | indicadores de cobertura fisica e tecnica |

## 14. Matriz de rastreabilidade (FASE 8)

| Documento | Conteudo |
|---|---|
| [RASTREABILIDADE-INDEX](13-MATRIZ-DE-RASTREABILIDADE/RASTREABILIDADE-INDEX.md) | metodo, legenda e cobertura das 4 matrizes |
| [MATRIZ-FUNCIONALIDADES](13-MATRIZ-DE-RASTREABILIDADE/MATRIZ-FUNCIONALIDADES.md) | 18 `FUNC` x 16 `RN` x codigo x `DAD` x `FORM` x defeitos |
| [MATRIZ-CODIGO-DOCUMENTO](13-MATRIZ-DE-RASTREABILIDADE/MATRIZ-CODIGO-DOCUMENTO.md) | 28 `.pas` x documentos; tabela normativa de linhas |
| [MATRIZ-BANCO-CODIGO](13-MATRIZ-DE-RASTREABILIDADE/MATRIZ-BANCO-CODIGO.md) | 13 objetos x unidade x operacao SQL |
| [MATRIZ-TELAS](13-MATRIZ-DE-RASTREABILIDADE/MATRIZ-TELAS.md) | 12 telas x eventos x classes chamadas |

## 15. Testes e qualidade (FASE 8)

| Documento | Conteudo |
|---|---|
| [TESTES-E-QUALIDADE](14-TESTES-E-QUALIDADE/TESTES-E-QUALIDADE.md) | ausencia de testes confirmada + 32 cenarios de aceitacao (PROPOSTA) |

## 16. Pendencias e lacunas

| Documento | Conteudo |
|---|---|
| [BUGS-IDENTIFICADOS](15-PENDENCIAS-E-LACUNAS/BUGS-IDENTIFICADOS.md) | 46 BUG + 29 TECH + 11 CFG |
| [INFORMACOES-NAO-IDENTIFICADAS](15-PENDENCIAS-E-LACUNAS/INFORMACOES-NAO-IDENTIFICADAS.md) | 12 nao identificados + 6 nao aplicaveis |
| [DEPENDENCIAS-INACESSIVEIS](15-PENDENCIAS-E-LACUNAS/DEPENDENCIAS-INACESSIVEIS.md) | 4 bloqueadores |
| [PENDENCIAS-ANALISE](15-PENDENCIAS-E-LACUNAS/PENDENCIAS-ANALISE.md) | decisoes D1-D8 e hipoteses a verificar |

## 17. Auditoria

| Documento | Conteudo |
|---|---|
| [AUDITORIA-FINAL](16-AUDITORIA/AUDITORIA-FINAL.md) | verificacoes executadas, correcoes de contagem, bloqueadores |
| [AUDITORIA-DOCUMENTAL](16-AUDITORIA/AUDITORIA-DOCUMENTAL.md) | checklist de completude e honestidade informacional |
| [RELATORIO-SEGURANCA](16-AUDITORIA/RELATORIO-SEGURANCA.md) | 17 achados SEG, matriz de risco |
| [REFERENCIAS-QUEBRADAS](16-AUDITORIA/REFERENCIAS-QUEBRADAS.md) | links do bundle + referencias quebradas no legado |
| [HISTORICO-ANALISE](16-AUDITORIA/HISTORICO-ANALISE.md) | registro de lotes e metodos |

## 18. Migracao Go / Golang (extensao, PROPOSTA)

| Documento | Conteudo |
|---|---|
| [MAPA-MIGRACAO](17-MIGRACAO-GO/MAPA-MIGRACAO.md) | 28 unidades Delphi -> pacotes Go (`cmd/`, `internal/`) |
| [EQUIVALENCIAS-TECNOLOGICAS](17-MIGRACAO-GO/EQUIVALENCIAS-TECNOLOGICAS.md) | pacotes/bibliotecas Go candidatos por dependencia (`go-ora/v2`, Wails/Fyne/Bubbletea, stdlib) |
| [PLANO-FASES](17-MIGRACAO-GO/PLANO-FASES.md) | 6 fases com criterios de aceite |
| [RISCOS-E-DECISOES](17-MIGRACAO-GO/RISCOS-E-DECISOES.md) | riscos tecnicos e decisoes D1-D8 |

## 19. Resumo em uma tabela

| Indicador | Valor |
|---|---:|
| Documentos `.md` no bundle | 167 |
| Projetos documentados | 1 / 1 |
| Unidades `.pas` com papel documentado | 28 / 28 |
| Classes/DataModules (`DOC-`) | 17 |
| Funcionalidades (`FUNC-`) | 18 |
| Regras de negocio (`RN-`) | 16 |
| Objetos de banco (`DAD-`) | 13 |
| Telas (`FORM-`) | 12 |
| Integracoes (`INT-`) | 6 |
| Defeitos catalogados | 46 BUG + 17 SEG + 29 TECH + 11 CFG |
| Bloqueadores remanescentes | 4 |
| Fases concluidas | **8 de 8** |
