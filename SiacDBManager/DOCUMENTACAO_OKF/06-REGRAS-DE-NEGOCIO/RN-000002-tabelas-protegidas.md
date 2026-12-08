---
type: Business Rule
title: "RN-000002 - Whitelist de tabelas protegidas"
description: "Lista estatica de ~140 tabelas que nunca podem ser truncadas; complementada por tabelas personalizadas informadas pelo usuario."
id: RN-000002
tags: [siac-dbmanager, 06-regras-de-negocio, rn]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/Classe.LimparMovimento.pas
    title: "GerarListaTabelasProtegidas (104-174)"
---

# RN-000002 - Whitelist de tabelas protegidas

## 1. Definicao

`GerarListaTabelasProtegidas` (`:104-174`) popula `FListaProtegidas` com nomes **fixos no codigo** (nao vem do banco). `FSQLProtegidas := 'Lista estatica local definida pelo sistema.'` (`:173`).

## 2. Dominios cobertos (CONFIRMADO)

| Dominio | Exemplos |
|---|---|
| Parametros | `PARAMETROS`, `PARAMETROS1..3`, `PARAMETROS_ECOMMERCE`, `%PARAMETRO%` (via SQL dos geradores) |
| Empresa/estrutura | `EMPRESAS`, `EMPRESA_PADRAO`, `SIAC_CFO`, `SIAC_CFO_EMPRESA`, `ACESSO_EMPRESA`, `FILTROS_GER_REL_GRAF`, `SIAC_CONFIG_BLOQUEIO` |
| Produtos/estoque | `PRODUTOS`, `PRODUTOS_EMPRESAS`, `UNIDADES`, `CODIGO_BARRAS`, `CODIGOS_FISCAIS`, `CODIGOS_CEST`, `FATORES_CONVERSAO`, `GRUPOS`, `LINHAS`, `MARCAS`, `ESTOQUES`, `LOTE_PRODUTO`, `SERIAIS`, `ITENS_GRADE`, `CORES`, `SIMILARES`, `TABELA_PRECOS`, `IMAGENS_PRODUTOS` |
| Grupos fiscais | `GRUPO_ICMS`, `GRUPO_IPI`, `GRUPO_PISCOFINS`, `GRUPO_ISSQN`, `GRUPO_IBSCBS`, `GRUPO_IS` e seus `ITENS_*` |
| Cadastros | `CADASTROS`, `CADASTROS_AUD_JN`, `CADASTROS_COMPL`, `CADASTROS_EMPRESAS`, `CADASTROS_HIST`, `CADASTROS1`, `GRUPO_CLIENTES`, `CLIENTES_VENDEDORES`, `SITUACAO_ESPECIAL`, `CONTATOS_CLIENTES` |
| Pessoas | `FUNCIONARIOS`, `VENDEDORES`, `TIPOS_FUNCIONARIOS`, `PAISES`, `ESTADOS`, `CIDADES`, `ROTAS`, `REGIOES` |
| Financeiro basico | `BAN_*`, `PORTADORES`, `CONDICOES*`, `CONTAS_BOLETOS`, `CARTAO*`, `REGRAS_DESCONTOS`, `RETENCOES_FEDERAIS` |
| Relatorios/autorizacao | `REL_*`, `AUTORIZACAO*`, `SIAC_RELATORIOS_*`, `SIAC_AUTORIZACAO_REL_DINAMICOS`, `SIAC_LOG_SENHAS`, `SIAC_LEMBRETES` |

## 3. Lista personalizada

`AdicionarTabelasProtegidasPersonalizadas` (`:619-637`) aplica `Trim(UpperCase(...))`, evita duplicatas e adiciona o nome em **ambas** as listas (`FListaProtegidas` e `FListaProtegidasPersonalizadas`). O grid mostra `TIPO_ORIGEM = 'PERSONALIZADA'` (azul) ou `'SISTEMA'` (verde).

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| **BUG-008** | 3 nomes com espacos a direita: `'CAPA_KITS '`, `'ITENS_KITS '`, `'CONFIG_LISTAPRECO  '` - nunca casam com `USER_TABLES` | 127, 143 |
| BUG-008 | 4 nomes duplicados (`RELACIONAMENTO_NIVEIS`, `RELACIONAMENTOS`, `RELACIONA_CLIENTE_AVALISTA`, `AUTORIZACAO_RELACAO_VENDAS`) | 116-120, 151-152, 170 |
| BUG-009 | `GerarSQLContagemTabelas` compara `IndexOf(Tabela)` sem `UpperCase/Trim` e ignora a lista personalizada | 398 |
| SEG-010 | A protecao e a **unica** barreira antes de `TRUNCATE` | - |
| DERIVADO | Nao ha validacao de existencia da tabela na whitelist: nomes inexistentes sao aceitos | 631-635 |

## 5. Evidencias

- `Classe.LimparMovimento.pas:104-174` (lista integral), `:619-637` (personalizadas), `:523-585` (grid).
