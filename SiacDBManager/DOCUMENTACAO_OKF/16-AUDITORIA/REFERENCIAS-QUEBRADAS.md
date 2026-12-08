---
type: Audit Report
title: "REFERENCIAS QUEBRADAS - BUNDLE E LEGADO"
description: "Verificacao automatica dos links do bundle (0 quebrados apos correcao) e inventario das referencias quebradas no sistema legado."
tags: [siac-dbmanager, 16-auditoria]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: bundle
    resource: ../
    title: "Arquivos .md do bundle"
---

# REFERENCIAS QUEBRADAS - BUNDLE E LEGADO

## 1. Verificacao do bundle (executada)

Comando: varredura de `](...)` em todos os `.md`, resolucao de caminho relativo ao diretorio do arquivo, `Test-Path -LiteralPath`.

| Metrica | Valor |
|---|---:|
| Arquivos `.md` verificados | 167 |
| Links relativos resolvidos | 519 |
| Links externos/ignorados (`http`/`#`) | 0 (a URL da especificacao OKF esta em frontmatter, nao em link) |
| **Links quebrados apos correcao** | **0** |
| Conceitos sem `type` no frontmatter | 0 |

### Correcoes aplicadas nesta verificacao

| # | Arquivo | Problema | Correcao |
|---:|---|---|---|
| 1 | `README.md` | substituicao inadvertida de caracteres durante reparo automatico | arquivo reescrito integralmente |
| 2 | `README.md` | `../17-MIGRACAO-GO/...` a partir da raiz | `17-MIGRACAO-GO/...` |
| 3 | 2 `DOC-` em `CLASSES/` | `../06-REGRAS-DE-NEGOCIO/...` (1 nivel) | `../../06-REGRAS-DE-NEGOCIO/...` |
| 4 | 2 `ANALISE-` em `COMPONENTES/` | `../09-...` / `../17-...` (1 nivel) | `../../09-...` / `../../17-...` |
| 5 | `ENUMS/index.md`, `INTERFACES/index.md` | `../06-...` / `../17-...` | `../../06-...` / `../../17-...` |
| 6 | `07-BANCO-DE-DADOS/export/LEIA-ME.md` | `../05-...` / `../06-...` (2 niveis) | `../../05-...` / `../../06-...` |
| 7 | 3 links para `16-AUDITORIA/REFERENCIAS-QUEBRADAS.md` | arquivo ainda nao criado no momento da varredura | arquivo criado (este) |

## 2. Referencias quebradas **no legado** (CONFIRMADO)

| # | Referencia | Onde | Situacao |
|---:|---|---|---|
| 1 | `Relatorios\RelatorioFichaCadastro.fr3` | `unit_RelCadastros.pas:63,69,80` | ausente; existe apenas `Old_RelatorioFichaCadastro.fr3` (CFG-007) |
| 2 | `C:\MyProjeto\SiacCleanBase\Fontes\dcu\` | `.dproj` (`DCC_HppOutput`) | caminho de maquina do desenvolvedor (CFG-008) |
| 3 | `Principal.frmPrincipal.qryEmpresas` | `unit_empresasDados.pas:350-351` | `TfrmPrincipal` nunca instanciado (BUG-028) |
| 4 | `EditNumber.pas` | `_Biblioteca.pas` / `.dproj` | nao localizado no escopo analisado |
| 5 | `C:\SiacDBManagerLogs\sqlExportObjetos.txt` | `classe.ManagerTrocaEmpresas.pas:101` | diretorio nao garantido (BUG-014) |
| 6 | `Arquivos\icones\Reduce_HumanoAviso.png` e demais icones | ~20 pontos em `uViewMain.pas` | build Debug copia apenas 9 dos ~44 icones (CFG-006) |
| 7 | `TOracleImp` (nome esperado) | `Classe.OracleImp.pas` | a classe real e `TOracleImpExp` (TECH-003) |
| 8 | `<Ativo>` no retorno SOAP | `Api.Base.pas:142-149` | contrato nao confirmado (B2) |
| 9 | `REMAP_SCHEMA`/`DATA_PUMP_DIR` em ambientes sem Data Pump | `uViewOracleIMP.pas:536` | depende de configuracao Oracle (INT-000006) |
| 10 | `ortConexao: TOraTransaction` | `uDataModule.pas:12` | declarado, nunca referenciado |

## 3. Metodo de verificacao continua

Ao alterar qualquer conceito, reexecutar:

```powershell
$bundle = '...\DOCUMENTACAO_OKF'
Get-ChildItem $bundle -Recurse -Filter *.md | ForEach-Object {
  # resolver ](...) e Test-Path -LiteralPath
}
```

O bundle tolera links quebrados segundo a especificacao OKF v0.2 (§6.1), mas este projeto adota **0 links quebrados** como criterio de qualidade.
