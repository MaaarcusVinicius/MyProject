---
type: Traceability Matrix
title: "MATRIZ DE TELAS"
description: "12 telas x eventos principais x classes chamadas x funcionalidades."
tags: [siac-dbmanager, 13-matriz]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fontes
    resource: ../../Fontes/
    title: "Unidades de UI"
---

# MATRIZ DE TELAS

| FORM | Classe | Eventos principais | Classes/DOCs chamados | FUNC |
|---|---|---|---|---|
| 000001 | `TViewMain` | ~95 handlers; `FormShow`, `BtConectarClick`, `btn_*Click`, 4 `DrawColumnCell` | todas as 17 classes | 000002-000015, 000017, 000018 |
| 000002 | `Tform_login` | `FormCreate`, `btn_confirmaLoginClick`, `btn_fecharClick`, `FormKeyDown` | DOC-001, `Classe.funcoes` | 000001, 000018 |
| 000003 | `TViewMensagens` | `btn_simClick`, `btn_naoClick`, `FormShow`, `FormKeyDown` | `fnc_criar_menssagem` | RN-000005 |
| 000004 | `TfrmProgressBar` | `FormCreate`, `FormDestroy`, `IniciarProcesso`, `FinalizarProcesso` | DOC-013 | 000004, 000005, 000013, 000014 |
| 000005 | `TViewOracleEXP` | `FormCreate`, `btn_exportarClick`, `btn_salvarArquivoClick`, `btn_addTabelas*`, `chk_*Click` | DOC-011 | 000011 |
| 000006 | `TViewOracleIMP` | `FormCreate`, `btn_importarClick`, `btn_carregarArquivoClick`, `btn_addTabelas*`, `chk_*Click` | DOC-012 | 000012 |
| 000007 | `TuViewRelCadastros` | `FormCreate`, `btn_confirmaClick`, `edt_editRelCadastroClick` | FastReport, `qry_relCadastros` | 000016 |
| 000008 | `TDmModule` | (sem eventos de UI) | DOC-017 | 000002 |
| 000009 | `TfrmPrincipal` | `BtConectarClick`, `BtDesconectarClick`, `btn_editEmpresaClick`, `dbPrincipalEmpresasDblClick` | DOC-017, `unit_empresasDados` | 000002, 000003 (legado) |
| 000010 | `Tform_empresaDados` | `btn_deletandoEmpresasClick`, `btn_trocandoEmpresasClick`, `btn_deleteTriggersClick`, `FormClose` | DOC-014, 015, 016, 013 | 000004, 000005, 000007 (legado) |
| 000011 | `Tform_translucent` | nenhum | nenhuma | — |
| 000012 | Formularios dinamicos | `ShowModal` de `TListView`/`TMemo` | DOC-005, DOC-007 | 000008, 000013, 000011, 000012 |

## Observacoes

- `FORM-000009` e `FORM-000010` formam um **caminho legado** que nao e alcancavel pelo `.dpr` (BUG-028).
- `FORM-000012` cobre 3 formularios criados em runtime sem `.dfm`.
- Nenhuma tela foi executada ou capturada (B3/B4).
