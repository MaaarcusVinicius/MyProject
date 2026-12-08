# 04-ELEMENTOS/ENUMS

Nenhum conceito nesta pasta.

**Motivo (CONFIRMADO):** varredura nas 28 unidades `.pas` do projeto nao encontrou declaracao `type X = (...)`. Os unicos enums identificados pertencem a unidades **externas** do repositorio SIAC: `TTipoSistema = (tsSIAC, tsCONFAT)` em `C:\sistemas\Repositorio\VarGlobal.pas` e `TSizeFonteTelaAguarde` em `C:\sistemas\Repositorio\TelaAguarde.pas`. Ambos estao fora do escopo desta analise e nao sao referenciados por `SiacDBManager`.

Valores que **parecem** enumeracoes, mas sao `Integer`/`string` literais no codigo: `ATipoContaIndex` (0..2), `AStatusIndex` (0..4), `AFiltroPeriodoIndex` (0..1), `AModoTexto` (0/1), `ItemIndex` de radio groups, `TIPO_ORIGEM`/`TIPO_ITEM` (`'SISTEMA'`/`'PERSONALIZADA'`). Ver [RN-000013](../../06-REGRAS-DE-NEGOCIO/RN-000013-filtros-financeiro.md) e [RN-000016](../../06-REGRAS-DE-NEGOCIO/RN-000016-parametros-e-logs.md).

Nao foram criados documentos ficticios para preencher a pasta.
