# 07-BANCO-DE-DADOS/CONSULTAS

Nenhum arquivo `.sql` autonomo nesta pasta.

**Motivo (CONFIRMADO):** todo SQL do SiacDBManager esta **embutido** em codigo Delphi (`.pas`) ou em componentes `TOraQuery`/`TOraScript` serializados nos `.dfm`. Nao existe diretorio de scripts SQL no projeto.

Os SQLs estao transcritos e referenciados em:

| SQL | Onde documentar |
|---|---|
| Listagem de empresas (`EMPRESAS` + 5 contagens) | [DAD-000001](../TABELAS/DAD-000001-empresas.md) |
| Detalhe da empresa (`EMPRESAS` + `CIDADES`) | [DAD-000001](../TABELAS/DAD-000001-empresas.md) |
| Consulta de titulos (`FINANCEIRO` + `CADASTROS`) | [DAD-000004](../TABELAS/DAD-000004-financeiro.md) |
| Geradores de `UPDATE`/`DELETE` por dicionario | [ANALISE-ScriptGenerators](../../04-ELEMENTOS/COMPONENTES/ANALISE-ScriptGenerators.md) |
| `UNION ALL` de contagem de linhas | [RN-000004](../../06-REGRAS-DE-NEGOCIO/RN-000004-contagem-linhas.md) |
| Parametros Oracle (~30 `UNION ALL`) | [DAD-000012](../TABELAS/DAD-000012-visoes-dinamicas.md) |
| Script `CREATE USER` + ~40 grants | [RN-000010](../../06-REGRAS-DE-NEGOCIO/RN-000010-criar-usuario.md) |
| Relatorio de cadastros | [FUNC-000016](../../05-FUNCIONALIDADES/FUNC-000016-relatorio-cadastros.md) |

Nao foram criados arquivos `.sql` ficticios para preencher a pasta.
