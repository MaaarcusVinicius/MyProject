---
type: Bundle Guide
title: "DOCUMENTACAO_OKF - SIAC DBMANAGER"
description: "Guia do bundle: escopo, regras de classificacao, estrutura de pastas, ordem de leitura e limites de completude."
tags: [siac-dbmanager]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fontes
    resource: ../Fontes/
    title: "Diretorio de codigo-fonte Delphi analisado"
---

# DOCUMENTACAO_OKF - SIAC DBMANAGER

> Base documental produzida por engenharia reversa **estatica** (somente leitura) do codigo-fonte original.
> Objetivo: permitir a reconstrucao do sistema em **Go (Golang)** sem dependencia da leitura direta do codigo legado.

---

## 1. Escopo e regras de trabalho

| Item | Definicao |
|---|---|
| Diretorio analisado | `C:\sistemas\Siac\Subsistemas\SiacDBManager` |
| Diretorio de documentacao | `C:\sistemas\Siac\Subsistemas\SiacDBManager\DOCUMENTACAO_OKF` |
| Modo de analise | Somente leitura. Nenhum arquivo original foi alterado, movido ou executado. |
| Data da analise | 2026-11-23 |
| Projeto analisado | `SiacDBManager.dpr` / `SiacDBManager.dproj` (VCL, Win32) |
| Unidades `.pas` | 28 (11.038 linhas) |
| Formularios `.dfm` | 11 (`uViewMain.dfm` 1,56 MB; `Principal.dfm` 1,77 MB) |
| Arquivos no diretorio | 107 (incluindo 2 `.exe` e 2 `.dll` pre-compilados) |
| Stack de origem | Delphi / Object Pascal / VCL / ODAC (Devart) / Oracle |
| Stack de destino | Go / Golang (a definir em [17-MIGRACAO-GO](17-MIGRACAO-GO/index.md), `status: draft`) |

Toda informacao neste acervo e classificada conforme:

- **CONFIRMADO** - comprovado diretamente por codigo, configuracao, contrato ou estrutura fisica.
- **DERIVADO** - concluido pela combinacao de duas ou mais evidencias.
- **HIPOTESE** - interpretacao plausivel, nao comprovada.
- **NAO IDENTIFICADO** - nao localizado nos artefatos examinados.
- **NAO ACESSIVEL** - depende de recurso indisponivel (banco, servico, execucao).
- **NAO APLICAVEL** - nao se aplica ao elemento.

> Os conceitos `17-MIGRACAO-GO/*` sao **PROPOSTA** (nao descrevem comportamento do legado) e estao marcados `status: draft`.

Nenhuma credencial de infraestrutura e reproduzida **como configuracao utilizavel**: onde um segredo esta *hardcoded* no codigo, ele e citado literalmente apenas porque **e o proprio achado de seguranca** (ex.: `SEG-001`, senha SMTP em `Classe.EmailLogs.pas:59`) e precisa ser localizavel para correcao na migracao.

## 2. O que e o sistema (visao de uma linha)

O **SiacDBManager** e uma ferramenta administrativa desktop Windows, de uso interno da SIAC Sistemas, para **administracao destrutiva e de manutencao de bases Oracle do ERP SIAC**: login de tecnico via SOAP, conexao direta ao Oracle, consulta/selecao de empresas (CNPJ), troca do CNPJ de uma empresa, exclusao de empresa, transferencia de cadastros/funcionarios, limpeza ("TRUNCATE") de tabelas de movimento, tratamento/exclusao de titulos financeiros e creditos, desativacao de triggers/constraints, criacao/remocao de usuarios e sessoes Oracle, exportacao/importacao de dumps (exp/imp/expdp/impdp), relatorio de cadastros e envio automatico de e-mail de log de cada operacao.

> Classificacao: **DERIVADO** das evidencias de nomes de unidades, SQL, caption dos botoes e fluxos de evento (ver [01-VISAO-GERAL/VISAO-GERAL.md](01-VISAO-GERAL/VISAO-GERAL.md)).

## 3. Estrutura do acervo

```text
DOCUMENTACAO_OKF/
├── index.md                      ← raiz OKF (okf_version)
├── log.md                        ← historico
├── README.md                     ← este arquivo
├── STATUS-ANALISE.md             ← estado, contagens, bloqueadores
├── 00-INDICE-GERAL.md            ← indice navegavel de tudo
├── 01-VISAO-GERAL/               ← visao geral, arquitetura, tecnologias, diagramas
├── 02-PROJETOS/                  ← PROJ-0001 (projeto unico)
├── 03-MODULOS/                   ← indice dos modulos funcionais
├── 04-ELEMENTOS/                 ← 17 DOC- (classes) + ANALISE- (unidades) + indices
├── 05-FUNCIONALIDADES/           ← FUNC-000001..000018 + indice
├── 06-REGRAS-DE-NEGOCIO/         ← RN-000001..000016 + indice
├── 07-BANCO-DE-DADOS/            ← 13 DAD-, dicionarios, catalogo CSV
├── 08-INTEGRACOES/               ← INT-000001..000006 + indice
├── 09-INTERFACES-VISUAIS/        ← 12 FORM-, navegacao, recursos
├── 10-CONFIGURACOES-E-SEGURANCA/ ← caminhos, versao, segredos
├── 11-DEPENDENCIAS-E-EXECUCAO/   ← dependencias internas/externas, inicializacao
├── 12-INVENTARIO/                ← inventarios fisicos e cobertura
├── 13-MATRIZ-DE-RASTREABILIDADE/ ← 4 matrizes cruzadas
├── 14-TESTES-E-QUALIDADE/        ← ausencia de testes + cenarios propostos
├── 15-PENDENCIAS-E-LACUNAS/      ← bugs, lacunas, nao identificados
├── 16-AUDITORIA/                 ← auditoria final, seguranca, historico
└── 17-MIGRACAO-GO/              ← PROPOSTA: mapa, equivalencias, fases, riscos
```

Nenhum documento foi criado para preencher pasta vazia: `04-ELEMENTOS/ENUMS` e `04-ELEMENTOS/INTERFACES` contem apenas `index.md` com a justificativa de ausencia (nao ha enums nem interfaces declaradas no projeto).

## 4. Como navegar (ordem recomendada)

| Ordem | Documento | Para que |
|---:|---|---|
| 1 | [AUDITORIA-FINAL](16-AUDITORIA/AUDITORIA-FINAL.md) | saber o que esta provado, o que e hipotese e o que ficou bloqueado |
| 2 | [RASTREABILIDADE-INDEX](13-MATRIZ-DE-RASTREABILIDADE/RASTREABILIDADE-INDEX.md) | ir de um identificador (`FUNC`/`RN`/`DAD`) ao arquivo e a linha |
| 3 | [FUNC-INDEX](05-FUNCIONALIDADES/FUNC-INDEX.md) | entender os 18 casos de uso e a ordem de reconstrucao |
| 4 | [ARQUITETURA](01-VISAO-GERAL/ARQUITETURA.md) | entender as camadas antes de escolher pacotes Go |
| 5 | [BUGS-IDENTIFICADOS](15-PENDENCIAS-E-LACUNAS/BUGS-IDENTIFICADOS.md) | decidir o que replicar e o que **corrigir** na migracao |
| 6 | [MAPA-MIGRACAO](17-MIGRACAO-GO/MAPA-MIGRACAO.md) | traducao de cada unidade Delphi para pacote Go (PROPOSTA) |
| 7 | [00-INDICE-GERAL](00-INDICE-GERAL.md) | indice completo, quando ja se sabe o que procurar |

## 5. Aviso sobre completude

A analise cobriu **100% das 28 unidades `.pas`** e os SQL embutidos nos `.dfm` relevantes. Isso **nao** significa que tudo esta documentado:

- Nenhum fluxo foi **executado**: comportamento em runtime e **DERIVADO** do codigo.
- O **banco Oracle real** nao foi consultado: nomes de tabelas/colunas sao os referenciados no codigo; tipos, PK/FK e constraints sao **NAO ACESSIVEIS**.
- O **servico SOAP** `WebServiceSS.asmx` nao foi chamado: contrato alem do envelope montado no cliente e **NAO ACESSIVEL**.
- Nao existe teste automatizado no legado (confirmado).

Nenhuma afirmacao de "100% documentado" deve ser considerada valida enquanto houver itens com estado `NAO ANALISADO`, `BLOQUEADO` ou `NAO ACESSIVEL`.
