---
type: Integration
title: "DOC-000017 - TDmModule"
description: "DataModule unico: TOraSession (Direct) e TOraTransaction; expoe ConectarBd, DesconectarBd e StatusConectado."
id: DOC-000017
tags: [siac-dbmanager, 04-elementos, doc, dados]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/uDataModule.pas
    title: "uDataModule.pas (74 linhas)"
  - id: dfm
    resource: ../../../Fontes/uDataModule.dfm
    title: "uDataModule.dfm (271 bytes)"
---

# DOC-000017 - TDmModule

## 1. Identificacao

| Campo | Valor |
|---|---|
| Classe | `TDmModule = class(TDataModule)` |
| Unidade | `uDataModule` |
| Arquivo | `Fontes\uDataModule.pas` + `.dfm` |
| Componentes | `orsConexao: TOraSession`, `ortConexao: TOraTransaction` |
| Variavel global | `DmModule: TDmModule` |
| Criacao | `SiacDBManager.dpr:49` - **por ultimo**, apos `TViewMain` |
| Usado por | Praticamente todas as unidades (acesso direto a `DmModule.orsConexao`) |

## 2. Finalidade

Ser o ponto unico de conexao Oracle. Nao ha pool, nem configuracao externa: usuario, senha e servidor vem dos campos `eUsuario`/`eSenha`/`eServidor` da tela principal.

## 3. Membros

| Metodo | Decl./Impl. | Comportamento |
|---|---|---|
| `ConectarBd(vUser, vPassword, vServer)` | 17 / 36 | Atribui `Username`, `Password`, `Server`, `Options.Direct := True`, `Connected := True`; `try..except` **silencioso** -> `False` |
| `DesconectarBd` | 18 / 56 | `Disconnect` se conectado; retorna `True`/`False` |
| `StatusConectado` | 19 / 69 | `Result := orsConexao.Connected` |

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| TECH-016 | Excecao de conexao e engolida (`except ... Result := False`), sem mensagem tecnica; a tela mostra apenas "Verifique as configuracoes" | 48-53 |
| CFG-002 | Sem arquivo de configuracao/connection string: credenciais ficam apenas na memoria da UI | 36-54 |
| SEG-002 | `Password` fica acessivel em `DmModule.orsConexao.Password` e e usada para montar comandos `exp`/`imp` | ver `uViewOracleEXP.pas:620,636` |
| DERIVADO | `ortConexao` (TOraTransaction) e declarado mas nunca referenciado; as transacoes usam `StartTransaction` da propria sessao | `classe.BancoDados.pas:219` |
| NAO ACESSIVEL | Parametros reais de conexao (host/porta/service) de producao | - |

## 5. Evidencias

- `uDataModule.pas:10-20` (declaracao), `:36-72` (implementacao integral).
- `SiacDBManager.dpr:49`.
- `uViewMain.pas:2415` (`ConectarBd`), `:2466` (`DesconectarBd`), `:757`, `:930`, `:967`, `:1961` (`StatusConectado`/`Connected`).
