---
type: "Guia de manutenção"
title: "Design System SIAC"
description: "Tema, layout e controles VCL compartilhados pelo SAC."
tags: ["delphi","vcl","interface","dpi"]
sources:
  - id: "guia"
    resource: "./LEIA-ME.md"
  - id: "exemplo"
    resource: "./Exemplo/ExemploDesignSystem.dproj"
  - id: "sac"
    resource: "../../Fontes/Sac.dpr"
  - id: "janelas"
    resource: "./Siac.DesignSystem.Janelas.pas"
  - id: "icones"
    resource: "./Siac.DesignSystem.Icones.pas"
---

# Design System SIAC

Siga o [guia de código compartilhado](../AGENTS.md). Consulte o [guia dos componentes](LEIA-ME.md) para adotar o tema, os controles, o layout, a moldura e os ícones do Design System. Reutilize os controles e medidas existentes e preserve seu comportamento nas telas consumidoras.

- Expresse medidas compartilhadas em 96 DPI e use `SacPx` com `CurrentPPI` em cálculos de layout em execução. Preserve rótulos visíveis, foco, navegação por teclado e mensagens de pendência legíveis.
- Use `TSacJanelaSemTitulo` e `TSacBotoesJanela` nas telas com cabeçalho interno. Use `SacAplicarMolduraSemTitulo` para adaptar em execução um formulário vindo de outro pacote. Confira a janela inteira, incluindo os limites da área cliente, com a filha MDI restaurada, maximizando e voltando da minimização.
- Nas janelas restauradas e nos diálogos, use o contorno contínuo da biblioteca para delimitar cabeçalho, conteúdo e rodapé sobre a área de trabalho. Confira janelas abertas sobre um fundo da mesma cor. A janela principal MDI e as janelas maximizadas ocupam a área disponível até as bordas.
- Use os comandos do cabeçalho da tela principal como padrão. As janelas de rotina seguem as capacidades de `BorderIcons`. Os diálogos modais usam o ícone de fechar no cabeçalho e mantêm suas ações de confirmação e cancelamento.
- Use os símbolos de `TIconeSac` de acordo com a ação. Em botões que mostram apenas um ícone, mantenha `Caption` e `Hint` descritivos e preserve o foco de teclado.
- Alinhe o topo e a base dos quadros irmãos quando estiverem lado a lado. Calcule a altura a partir do maior conteúdo visível e volte a usar as alturas individuais ao empilhar os quadros.
- Use o [projeto de exemplo](Exemplo/ExemploDesignSystem.dproj) para conferir a alteração com dados em memória. Compile também o SAC e valide as telas afetadas em tamanho normal e compacto, a 96, 120 e 144 DPI.
