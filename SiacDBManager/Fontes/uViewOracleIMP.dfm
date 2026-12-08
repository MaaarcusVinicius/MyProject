object ViewOracleIMP: TViewOracleIMP
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu]
  BorderStyle = bsSizeToolWin
  BorderWidth = 1
  Caption = ' DBA Oracle - Importar Banco de Dados'
  ClientHeight = 597
  ClientWidth = 571
  Color = clWhite
  CustomTitleBar.Height = 31
  CustomTitleBar.SystemHeight = False
  CustomTitleBar.ShowCaption = False
  CustomTitleBar.ShowIcon = False
  CustomTitleBar.SystemColors = False
  CustomTitleBar.SystemButtons = False
  CustomTitleBar.BackgroundColor = clWhite
  CustomTitleBar.ForegroundColor = 65793
  CustomTitleBar.InactiveBackgroundColor = clWhite
  CustomTitleBar.InactiveForegroundColor = 10066329
  CustomTitleBar.ButtonForegroundColor = 65793
  CustomTitleBar.ButtonBackgroundColor = clWhite
  CustomTitleBar.ButtonHoverForegroundColor = 65793
  CustomTitleBar.ButtonHoverBackgroundColor = 16053492
  CustomTitleBar.ButtonPressedForegroundColor = 65793
  CustomTitleBar.ButtonPressedBackgroundColor = 15395562
  CustomTitleBar.ButtonInactiveForegroundColor = 10066329
  CustomTitleBar.ButtonInactiveBackgroundColor = clWhite
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  StyleElements = [seFont, seClient]
  StyleName = 'Windows'
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 15
  object pnl_containerFundo: TPanel
    AlignWithMargins = True
    Left = 3
    Top = 3
    Width = 565
    Height = 591
    Align = alClient
    BevelOuter = bvNone
    Color = clSilver
    ParentBackground = False
    TabOrder = 0
    object pnl_containerOpcoes: TPanel
      AlignWithMargins = True
      Left = 1
      Top = 1
      Width = 563
      Height = 589
      Align = alClient
      BevelOuter = bvNone
      Color = clWhite
      ParentBackground = False
      TabOrder = 0
      object pnl_containerTop: TPanel
        Left = 0
        Top = 0
        Width = 563
        Height = 52
        Align = alTop
        BevelOuter = bvNone
        Color = clWhite
        ParentBackground = False
        TabOrder = 0
        object ico_oracleImport: TSacIcone
          Left = 20
          Top = 16
          Width = 20
          Height = 20
          Cor = clWhite
          Icone = siBanco
        end
        object lbl_oracleImport: TLabel
          Left = 52
          Top = 0
          Width = 491
          Height = 52
          AutoSize = False
          Caption = 'Importa'#231#227'o de banco de dados'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -17
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          Layout = tlCenter
        end
      end
      object pnl_containerTabelas: TPanel
        Left = 0
        Top = 309
        Width = 563
        Height = 280
        Align = alBottom
        BevelOuter = bvNone
        Color = clWhite
        ParentBackground = False
        TabOrder = 1
        object pnl_containerAddTabelas: TPanel
          Left = 0
          Top = 0
          Width = 563
          Height = 50
          Align = alTop
          BevelOuter = bvNone
          Color = clWhite
          ParentBackground = False
          TabOrder = 0
          object chk_tabelasPersonalizada: TCheckBox
            Left = 24
            Top = 17
            Width = 140
            Height = 17
            Caption = 'Personalizar tabelas'
            TabOrder = 0
            OnClick = chk_tabelasPersonalizadaClick
          end
          object cbb_addExclude: TSacCombo
            Left = 176
            Top = 12
            Width = 110
            Height = 29
            TabOrder = 1
            Text = 'Tables'
            Items.Strings = (
              'Tables')
          end
          object edt_inserirTabelas: TSacCampoTexto
            Left = 294
            Top = 12
            Width = 190
            Height = 29
            CharCase = ecUpperCase
            Enabled = False
            TabOrder = 2
            TextHint = 'Nome da tabela'
            OnKeyDown = edt_inserirTabelasKeyDown
          end
          object btn_addTabelas: TSacBotao
            Left = 494
            Top = 10
            Width = 44
            Height = 34
            Caption = 'Adicionar tabela'
            Enabled = False
            TabOrder = 3
            OnClick = btn_addTabelasClick
            Icone = siConferido
            SomenteIcone = True
          end
        end
        object pnl_containerBotoesLista: TPanel
          Left = 507
          Top = 50
          Width = 56
          Height = 230
          Align = alRight
          BevelOuter = bvNone
          Color = clWhite
          ParentBackground = False
          TabOrder = 1
          object btn_addTabelasLista: TSacBotao
            Left = 6
            Top = 16
            Width = 44
            Height = 34
            Caption = 'Colar lista de tabelas'
            Enabled = False
            TabOrder = 0
            OnClick = btn_addTabelasListaClick
            Icone = siNota
            SomenteIcone = True
          end
          object btn_excluirItem: TSacBotao
            Left = 6
            Top = 58
            Width = 44
            Height = 34
            Caption = 'Excluir tabela selecionada'
            Enabled = False
            TabOrder = 1
            OnClick = btn_excluirItemClick
            Icone = siExcluir
            SomenteIcone = True
          end
        end
        object pnl_containerDbgrid: TPanel
          Left = 0
          Top = 50
          Width = 507
          Height = 230
          Align = alClient
          BevelOuter = bvNone
          Color = clWhite
          ParentBackground = False
          TabOrder = 2
          object dbgrd_containerTabelasPersonalizadas: TSacGrade
            AlignWithMargins = True
            Left = 20
            Top = 8
            Width = 479
            Height = 214
            Margins.Left = 20
            Margins.Top = 8
            Margins.Right = 8
            Margins.Bottom = 8
            Align = alClient
            DataSource = ds_dbgridImp
            Enabled = False
            TabOrder = 0
            TitleFont.Charset = DEFAULT_CHARSET
            TitleFont.Color = clWindowText
            TitleFont.Height = -12
            TitleFont.Name = 'Segoe UI'
            TitleFont.Style = [fsBold]
            OnKeyDown = dbgrd_containerTabelasPersonalizadasKeyDown
            Columns = <
              item
                Expanded = False
                FieldName = 'NOME_TABELA'
                Title.Caption = 'Tabela'
                Width = 440
                Visible = True
              end>
          end
        end
      end
      object pnl_container: TPanel
        Left = 0
        Top = 52
        Width = 563
        Height = 257
        Align = alClient
        BevelOuter = bvNone
        Color = clWhite
        ParentBackground = False
        TabOrder = 2
        object lbl_userExport: TLabel
          Left = 24
          Top = 16
          Width = 120
          Height = 15
          Caption = 'Usu'#225'rio de origem'
        end
        object lbl_usuarioDestino: TLabel
          Left = 158
          Top = 16
          Width = 120
          Height = 15
          Caption = 'Usu'#225'rio de destino'
        end
        object lbl_oracleServer: TLabel
          Left = 292
          Top = 16
          Width = 150
          Height = 15
          Caption = 'Servidor'
        end
        object lbl_diretorioArquivo: TLabel
          Left = 24
          Top = 80
          Width = 515
          Height = 15
          Caption = 'Arquivo de origem'
        end
        object lbl_status_pasta: TLabel
          Left = 24
          Top = 136
          Width = 515
          Height = 16
          AutoSize = False
          Caption = 'Informativo'
          EllipsisPosition = epEndEllipsis
        end
        object lbl_status: TLabel
          Left = 24
          Top = 158
          Width = 515
          Height = 16
          AutoSize = False
          Caption = 'Informativo'
          EllipsisPosition = epEndEllipsis
        end
        object edt_userExport: TSacCampoTexto
          Left = 24
          Top = 34
          Width = 120
          Height = 29
          CharCase = ecUpperCase
          TabOrder = 0
          Text = 'ADMIN'
        end
        object edt_userDestino: TSacCampoTexto
          Left = 158
          Top = 34
          Width = 120
          Height = 29
          CharCase = ecUpperCase
          TabOrder = 1
        end
        object cbx_tnsAlias: TSacCombo
          Left = 292
          Top = 34
          Width = 150
          Height = 29
          TabOrder = 2
          Text = 'TnsAliasOracle'
        end
        object chk_UtilizarImpDP: TCheckBox
          Left = 448
          Top = 40
          Width = 115
          Height = 17
          Caption = 'Utilizar IMPDP'
          TabOrder = 3
          OnClick = chk_UtilizarImpDPClick
        end
        object edt_diretorioArquivo: TSacCampoTexto
          Left = 24
          Top = 98
          Width = 515
          Height = 29
          CharCase = ecUpperCase
          TabOrder = 4
        end
        object btn_carregarArquivo: TSacBotao
          Left = 324
          Top = 190
          Width = 110
          Height = 34
          Cursor = crHandPoint
          Caption = 'Procurar'
          TabOrder = 5
          OnClick = btn_carregarArquivoClick
          Icone = siPasta
        end
        object btn_importar: TSacBotao
          Left = 444
          Top = 190
          Width = 95
          Height = 34
          Cursor = crHandPoint
          Caption = 'Executar'
          TabOrder = 6
          OnClick = btn_importarClick
          Icone = siConferido
          Papel = sbPrincipal
        end
      end
    end
  end
  object ds_dbgridImp: TDataSource
    Left = 317
    Top = 483
  end
  object dataSet_dbgridImp: TClientDataSet
    Aggregates = <>
    Params = <>
    Left = 189
    Top = 475
  end
end
