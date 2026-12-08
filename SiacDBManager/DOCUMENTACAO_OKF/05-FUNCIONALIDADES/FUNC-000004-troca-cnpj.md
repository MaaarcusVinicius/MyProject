---
type: Feature
title: "FUNC-000004 - Troca de CNPJ da empresa"
description: "Substitui o EMPRESA_ID antigo pelo novo CNPJ em todas as colunas EMPRESA_ID/SIAC_EMPRESA_ID/EMPRESA_ALTERACAO via UPDATE dinamico."
id: FUNC-000004
tags: [siac-dbmanager, 05-funcionalidades, func]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../Fontes/uViewMain.pas
    title: "btn_trocandoEmpresasClick (1678-1803)"
  - id: mgr
    resource: ../../Fontes/classe.ManagerTrocaEmpresas.pas
    title: "classe.ManagerTrocaEmpresas.pas"
---

# FUNC-000004 - Troca de CNPJ da empresa

## 1. Identificacao

| Campo | Valor |
|---|---|
| Modulo | Manutencao de empresa |
| Ponto de entrada | `btn_trocandoEmpresasClick` (`uViewMain.pas:1678`) / `action_TrocandoEmpresaExecute` (abre aba 1) |
| Classe | [DOC-000009](../04-ELEMENTOS/CLASSES/DOC-000009-tmanagertrocaempresa.md) |
| Regras | [RN-000005](../06-REGRAS-DE-NEGOCIO/RN-000005-confirmacao.md), [RN-000006](../06-REGRAS-DE-NEGOCIO/RN-000006-troca-cnpj.md) |
| E-mail | `Email.EnviarLogOperacao('Troca Empresa, CNPJ Original: ...')` (`:1761`) |

## 2. Validacao de entrada

| Condicao | Codigo | Resultado |
|---|---|---|
| `fnc_sonumeros(medt_cpf_cnpj.Text)` vazio ou `Length <> 14` | 1688-1690 | Modal "INFORME O NOVO CNPJ" + `SetFocus` |
| `newEmpresa_id = vEmpresa_id` | 1696-1707 | Modal "O CNPJ INSERIDO E IGUAL AO SELECIONADO" + `Exit` |
| Empresa selecionada/conexao | `ValidaAtivacaoProcedimentos` (via action) | redireciona para aba |

> O `newEmpresa_id` enviado ao gerador e `medt_cpf_cnpj.Text` **com mascara** (ex.: `12.345.678/0001-90`), envolto em aspas literais (`'''' + ... + ''''`), nao `fnc_sonumeros`. **Classificacao:** CONFIRMADO - possivel divergencia entre a validacao (digitos) e o valor gravado (mascarado). Registrado como BUG-040.

## 3. Fluxo

1. `TManagerTrocaEmpresa.Create` + `Gerar('''' + antigo + '''', '''' + novo + '''')`.
2. `Scripts.Text := GetScripts`; preview com `TProgressHelper`.
3. Confirmacao modal "DESEJA REALMENTE ALTERAR O CNPJ DA EMPRESA? ESTA ACAO NAO PODERA SER REVERTIDA."
4. Loop: `OraScriptTrocandoEmpresas.SQL.Text := Scripts[i]; Execute`.
5. `vGbl_Empresa_id := newEmpresa_id`; mensagem de sucesso; e-mail; salva `C:\SiacDBManagerLogs\sqlExport_TrocaEmpresa.txt` se `chk_saveScritpTrocando.Checked`.
6. `AtualizarTelaEmpresas()`, `LimparVariaveisGlobais`, `prcLimparCamposEditaveis(PageDeletaEmpresa)`, volta para aba 0.

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-040 | Valida 14 digitos mas grava o texto mascarado | 1688, 1694, 1714 |
| BUG-038 | Sem transacao | 1741-1748 |
| BUG-014 | Diretorio de log nao garantido | `ManagerTrocaEmpresas.pas:101` |
| SEG-011 | Literais concatenados no SQL final | `ManagerTrocaEmpresas.pas:46-67` |
| SEG-004 | Sem verificacao de permissao | 1678-1803 |

## 5. Evidencias

- `uViewMain.pas:1678-1803`; `classe.ManagerTrocaEmpresas.pas:36-121`; `unit_empresasDados.pas:248-343` (fluxo legado equivalente).
