---
type: Business Rule
title: "RN-000005 - Confirmacao modal obrigatoria"
description: "Toda acao irreversivel exige confirmacao via TViewMensagens ou MessageDlg antes da execucao; tipo 'ERRO' mostra Sim/Nao."
id: RN-000005
tags: [siac-dbmanager, 06-regras-de-negocio, rn]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fn
    resource: ../../Fontes/Classe.funcoes.pas
    title: "fnc_criar_menssagem (55-73)"
  - id: msg
    resource: ../../Fontes/uViewMensagens.pas
    title: "TViewMensagens"
---

# RN-000005 - Confirmacao modal obrigatoria

## 1. Definicao

`fnc_criar_menssagem(TituloJanela, TituloMSG, MSG, Icone, Tipo)` (`Classe.funcoes.pas:55-73`) cria `TViewMensagens`, seta 5 propriedades publicas, `ShowModal`, e retorna `bRespostaMSG`. Em `TViewMensagens.FormShow` (`uViewMensagens.pas:77-92`):

- `Tipo = 'OK'`: esconde o botao "Nao", `btn_sim.Caption := 'OK (Enter)'`;
- qualquer outro valor (na pratica `'ERRO'`): mantem os dois botoes - `btn_sim` -> `True`, `btn_nao` -> `False`;
- `VK_RETURN` confirma, `VK_ESCAPE` nega.

## 2. Onde a regra e aplicada

| Fluxo | Mensagem | Tipo | Se negado |
|---|---|---|---|
| TRUNCATE de movimento | "DESEJA REALMENTE EXCLUIR MOVIMENTO, N TABELA(s)?" | ERRO | `Abort` |
| Exclusao de titulos | "DESEJA REALMENTE EXLUIR, N REGISTRO(s)?" | ERRO | `Abort` |
| Exclusao total de creditos | "Voce optou por excluir TODOS os creditos..." | ERRO | `Abort` |
| Exclusao de empresa | "DESEJA REALMENTE EXCLUIR ESTA EMPRESA? ... IRREVERSIVEL" | ERRO | `Exit` |
| Troca de CNPJ | "DESEJA REALMENTE ALTERAR O CNPJ DA EMPRESA? ... IRREVERSIVEL" | ERRO | `Exit` |
| Desativar objetos | "DESEJA REALMENTE DESATIVAR OS OBJETOS?" | ERRO | `Exit` |
| DROP USER | "DESEJA REALMENTE DELETAR ESTE USUARIO?" | ERRO | `Exit` |
| exp/imp | Preview do comando + "Deseja continuar?" | `MessageDlg` | `Exit` |
| Alteracao de titulos | "Aplicar as alteracoes definidas a todos os registros exibidos?" | `MessageDlg` | `Exit` |

## 3. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-029 | `fnc_criar_menssagem` **nao libera** `ViewMensagens` explicitamente; `FormClose` usa `Action := caFree`, mas o `ShowModal` retorna antes do close efetivo - potencial acumulo | `Classe.funcoes.pas:60-72`, `uViewMensagens.pas:60-63` |
| BUG-044 | `FormShow` faz `img_icone.Picture.LoadFromFile(sCaminhoIcone)` sem `FileExists` - excecao se o icone nao existir | `uViewMensagens.pas:84` |
| SEG-004 | A confirmacao **nao substitui autorizacao**: qualquer usuario que alcance o botao confirma | - |
| DERIVADO | Mensagens de sucesso dizem "executada com sucesso" mesmo quando erros foram capturados no loop | `Classe.LimparMovimento.pas:344-347` |

## 4. Evidencias

- `Classe.funcoes.pas:55-73`; `uViewMensagens.pas:47-92`.
- `Classe.LimparMovimento.pas:306-314`; `Classe.MovimentoFinanceiro.pas:479-487, 584-593`; `uViewMain.pas:1060-1068, 1220-1226, 1730-1738, 2835-2843`.
