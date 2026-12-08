---
type: Code Analysis
title: "ANALISE - Classe.funcoes"
description: "Inventario das 15 funcoes/procedimentos publicos de Classe.funcoes.pas, seus usos reais, cifras e defeitos."
tags: [siac-dbmanager, 04-elementos, analise]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: src
    resource: ../../../Fontes/Classe.funcoes.pas
    title: "Classe.funcoes.pas (416 linhas)"
---

# ANALISE - Classe.funcoes

## 1. Identificacao

| Campo | Valor |
|---|---|
| Unidade | `Classe.funcoes` |
| Tipo | Unit de funcoes globais (sem classe) |
| Declaracao | linhas 12-29 (15 simbolos publicos) |
| `uses` | `uViewMensagens`, VCL, FireDAC, `IdHashMessageDigest`, `Ora`, `OraScript`, `System.RegularExpressions` |
| `uses` da implementacao | `uDataModule` |

## 2. Inventario de funcoes

| # | Simbolo | Decl./Impl. | Usada no projeto? | Finalidade |
|---:|---|---|---|---|
| 1 | `Criptografia(Senha, Chave)` | 12 / 37 | **NAO** | XOR repetido: para cada caractere da chave, recodifica toda a senha (`Chr(Ord(chave[x]) xor Ord(senha[y]))`) |
| 2 | `fnc_criar_menssagem(TituloJanela, TituloMSG, MSG, Icone, Tipo)` | 13 / 55 | **SIM** (muitos pontos) | Cria `TViewMensagens`, seta 5 strings, `ShowModal`, retorna `bRespostaMSG` |
| 3 | `prcValidarCamposObrigatorios(Form)` | 14 / 75 | **NAO** | Varre `Components` com `Tag = 5` e exige `Hint` preenchido em `TEdit`/`TMaskEdit`/`TComboBox`/`TDBLookupComboBox` |
| 4 | `TrocaCaracterEspecial(aTexto, aLimExt)` | 15 / 143 | apenas interna (item 3) | Remove acentos (38 pares) e, opcionalmente, 48 caracteres extras |
| 5 | `fnc_sonumeros(AString)` | 16 / 165 | **SIM** | Retorna so digitos; usado para validar CNPJ (`uViewMain.pas:1688`, `unit_empresasDados.pas:258`) |
| 6 | `fnc_proximo_codigo(Tabela, Campo)` | 17 / 182 | **NAO** | `SELECT MAX(<Campo>) + 1 FROM <Tabela>` |
| 7 | `MD5(Value)` | 18 / 211 | **NAO** | `TIdHashMessageDigest5.HashStringAsHex` |
| 8 | `MakeRounded(Control)` | 19 / 223 | **SIM** | `CreateRoundRectRgn` + `EM_SETRECTNP` para arredondar controles |
| 9 | `ValidarCaracterString(S)` | 20 / 240 | **SIM** | `TRegEx.IsMatch(S, '^[A-Za-z][A-Za-z0-9_$#]*$')` - valida nome de usuario Oracle |
| 10 | `prcLimparCamposEditaveis(AOwner)` | 21 / 246 | **SIM** | Recursivo: limpa `TEdit`/`TMaskEdit` de um container |
| 11 | `fnc_contar_registros_tabela(NomeTabela)` | 22 / 266 | **SIM** | Valida nome com regex `^[A-Za-z0-9_]+$`, `SELECT COUNT(*) AS QTD FROM <tabela>` |
| 12 | `AppendToFile(FileName, Lines)` | 23 / 396 | **SIM** | `Append`/`Rewrite` + `Writeln` de `TStrings` (logs de exp/imp) |
| 13 | `SIAC_CriptografarSenha(Senha)` | 25 / 322 | **SIM** | Cifra deterministica de 90 digitos (15 caracteres x 6 digitos) |
| 14 | `SIAC_Padr` / `SIAC_Repetir` | 26-27 / 359, 368 | internas (item 13) | Padding a 15 caracteres e repeticao de string |
| 15 | `SIAC_IIfInt` / `SIAC_IIf` | 28-29 / 382, 387 | internas (item 13) | IIf sobre `Variant` |

## 3. Algoritmo `SIAC_CriptografarSenha` (linhas 322-357)

```
Senha := SIAC_Padr(Senha, 15)              // completa com espacos a direita
para i := 0..14:
    Complemento := (i=0) ? 0 : int(Codificado[i-1]) + (i*i - i)
    n := 17*i + Ord(Senha[i+1])*13 + 259 + i*Ord(Senha[i+1]) + (i^4 - i^2)
         + (i par ? i*3 : i+7) + Complemento
    Codificado.Add(FormatFloat('000000', n))
Result := concatenacao dos 15 blocos de 6 digitos (90 caracteres)
```

**Classificacao:** CONFIRMADO (codigo) / **SEG-006**: nao e hash - e uma codificacao deterministica reversivel, sem salt, compativel com o legado SIAC. O login envia esse valor ao SOAP (`uViewlogin.pas:128`).

## 4. Achados

| ID | Achado | Linha |
|---|---|---|
| BUG-001 | `fnc_proximo_codigo` usa `QryConsulta.Session := ...` **antes** de `QryConsulta := TOraQuery.Create(nil)` (linha 190 antes da 195) -> violacao de acesso; alem disso contem credenciais literais `'usuario','senha','servidor'` | 190-195 |
| SEG-007 | `Criptografia` XOR com chave (cifra fraca), porem sem uso no projeto | 37-53 |
| SEG-014 | `fnc_proximo_codigo` concatena `Tabela`/`Campo` sem validacao (SQL injection), mas esta inacessivel devido ao BUG-001 | 199 |
| TECH-017 | `MakeRounded` aplicado a formularios **depois** de `ShowModal` (`uViewMain.pas:1483-1484, 1496-1497`) - sem efeito visivel | 223-238 |
| TECH-018 | 5 funcoes sem uso (`Criptografia`, `prcValidarCamposObrigatorios`, `fnc_proximo_codigo`, `MD5`, `TrocaCaracterEspecial` externo) | varredura |

## 5. Evidencias

- `Classe.funcoes.pas:12-29` (interface), `:37-416` (implementacao).
- Varredura de referencias no diretorio `Fontes\*.pas` (31 ocorrencias).
