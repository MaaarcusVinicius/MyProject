---
type: Controller
title: "DOC-000004 - TConsultaEmpresa"
description: "Carrega os dados cadastrais de uma empresa (EMPRESAS + CIDADES) em 18 edits e atualiza EMPRESAS.STATUS."
id: DOC-000004
tags: [siac-dbmanager, 04-elementos, doc, dados]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/Classe.ConsultaEmpresa.pas
    title: "Classe.ConsultaEmpresa.pas (176 linhas)"
---

# DOC-000004 - TConsultaEmpresa

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TConsultaEmpresa = class` |
| Unidade | `Classe.ConsultaEmpresa` |
| Arquivo | `Fontes\Classe.ConsultaEmpresa.pas` |
| Declaracao | linhas 14-42 |
| Campos | `FConsultaEmpresa`, `FBancoUpdate: TClasseBancoDados` |
| Usada por | `uViewMain.pas:776, 826` (telas de troca/exclusao de empresa) |

## 2. Finalidade

Preencher os dois blocos de edits de dados da empresa (tela "Troca Empresa" e tela "Deleta Empresa") a partir de `vGbl_Empresa_id`, e permitir atualizar `EMPRESAS.STATUS`.

## 3. Membros

| Metodo | Decl./Impl. | Comportamento |
|---|---|---|
| `Create` | 19 / 51 | Define `vLogPath := 'C:\SiacDBManagerLogs\Banco.log'`, cria diretorio com `ForceDirectories`, cria 2 `TClasseBancoDados` (log **desabilitado**, linhas 63-64 comentadas) |
| `Destroy` | 20 / 67 | Libera os 2 wrappers |
| `CarregarConsultaEmpresa(AEmpresaID; 18 edits)` | 23 / 73 | `SELECT` em `EMPRESAS E, CIDADES CI` com `E.CIDADE_ID = CI.CIDADE_ID` e `E.EMPRESA_ID = :vEMPRESA_ID` (linhas 93-113); se vazio limpa os 18 edits; senao preenche campo a campo (146-163) |
| `AtualizarEmpresaStatus(AEmpresaID, AStatus)` | 21 / 167 | `UPDATE EMPRESAS SET STATUS = :PSTATUS WHERE EMPRESA_ID = :PID` |

## 4. Campos mapeados (18 edits)

`EMPRESA_ID`, `INSC_MUNICIPAL`, `INSC_ESTADUAL`, `RAZAO_SOCIAL`, `FANTASIA`, `RAZAO_SOCIAL_NFE`, `CEP`, `ENDERECO`, `BAIRRO`, `CIDADE_ID`, `NOME_CIDADE` (vem de `CI.NOME`), `ESTADO_ID` (vem de `CI.ESTADO_ID`), `DDD`, `FONE_VOZ`, `FONE_FAX`, `FONE_DADOS`, `E_MAIL`, `FONE_WHATSAPP`.

> **Achado (DERIVADO):** a assinatura recebe 18 controles VCL concretos (`TMaskEdit`/`TEdit`) - acoplamento total entre dominio e UI; em Go isso deve virar um `struct Empresa` + mapeamento na camada de apresentacao.

## 5. Achados

| ID | Achado | Linha |
|---|---|---|
| CFG-001 | Caminho absoluto `C:\SiacDBManagerLogs\Banco.log` | 55 |
| TECH-006 | Log desabilitado (linhas 63-64) | 63-64 |
| NAO IDENTIFICADO | `AtualizarEmpresaStatus` nao tem chamada identificada no projeto (codigo morto) | 167-173 |
| BUG-029 | `AddParam('vEMPRESA_ID', ...)` e chamado apos `SetSQL` mas antes de `ExecutarConsulta`; depende de o parser ODAC ter criado o parametro | 116-119 |

## 6. Evidencias

- `Classe.ConsultaEmpresa.pas:93-113` (SQL), `:122-143` (limpeza), `:146-163` (preenchimento), `:167-173` (update).
- `uViewMain.pas:788-807` e `:837-856` - chamadas com os dois conjuntos de edits.
