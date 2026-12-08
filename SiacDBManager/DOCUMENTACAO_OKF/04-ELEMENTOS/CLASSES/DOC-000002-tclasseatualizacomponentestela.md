---
type: Controller
title: "DOC-000002 - TClasseAtualizaComponentesTela"
description: "Helper de classe que sincroniza o DBGrid de empresas e as variaveis globais vGbl_Empresa_id / vGbl_RazaoSocial com o label da tela."
id: DOC-000002
tags: [siac-dbmanager, 04-elementos, doc, ui]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/Classe.AtualizaComponentesTela.pas
    title: "Classe.AtualizaComponentesTela.pas (95 linhas)"
---

# DOC-000002 - TClasseAtualizaComponentesTela

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TClasseAtualizaComponentesTela = class` (sem ancestral explicito => `TObject`) |
| Unidade | `Classe.AtualizaComponentesTela` |
| Arquivo | `Fontes\Classe.AtualizaComponentesTela.pas` |
| Declaracao | linhas 9-20 |
| Metodos | 3 `class procedure` (sem instancia) |
| Usada por | `uViewMain.pas:1116, 2486, 2900, 2973-2976` |

## 2. Finalidade

Manter o **estado global da empresa selecionada** coerente com a interface: ao selecionar uma linha no `DBGrid`, grava `vGbl_Empresa_id`/`vGbl_RazaoSocial` e pinta o label; ao limpar, zera as globais.

## 3. Membros

| Metodo | Linha | Comportamento |
|---|---|---|
| `AtualizarDBGrid(const AQry: TDataSet)` | 12 / 29 | `DisableControls` -> `Close` -> `Open` -> `EnableControls` (recarrega `qryEmpresas`) |
| `AtualizarVariaveisGlobais(const ALabel: TLabel; const AQry: TDataSet)` | 15 / 43 | Se dataset vazio: zera globais, label `'Nenhuma empresa selecionada'`, fonte branca. Senao: le `EMPRESA_ID` e `RAZAO_SOCIAL`, label `'Empresa Selecionada: <id> - <razao>'`, fonte `clWebGreenYellow` |
| `LimparVariaveisGlobais(const ALabel: TLabel)` | 18 / 76 | Se `vGbl_Empresa_id <> ''`: zera globais, label `'Nenhuma empresa selecionada!'` (com `!`), fonte branca |

## 4. Regras associadas

- [RN-000001](../../06-REGRAS-DE-NEGOCIO/RN-000001-pre-condicoes.md): `ValidaAtivacaoProcedimentos` exige `vGbl_Empresa_id <> ''`.
- Outras telas leem as globais: `Classe.MovimentoFinanceiro.pas` (`vGbl_Empresa_id`), `Classe.EmailLogs.pas` (`vGbl_Empresa_id`, `vGbl_RazaoSocial`).

## 5. Achados

| ID | Achado | Linha |
|---|---|---|
| TECH-010 | Textos divergentes entre estado vazio (`:56` sem `!`) e `LimparVariaveisGlobais` (`:85` com `!`); `Exit` dentro do `if` e inutil | 56, 85, 90 |
| DERIVADO | `ALabel.Color := clBtnFace` e aplicado em ambos os estados (sem efeito visual distincto alem da fonte) | 60, 73, 89 |
| SEG-012 | Globais alimentam o corpo do e-mail de log (dados da empresa) | ver `Classe.EmailLogs.pas:271-279` |

## 6. Evidencias

- `Classe.AtualizaComponentesTela.pas:29-41`, `:43-74`, `:76-92`.
- `uViewMain.pas:2900-2901` - chamada no duplo clique do grid de empresas.
