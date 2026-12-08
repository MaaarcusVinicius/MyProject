# 04-ELEMENTOS/INTERFACES

Nenhum conceito nesta pasta.

**Motivo (CONFIRMADO):** varredura nas 28 unidades `.pas` nao encontrou declaracao `interface` (no sentido Delphi de tipo `IInterface`), `class helper`, `record helper` ou generics. Todas as 17 classes derivam diretamente de `TObject`, `TComponent` ou de classes VCL (`TForm`, `TDataModule`), sem abstracao por contrato.

Consequencia para a migracao (DERIVADO): em Go, as fronteiras hoje implicitas (ex.: "algo que executa SQL", "algo que gera scripts") precisarao ser definidas explicitamente como `interface`s - ver [17-MIGRACAO-GO/MAPA-MIGRACAO.md](../../17-MIGRACAO-GO/MAPA-MIGRACAO.md).

Nao foram criados documentos ficticios para preencher a pasta.
