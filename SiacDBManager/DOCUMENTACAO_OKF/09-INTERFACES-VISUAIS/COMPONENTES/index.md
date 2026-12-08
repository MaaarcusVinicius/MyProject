# 09-INTERFACES-VISUAIS/COMPONENTES

Nenhum conceito nesta pasta.

**Motivo (CONFIRMADO):** o projeto nao declara **componentes VCL customizados** (nenhuma classe `TCustomControl`, `TGraphicControl`, `TFrame` ou registro `RegisterComponents`). Toda a interface usa componentes padrão VCL e de terceiros:

| Componente | Origem | Uso |
|---|---|---|
| `TSplitView`, `TCategoryButtons`, `TSearchBox`/`Vcl.WinXCtrls` | VCL | menus retrateis |
| `TACBrEnterTab` | ACBr (`siacPack`) | navegacao por Enter |
| `TfrxReport`, `TfrxDBDataset`, `TfrxPDFExport`, `TfrxXLSXExport` | FastReport 29 | relatorio |
| `TOraQuery`, `TOraScript`, `TOraDataSource`, `TOraSession` | ODAC/Devart | dados |
| `TIdSMTP`, `TIdMessage`, `TIdSSLIOHandlerSocketOpenSSL` | Indy | e-mail |
| `TProgressHelper` + `TfrmProgressBar` | projeto | progresso (helper de classe, nao componente) |
| `TImageList` / `TImage` + `.png`/`.bmp` | VCL | icones |

Os **desenhos customizados** (botoes "Remover" em celulas de `TDBGrid`, zebra em `TListView`) sao implementados em eventos `OnDrawColumnCell`/`OnCustomDrawItem`, documentados em [FORM-000001](../FORMULARIOS/FORM-000001-uviewmain.md) e [DOC-000005](../../04-ELEMENTOS/CLASSES/DOC-000005-tclasseconsultabd.md).

Nao foram criados documentos ficticios para preencher a pasta.
