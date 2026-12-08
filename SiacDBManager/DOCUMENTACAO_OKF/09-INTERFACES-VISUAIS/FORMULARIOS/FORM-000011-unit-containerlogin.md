---
type: Screen
title: "FORM-000011 - Tform_translucent (vazio)"
description: "Formulario sem logica, sem componentes alem do padrao; referenciado apenas no uses de uViewlogin."
id: FORM-000011
tags: [siac-dbmanager, 09-interfaces-visuais, form, legado]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: pas
    resource: ../../../Fontes/unit_containerLogin.pas
    title: "unit_containerLogin.pas (24 linhas)"
  - id: dfm
    resource: ../../../Fontes/unit_containerLogin.dfm
    title: "unit_containerLogin.dfm (328 bytes)"
---

# FORM-000011 - Tform_translucent (vazio)

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `Tform_translucent = class(TForm)` |
| Unidade | `unit_containerLogin` |
| Criacao | Nenhuma |
| Conteudo | Apenas declaracao de classe, `var form_translucent`, `{$R *.dfm}` e `end.` |
| Status no build | ausente do `.dproj`; compilada por `uses` de `uViewlogin.pas:9` |
| DFM | 328 bytes (form vazio) |

## 2. Classificacao

**CONFIRMADO**: e um esqueleto de formulario (provavelmente destinado a um overlay de login translucido, pela semelhanca com `TfrmProgressBar.CriarFormTranslucido`). Nao ha eventos, nao ha codigo e nao ha instanciacao. Funcao pretendida: **HIPOTESE**.

## 3. Achados

| ID | Achado |
|---|---|
| TECH-031 | Codigo morto: 24 linhas + DFM sem nenhuma referencia funcional |
| DERIVADO | O overlay translucido real foi implementado em `uViewProgressBar.pas:39-63` com `TForm.Create(nil)`, sem usar esta classe |

## 4. Evidencias

- `unit_containerLogin.pas:1-24`; `uViewlogin.pas:9` (uses); `uViewProgressBar.pas:41`.
