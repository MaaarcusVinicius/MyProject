---
type: Screen
title: "FORM-000003 - TViewMensagens"
description: "Modal generico de confirmacao/mensagem com icone, titulo, texto e botoes Sim/Nao ou OK."
id: FORM-000003
tags: [siac-dbmanager, 09-interfaces-visuais, form]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: pas
    resource: ../../../Fontes/uViewMensagens.pas
    title: "uViewMensagens.pas (94 linhas)"
  - id: fn
    resource: ../../../Fontes/Classe.funcoes.pas
    title: "fnc_criar_menssagem (55-73)"
---

# FORM-000003 - TViewMensagens

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TViewMensagens = class(TForm)` |
| Criacao | `SiacDBManager.dpr:44` (auto-criado) e tambem por `fnc_criar_menssagem` (`Classe.funcoes.pas:60`) |
| Caption no DFM | `ATENÇÃO` |
| Propriedades publicas | `sTituloJanela`, `sTituloMSG`, `sMSG`, `sCaminhoIcone`, `STipo`, `bRespostaMSG` |

## 2. Componentes

`pnl_fundo`, `shp_fundo`, `lbl_titulo_janela`, `img_icone`, `lbl_titulo_menssagem`, `lbl_msg`, `pnl_botoes`, `pnl_nao`/`btn_nao`, `pnl_sim`/`btn_sim`.

## 3. Comportamento (`FormShow`, `:77-92`)

- `bRespostaMSG := False` (default);
- copia as 4 strings para os labels;
- `img_icone.Picture.LoadFromFile(sCaminhoIcone)` (**sem** `FileExists` - BUG-044);
- `Stipo = 'OK'`: esconde `pnl_nao`, `btn_sim.Caption := 'OK (Enter)'`, alinha a direita;
- `FormKeyDown`: Enter -> `btn_simClick`, ESC -> `btn_naoClick`;
- `FormClose`: `Action := caFree`.

## 4. Uso

Usado por `fnc_criar_menssagem` em dezenas de pontos (confirmacoes, avisos, mensagens de sucesso/erro). Ver [RN-000005](../../06-REGRAS-DE-NEGOCIO/RN-000005-confirmacao.md).

## 5. Achados

| ID | Achado |
|---|---|
| BUG-044 | `LoadFromFile` sem verificacao de existencia do icone |
| BUG-029 | Form criado por `fnc_criar_menssagem` nao e liberado explicitamente (depende de `caFree`) |
| CFG-008 | Icones esperados em `Arquivos\icones\` relativo ao EXE |
| DERIVADO | `uses` inclui FireDAC/MySQL sem uso (TECH-009) |

## 6. Evidencias

- `uViewMensagens.pas:13-38, 47-92`; `Classe.funcoes.pas:55-73`; `SiacDBManager.dpr:44`.
