# Design System SIAC para VCL

Versão 0.2 · Delphi 12.1 / Studio 23 · Win32

A tela [Cobrança Sicoob](../../Fontes/GerarBancoSicoob.pas) usa a biblioteca nas abas **Preparar remessa** e **Arquivos gerados**. O exemplo **Consulta de títulos** usa dados fictícios em memória. É possível pesquisar, filtrar por situação e vencimento, marcar linhas e conferir a seleção.

## Abrir o exemplo

Abra [ExemploDesignSystem.dproj](Exemplo/ExemploDesignSystem.dproj) no Delphi 12.1, selecione **Windows 32-bit** e pressione **F9**. O projeto usa VCL e MIDAS do Delphi. O executável sai em `Exemplo\Win32\Debug` na configuração padrão.

1. Digite `Padaria` e pressione Enter. A grade mostra um título com pendência.
2. Clique em **Incluir** ou pressione Espaço com foco na grade. O rodapé atualiza o total dos títulos marcados no resultado atual.
3. Clique em **Conferir seleção**. A barra de status mostra o progresso da demonstração e informa a pendência.
4. Reduza a altura da janela. Os filtros e as linhas da grade passam ao modo compacto.
5. Arraste o cabeçalho, use o menu de janela com o botão direito e feche pelo botão **Fechar** ou por Esc.

## Usar em outro projeto

Adicione a pasta `Repositorio\DesignSystem` ao **Search path** de Win32. Inclua as units abaixo conforme o uso. O aplicativo pode compilar os componentes diretamente a partir dos fontes.

| Unit | Conteúdo |
| --- | --- |
| `Siac.DesignSystem.Tema` | Paleta, fonte, medidas em 96 DPI, `SacPx`, `SacAplicarFonte` e `SacAplicarSuperficie`. |
| `Siac.DesignSystem.Controles` | Botão, campo de texto, combo, grade de consulta e barra de status. |
| `Siac.DesignSystem.Layout` | `SacPosicionarLinhaAbaixo` posiciona uma segunda linha e ajusta a altura do painel. |
| `Siac.DesignSystem.Janelas` | Contorno, cabeçalho interno, comandos de janela e ajuste da maximização à área útil. |
| `Siac.DesignSystem.Icones` | Símbolos vetoriais por finalidade e desenho de superfícies arredondadas. |

### Componentes

| Componente | Uso |
| --- | --- |
| `TSacBotao` | Use `Papel := sbPrincipal` para a ação principal da seção. O padrão `sbSecundario` serve às demais ações e `sbPerigo` marca ações destrutivas (excluir, desativar). Defina `Icone` com o símbolo da ação e `LayoutIcone := liTopo` para botões em bloco, com o símbolo acima do texto, como os atalhos de backup. O botão preserva o texto em espaços estreitos e indica passagem do mouse, foco, pressionamento e desabilitação. Os eventos e a navegação do `TButton` continuam disponíveis. |
| `TSacBotoesJanela` | Agrupa os ícones da tela principal no canto direito do cabeçalho. As áreas clicáveis medem 34 px e os ícones medem 18 px a 96 DPI. O grupo segue `BorderIcons` e alterna Maximizar e Restaurar conforme o estado da janela. |
| `TSacIcone` | Mostra um símbolo em um cabeçalho ou em uma seção. Defina `Icone` e `Cor` e dimensione com `SacPx`. Use `SacDesenharIcone` ao desenhar em um `Canvas` existente. |
| `TSacCampoTexto` e `TSacCombo` | Partem da mesma altura de 29 px em 96 DPI. Use um rótulo visível com `FocusControl`. O combo tem seleção por lista e preserva a altura ao abri-la. `AlinharAltura(Edit)` permite parear o combo com um edit de uma tela legada. |
| `TSacGrade` | Grade de consulta somente leitura. Vincule o `DataSource` e defina as colunas. `CampoMarcacao` aponta para um campo booleano e desenha a caixa de marcação. `CampoPendencia` realça o texto do campo escolhido. `OnEstilizarCelula` permite ajustar o texto e a fonte de uma célula, como na coluna **Validação** da Cobrança Sicoob. A tela implementa a alteração da marcação em `OnCellClick` e `OnKeyDown`. |
| `TSacBarraStatus` | `MostrarMensagem(Texto, Erro)` exibe o resultado e oculta o progresso por padrão. Use `MostrarMensagem(Texto, Erro, True)` para atualizar o texto enquanto a operação continua. `MostrarProgresso(Texto, Atual, Total)` atualiza ambos e `EncerrarProgresso` oculta a barra. Chame os métodos na thread da interface. |

O exemplo cria os controles em código. Para usar a paleta do Delphi, abra [SiacDesignSystemVcl.dpk](SiacDesignSystemVcl.dpk), compile o pacote para Win32 e instale-o no IDE. Os componentes ficam na aba **SIAC**. Inclua `Siac.DesignSystem.Controles` no `uses` dos formulários com esses componentes no DFM.

### Moldura e cabeçalho

Herde de `TSacJanelaSemTitulo` e mantenha o `Caption` descritivo para o Windows e a navegação entre janelas. Nas janelas restauradas e nos diálogos, a biblioteca desenha um contorno de 1 px a 96 DPI em `SacCorBorda`. Ele envolve o cabeçalho, o conteúdo e o rodapé e separa a janela da área de trabalho. Na janela principal MDI e nas janelas maximizadas, a área cliente vai até as bordas. A faixa de redimensionamento só atua em janelas restauradas que suportam redimensionamento. Formulários de outro pacote podem receber o mesmo tratamento em execução com `SacAplicarMolduraSemTitulo`.

Em um cabeçalho existente, aplique `SacCorCabecalho`, vincule o arraste com `SacVincularCabecalho` e crie `TSacBotoesJanela.Create(Self, PainelCabecalho, SacEspacoCurto)`. Reserve à esquerda do grupo o espaço para o título e as ações da tela. Passe o botão de fechar existente como quarto argumento quando ele tiver um manipulador próprio. Em diálogos, `SacCriarCabecalho(Self, Caption, siBusca)` cria o cabeçalho com o ícone de fechar.

Nos diálogos, mantenha Esc no cancelamento com `Cancel := True` e use `Default := True` quando Enter puder confirmar a ação principal. O cabeçalho permite arrastar e abrir o menu de janela com o botão direito. O duplo clique alterna o estado das janelas que oferecem maximização. As janelas maximizadas ocupam a área útil do monitor ou, para filhas MDI, a área de trabalho da janela principal. A faixa de janelas recolhidas do MDI mantém o nome visível para restauração.

Use ícones consistentes para a mesma ação, por exemplo `siBusca`, `siSalvar`, `siImprimir` e `siFechar`. Use `SomenteIcone := True` para ações compactas com um símbolo inequívoco. Preserve um `Caption` descritivo, configure `Hint` com `ShowHint := True` e mantenha o acesso por teclado.

### Aplicar ao formulário

O trecho abaixo usa o painel, os rótulos, os campos de data e a grade já criados pela tela. O formulário calcula `Compacto` conforme o espaço necessário para suas ações e sua grade.

```pascal
uses
  Siac.DesignSystem.Tema, Siac.DesignSystem.Controles, Siac.DesignSystem.Layout;

// Na criacao do formulario
SacAplicarFonte(Font);
Color := SacCorFundo;
SacAplicarSuperficie(PainelFiltros);

Busca := TSacCampoTexto.Create(Self);
Busca.Parent := PainelFiltros;
RotuloBusca.FocusControl := Busca;

// No layout, depois de posicionar a primeira linha
SacPosicionarLinhaAbaixo(PainelFiltros, Busca,
  [RotuloDe, DataDe, RotuloAte, DataAte], Compacto);
Grade.Compacta := Compacto;
```

As medidas compartilhadas usam 96 DPI como referência. Use `SacPx(Valor, CurrentPPI)` ao calcular posições em execução. A linha secundária parte da borda inferior do campo de referência, com 12 px de intervalo no modo normal e 8 px no compacto. O formulário de exemplo ajusta seu layout no redimensionamento e na mudança de DPI.

Quando dois quadros ocupam a mesma linha, meça seus conteúdos e aplique a maior altura aos dois. Posicione a seção seguinte a partir da base comum. Ao empilhar os quadros no modo compacto, use a altura própria de cada um. Na tela inicial do SAC, esse padrão acomoda até cinco acessos recentes mantendo os quadros alinhados.

### Tela principal do SAC

A tela inicial funciona como janela principal MDI e mantém a navegação disponível ao abrir uma rotina. Ao fechar a última janela filha, os atalhos voltam a ocupar a área de trabalho. O seletor **Outros > Layout da tela principal** permite escolher o layout por estação e aplica a preferência na próxima abertura. [Guia da interface do SAC](../../Fontes/AGENTS.md#interface-vcl)

Prefira um rótulo visível por campo. Reserve o `TextHint` para uma orientação que acrescente informação ao rótulo. Mostre pendências em texto e mantenha a navegação por Tab, Enter para buscar e Espaço para marcar. Use a barra de status para mensagens acionáveis.

## Exemplo de pedido para um agente LLM

> Leia este guia e o formulário em `Exemplo/ExemploDesignSystem.Formulario.pas`. Aplique o Design System SIAC à tela de consulta indicada. Reutilize a moldura, os ícones e os controles compartilhados e mantenha os eventos, consultas e regras da tela. Use rótulos visíveis, uma ação principal por seção e os estados de seleção e pendência da grade. Compile em Delphi 12.1/Win32 e confira o layout em tamanho normal e compacto, a 96, 120 e 144 DPI. Informe as alterações e o que foi validado.

Para reproduzir uma tela com os mesmos estilos, comece pelas units de tema e controles. O formulário de exemplo mostra a composição completa, com os handlers de busca, seleção e feedback.
