---
type: Screen
title: "FORM-000010 - Tform_empresaDados (legado)"
description: "Tela 'Editando dados da Empresa' com 3 fluxos legados (excluir empresa, trocar CNPJ, desativar triggers)."
id: FORM-000010
tags: [siac-dbmanager, 09-interfaces-visuais, form, legado]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: pas
    resource: ../../../Fontes/unit_empresasDados.pas
    title: "unit_empresasDados.pas (373 linhas)"
  - id: dfm
    resource: ../../../Fontes/unit_empresasDados.dfm
    title: "unit_empresasDados.dfm (72.512 bytes)"
---

# FORM-000010 - Tform_empresaDados (legado)

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `Tform_empresaDados = class(TForm)` |
| Caption | `Editando dados da Empresa` |
| Criacao | `Principal.btn_editEmpresaClick` (`Principal.pas:106`) - depende de `TfrmPrincipal`, que nunca e instanciado |
| Status no build | ausente do `.dproj` (compilada por `uses` de `Principal.pas:63`) |

## 2. Componentes e 3 fluxos

| Botao | Gerador | Script salvo |
|---|---|---|
| `btn_deletandoEmpresas` (`:80`) | `TScriptGeneratorDeleteEmpresas` | `C:\sqlExport_DeleteEmpresa.txt` |
| `btn_trocandoEmpresas` (`:248`) | `TScriptGeneratorTrocaEmpresa` | `C:\sqlExport_TrocaEmpresa.txt` |
| `btn_deleteTriggers` (`:164`) | `TScriptGeneratorTriggers` | `C:\sqlExport_DesativarTriggers.txt` |

Cada fluxo: `Gerar` -> `TStringList` -> `TProgressHelper` (preview) -> `fnc_criar_menssagem` -> loop de `TOraScript.Execute` -> mensagem de sucesso.

## 3. Diferencas para a tela principal

- Usa os **geradores legados** em vez dos Managers;
- salva scripts na raiz `C:\` em vez de `C:\SiacDBManagerLogs`;
- **nao** envia e-mail de log;
- **nao** valida `EMPRESA_PADRAO`;
- valida CNPJ com `fnc_sonumeros(...) = 14` (`:260`) mas nao compara com o atual.

## 4. Achados

| ID | Achado |
|---|---|
| BUG-028 | `FormClose` usa `Principal.frmPrincipal.qryEmpresas` (nil) |
| BUG-013 | `if ... then` sem `begin/end` nos geradores |
| SEG-011 | SQL com literais concatenados |
| DERIVADO | `chk_desativarObjetos` controla "Salvar Script" (nome divergente) |
| NAO ACESSIVEL | Captura de tela |

## 5. Evidencias

- `unit_empresasDados.pas:12-62, 80-373`; `unit_empresasDados.dfm` (SQL embutido em `qry_trocandoEmpresas`/`qry_deletandoEmpresas`/`qry_DeleteTriggers`).
