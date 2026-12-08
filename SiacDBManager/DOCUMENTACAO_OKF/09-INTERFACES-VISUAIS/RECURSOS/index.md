# 09-INTERFACES-VISUAIS/RECURSOS

## Recursos graficos (CONFIRMADO)

| Recurso | Local | Quantidade |
|---|---|---:|
| Icones `.png` | `Fontes\icones\` | 29 |
| Bitmaps `.bmp` | `Fontes\icones\` | 15 |
| JPEG | `Fontes\icones\` | 2 |
| `.ico` | `Fontes\` + `icones\` | 2 |
| Bitmaps de mensagem | `Fontes\ImageListMenssagensBPM\` | 8 |
| Imagens embutidas nos DFMs | `uViewMain.dfm` (1,56 MB), `Principal.dfm` (1,77 MB), `uViewlogin.dfm` (129 KB) | - |
| Layout FastReport | `Win32\Debug\Relatorios\Old_RelatorioFichaCadastro.fr3` | 1 |
| Referencias de origem | `Link Icons.txt` (Pictogrammers / Material Design Icons) | 1 |

## Caminhos esperados em runtime

`ExtractFilePath(Application.ExeName) + 'Arquivos\icones\<arquivo>'` - usado por `fnc_criar_menssagem` em ~20 pontos. O build Debug copia `Win32\Debug\Arquivos\icones\` com 9 arquivos; os demais icones ficam apenas em `Fontes\icones\` (**CFG-006**: possivel falha de deploy).

Icones citados no codigo: `icon_aviso.png`, `icon_erro.png`, `database_connection.png`, `database_error.png`, `HumanoDelete.png`, `HumanoConfirma.png`, `HumanoAviso.png`, `reduce_HumanoAviso.png`.

## Capturas de tela

**0 capturas de tela** no repositorio (B4 em [STATUS-ANALISE](../../STATUS-ANALISE.md)). Os `.png`/`.bmp` sao **icones e logos**, nao screenshots. As 12 telas foram documentadas por leitura de `.pas`/`.dfm`, sem conferencia visual.

Nao foram copiados binarios para o bundle: OKF e texto; imagens permanecem no repositorio original e sao citadas como evidencia.
