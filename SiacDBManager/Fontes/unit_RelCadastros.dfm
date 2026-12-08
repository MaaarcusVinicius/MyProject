object uViewRelCadastros: TuViewRelCadastros
  Left = 0
  Top = 0
  BorderStyle = bsSizeToolWin
  Caption = 'Relat'#243'rios de cadastros'
  ClientHeight = 378
  ClientWidth = 592
  Color = clWhite
  DefaultMonitor = dmMainForm
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poMainFormCenter
  OnCreate = FormCreate
  TextHeight = 15
  object pnl_fundoRelCadastros: TPanel
    Left = 0
    Top = 0
    Width = 592
    Height = 378
    Align = alClient
    BevelOuter = bvNone
    Color = clWhite
    ParentBackground = False
    TabOrder = 0
    object pnl_barraCadastros: TPanel
      Left = 0
      Top = 0
      Width = 592
      Height = 56
      Align = alTop
      BevelOuter = bvNone
      Color = clWhite
      ParentBackground = False
      TabOrder = 0
      object ico_relCadastros: TSacIcone
        Left = 24
        Top = 18
        Width = 20
        Height = 20
        Cor = clWhite
        Icone = siRelatorios
      end
      object lbl_nomeTela: TLabel
        Left = 56
        Top = 0
        Width = 512
        Height = 56
        AutoSize = False
        Caption = 'Relat'#243'rios de cadastros'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -17
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        Layout = tlCenter
      end
    end
    object pnl_nomeTela: TPanel
      Left = 0
      Top = 310
      Width = 592
      Height = 68
      Align = alBottom
      BevelOuter = bvNone
      Color = clWhite
      ParentBackground = False
      TabOrder = 1
      object pnl_containerEdtRel: TPanel
        Left = 24
        Top = 17
        Width = 150
        Height = 34
        BevelOuter = bvNone
        Color = clWhite
        ParentBackground = False
        TabOrder = 0
        object edt_editRelCadastro: TSacBotao
          Left = 0
          Top = 0
          Width = 150
          Height = 34
          Cursor = crHandPoint
          Caption = 'Editar relat'#243'rio'
          TabOrder = 0
          OnClick = edt_editRelCadastroClick
          Icone = siEditar
        end
      end
      object pnl_botoes: TPanel
        Left = 314
        Top = 17
        Width = 254
        Height = 34
        BevelOuter = bvNone
        Color = clWhite
        ParentBackground = False
        TabOrder = 1
        object btn_confirma: TSacBotao
          Left = 0
          Top = 0
          Width = 134
          Height = 34
          Cursor = crHandPoint
          Caption = 'Visualizar'
          TabOrder = 0
          OnClick = btn_confirmaClick
          Icone = siImprimir
          Papel = sbPrincipal
        end
        object btn_cancelar: TSacBotao
          Left = 144
          Top = 0
          Width = 110
          Height = 34
          Cursor = crHandPoint
          Caption = 'Sair'
          TabOrder = 1
          OnClick = btn_cancelarClick
          Icone = siFechar
        end
      end
    end
    object lbl_descricao: TLabel
      Left = 24
      Top = 88
      Width = 544
      Height = 40
      AutoSize = False
      Caption = 
        'Visualize a ficha de cadastro gerada a partir da base atual ou ab' +
        'ra o editor de relat'#243'rios.'
      WordWrap = True
    end
  end

  object qry_relCadastros: TOraQuery
    SQL.Strings = (
      'SELECT '
      '       CAD.CADASTRO_ID,'
      '       CAD.COMPL_CADASTRO_ID,'
      '       CAD.RAZAO_SOCIAL,'
      '       CAD.CODIGO_CLIENTE,'
      '       CAD.FANTASIA,'
      '       CAD.ENDERECO_FAT,'
      '       CAD.BAIRRO_FAT,'
      '       CAD.CIDADE_FAT_ID,'
      '       CIF.NOME AS CIDADE_FAT_NOME,'
      '       CIF.ESTADO_ID AS ESTADO_FAT_ID,'
      '       CAD.CEP_FAT,'
      '       CAD.DDD_FAT,'
      '       CAD.FONE_VOZ_FAT,'
      '       CAD.INSC_ESTADUAL,'
      '       CAD.ENDERECO_COB,'
      '       CAD.BAIRRO_COB,'
      '       CAD.CIDADE_COB_ID,'
      '       CIC.NOME AS CIDADE_COB_NOME,'
      '       CIC.ESTADO_ID AS ESTADO_COB_ID,'
      '       CAD.CEP_COB,'
      '       CAD.DDD_COB,'
      '       CAD.FONE_VOZ_COB,'
      '       CAD.TIPO_CLIENTE_ID,'
      '       TIP.DESCRICAO AS TIPO_CLIENTE_NOME,'
      '       CAD.VENDEDOR_ID,'
      '       FUN.NOME AS VENDEDOR_NOME,'
      '       CAD.ROTA_ID,'
      '       ROT.DESCRICAO AS NOME_ROTA,'
      '       CON.CONDICAO_ID,'
      '       CON.DESCRICAO,'
      '       CAD.E_MAIL,'
      '       REG.REGIAO_ID,'
      '       REG.DESCRICAO AS NOME_REGIAO,'
      '       CAD1.FONE_CELULAR,'
      '              DECODE(CAD.TIPO_CADASTRO,'
      '              '#39'A'#39','
      '              '#39' Cliente / Fornecedor / Ind'#250'stria'#39','
      '              '#39'C'#39','
      '              '#39'Cliente'#39','
      '              '#39'O'#39','
      '              '#39'Conv'#234'nio'#39','
      '              '#39'D'#39','
      '              '#39'Cliente / Transportadora'#39','
      '              '#39'B'#39','
      '              '#39'Fornecedor/Ind'#250'stria'#39','
      '              '#39'E'#39','
      '              '#39'Fornecedor/Conv'#234'nio'#39','
      '              '#39'F'#39','
      '              '#39'Fornecedor'#39','
      '              '#39'I'#39','
      '              '#39'Ind'#250'stria'#39','
      '              '#39'T'#39','
      '              '#39'Transportadora'#39') TIPO_CADASTRO'
      '  FROM CADASTROS CAD,'
      '       ROTAS ROT,'
      '       FUNCIONARIOS FUN,'
      '       TIPOS_CLIENTES TIP,'
      '       CLIENTE_OBSERVACAO OBS,'
      '       CIDADES CIF,'
      '       CIDADES CIC,'
      '       CONDICOES CON,'
      '       REGIOES REG,'
      '       CADASTROS1 CAD1'
      ' WHERE 1=1'
      '   AND CAD.ROTA_ID           = ROT.ROTA_ID(+)'
      '   AND CAD.VENDEDOR_ID       = FUN.FUNCIONARIO_ID(+)'
      '   AND CAD.TIPO_CLIENTE_ID   = TIP.TIPO_CLIENTE_ID(+)'
      '   AND CAD.CADASTRO_ID       = OBS.CADASTRO_ID(+)'
      '   AND CAD.COMPL_CADASTRO_ID = OBS.COMPL_CADASTRO_ID(+)'
      '   AND CAD.CADASTRO_ID       = CAD1.CADASTRO_ID'
      '   AND CAD.COMPL_CADASTRO_ID = CAD1.COMPL_CADASTRO_ID'
      '   AND CAD.CIDADE_FAT_ID     = CIF.CIDADE_ID'
      '   AND CAD.CIDADE_COB_ID     = CIC.CIDADE_ID'
      '   AND CAD.CONDICAO_ID       = CON.CONDICAO_ID(+)'
      '   AND CAD.REGIAO_ID         = REG.REGIAO_ID(+)'
      '   and CAD.Razao_Social like '#39#39' || '#39'%'#39
      ' order by'
      
        '          nvl(CAD.RAZAO_SOCIAL,CAD.FANTASIA), cad.cadastro_id, c' +
        'ad.compl_cadastro_id')
    Active = False
    Left = 312
    Top = 88
  end
  object ds_relCadastros: TOraDataSource
    DataSet = qry_relCadastros
    Left = 216
    Top = 96
  end
  object relatorioCadastro: TfrxReport
    Version = '2022.3'
    DotMatrixReport = False
    IniFile = '\Software\Fast Reports'
    PreviewOptions.Buttons = [pbPrint, pbLoad, pbSave, pbExport, pbZoom, pbFind, pbOutline, pbPageSetup, pbTools, pbEdit, pbNavigator, pbExportQuick, pbCopy, pbSelection]
    PreviewOptions.Zoom = 1.000000000000000000
    PrintOptions.Printer = 'Padr'#227'o'
    PrintOptions.PrintOnSheet = 0
    ReportOptions.CreateDate = 46092.559194907400000000
    ReportOptions.LastChange = 46092.600676782410000000
    ScriptLanguage = 'PascalScript'
    ScriptText.Strings = (
      ''
      'begin'
      ''
      'end.')
    Left = 416
    Top = 88
    Datasets = <
      item
        DataSet = Frx_cadastro
        DataSetName = 'frx_cadastro'
      end>
    Variables = <>
    Style = <
      item
        Name = 'Title'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -16
        Font.Name = 'Arial'
        Font.Style = [fsBold]
        Frame.Typ = []
        Fill.BackColor = clGray
      end
      item
        Name = 'Header'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clMaroon
        Font.Height = -13
        Font.Name = 'Arial'
        Font.Style = [fsBold]
        Frame.Typ = []
      end
      item
        Name = 'Group header'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clMaroon
        Font.Height = -13
        Font.Name = 'Arial'
        Font.Style = [fsBold]
        Frame.Typ = []
        Fill.BackColor = 16053492
      end
      item
        Name = 'Data'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Arial'
        Font.Style = []
        Frame.Typ = []
      end
      item
        Name = 'Group footer'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Arial'
        Font.Style = [fsBold]
        Frame.Typ = []
      end
      item
        Name = 'Header line'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Arial'
        Font.Style = []
        Frame.Typ = [ftBottom]
        Frame.Width = 2.000000000000000000
      end>
    object Data: TfrxDataPage
      Height = 1000.000000000000000000
      Width = 1000.000000000000000000
    end
    object Page1: TfrxReportPage
      Orientation = poLandscape
      PaperWidth = 297.000000000000000000
      PaperHeight = 210.000000000000000000
      PaperSize = 9
      LeftMargin = 10.000000000000000000
      RightMargin = 10.000000000000000000
      TopMargin = 10.000000000000000000
      BottomMargin = 10.000000000000000000
      Frame.Typ = []
      MirrorMode = []
      object MasterData1: TfrxMasterData
        FillType = ftBrush
        FillGap.Top = 0
        FillGap.Left = 0
        FillGap.Bottom = 0
        FillGap.Right = 0
        Frame.Typ = []
        Height = 521.575140000000000000
        Top = 102.047310000000000000
        Width = 1046.929810000000000000
        DataSet = Frx_cadastro
        DataSetName = 'frx_cadastro'
        RowCount = 0
        object Shape4: TfrxShapeView
          AllowVectorExport = True
          Left = 11.338590000000000000
          Top = 45.354360000000000000
          Width = 1020.473100000000000000
          Height = 204.094620000000000000
          Frame.Typ = []
        end
        object Shape3: TfrxShapeView
          AllowVectorExport = True
          Left = 11.338590000000000000
          Top = 291.023810000000000000
          Width = 1020.473100000000000000
          Height = 143.622140000000000000
          Frame.Typ = []
        end
        object Shape2: TfrxShapeView
          AllowVectorExport = True
          Left = 11.338590000000000000
          Top = 442.205010000000000000
          Width = 1020.473100000000000000
          Height = 60.472480000000000000
          Frame.Typ = []
        end
        object Memo2: TfrxMemoView
          AllowVectorExport = True
          Left = 15.118120000000000000
          Top = 68.031540000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'CADASTRO_ID')
          ParentFont = False
          Style = 'Header'
        end
        object Memo3: TfrxMemoView
          AllowVectorExport = True
          Left = 189.015770000000000000
          Top = 68.031540000000000000
          Width = 355.212740000000000000
          Height = 18.897650000000000000
          DataField = 'CADASTRO_ID'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."CADASTRO_ID"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo4: TfrxMemoView
          AllowVectorExport = True
          Left = 15.118120000000000000
          Top = 86.929190000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'COMPL_CADASTRO_ID')
          ParentFont = False
          Style = 'Header'
        end
        object Memo5: TfrxMemoView
          AllowVectorExport = True
          Left = 189.015770000000000000
          Top = 86.929190000000000000
          Width = 355.378170000000000000
          Height = 18.897650000000000000
          DataField = 'COMPL_CADASTRO_ID'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."COMPL_CADASTRO_ID"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo6: TfrxMemoView
          AllowVectorExport = True
          Left = 15.118120000000000000
          Top = 105.826840000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'RAZAO_SOCIAL')
          ParentFont = False
          Style = 'Header'
        end
        object Memo7: TfrxMemoView
          AllowVectorExport = True
          Left = 189.015770000000000000
          Top = 105.826840000000000000
          Width = 354.692950000000000000
          Height = 18.897650000000000000
          DataField = 'RAZAO_SOCIAL'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."RAZAO_SOCIAL"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo8: TfrxMemoView
          AllowVectorExport = True
          Left = 15.118120000000000000
          Top = 124.724490000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'CODIGO_CLIENTE')
          ParentFont = False
          Style = 'Header'
        end
        object Memo9: TfrxMemoView
          AllowVectorExport = True
          Left = 189.015770000000000000
          Top = 124.724490000000000000
          Width = 353.905690000000000000
          Height = 18.897650000000000000
          DataField = 'CODIGO_CLIENTE'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."CODIGO_CLIENTE"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo10: TfrxMemoView
          AllowVectorExport = True
          Left = 15.118120000000000000
          Top = 143.622140000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'FANTASIA')
          ParentFont = False
          Style = 'Header'
        end
        object Memo11: TfrxMemoView
          AllowVectorExport = True
          Left = 189.015770000000000000
          Top = 143.622140000000000000
          Width = 354.692950000000000000
          Height = 18.897650000000000000
          DataField = 'FANTASIA'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."FANTASIA"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo12: TfrxMemoView
          AllowVectorExport = True
          Left = 15.118120000000000000
          Top = 317.480520000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'ENDERECO_FAT')
          ParentFont = False
          Style = 'Header'
        end
        object Memo13: TfrxMemoView
          AllowVectorExport = True
          Left = 189.015770000000000000
          Top = 317.480520000000000000
          Width = 300.582560000000000000
          Height = 18.897650000000000000
          DataField = 'ENDERECO_FAT'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."ENDERECO_FAT"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo14: TfrxMemoView
          AllowVectorExport = True
          Left = 15.118120000000000000
          Top = 336.378170000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'BAIRRO_FAT')
          ParentFont = False
          Style = 'Header'
        end
        object Memo15: TfrxMemoView
          AllowVectorExport = True
          Left = 189.015770000000000000
          Top = 336.378170000000000000
          Width = 300.590600000000000000
          Height = 18.897650000000000000
          DataField = 'BAIRRO_FAT'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."BAIRRO_FAT"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo16: TfrxMemoView
          AllowVectorExport = True
          Left = 15.118120000000000000
          Top = 355.275820000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'CIDADE_FAT_ID')
          ParentFont = False
          Style = 'Header'
        end
        object Memo17: TfrxMemoView
          AllowVectorExport = True
          Left = 189.015770000000000000
          Top = 355.275820000000000000
          Width = 300.992270000000000000
          Height = 18.897650000000000000
          DataField = 'CIDADE_FAT_ID'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."CIDADE_FAT_ID"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo18: TfrxMemoView
          AllowVectorExport = True
          Left = 15.118120000000000000
          Top = 374.173470000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'CIDADE_FAT_NOME')
          ParentFont = False
          Style = 'Header'
        end
        object Memo19: TfrxMemoView
          AllowVectorExport = True
          Left = 189.015770000000000000
          Top = 374.173470000000000000
          Width = 301.779530000000000000
          Height = 18.897650000000000000
          DataField = 'CIDADE_FAT_NOME'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."CIDADE_FAT_NOME"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo20: TfrxMemoView
          AllowVectorExport = True
          Left = 15.118120000000000000
          Top = 393.071120000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'ESTADO_FAT_ID')
          ParentFont = False
          Style = 'Header'
        end
        object Memo21: TfrxMemoView
          AllowVectorExport = True
          Left = 189.015770000000000000
          Top = 393.071120000000000000
          Width = 302.464750000000000000
          Height = 18.897650000000000000
          DataField = 'ESTADO_FAT_ID'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."ESTADO_FAT_ID"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo22: TfrxMemoView
          AllowVectorExport = True
          Left = 15.118120000000000000
          Top = 411.968770000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'CEP_FAT')
          ParentFont = False
          Style = 'Header'
        end
        object Memo23: TfrxMemoView
          AllowVectorExport = True
          Left = 189.015770000000000000
          Top = 411.968770000000000000
          Width = 300.992270000000000000
          Height = 18.897650000000000000
          DataField = 'CEP_FAT'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."CEP_FAT"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo24: TfrxMemoView
          AllowVectorExport = True
          Left = 15.118120000000000000
          Top = 464.882190000000000000
          Width = 79.409400000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'DDD_FAT')
          ParentFont = False
          Style = 'Header'
        end
        object Memo25: TfrxMemoView
          AllowVectorExport = True
          Left = 94.527520000000000000
          Top = 464.882190000000000000
          Width = 108.590600000000000000
          Height = 18.897650000000000000
          DataField = 'DDD_FAT'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."DDD_FAT"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo26: TfrxMemoView
          AllowVectorExport = True
          Left = 207.874150000000000000
          Top = 464.882190000000000000
          Width = 117.204700000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'FONE_VOZ_FAT')
          ParentFont = False
          Style = 'Header'
        end
        object Memo27: TfrxMemoView
          AllowVectorExport = True
          Left = 325.078850000000000000
          Top = 464.882190000000000000
          Width = 159.354360000000000000
          Height = 18.897650000000000000
          DataField = 'FONE_VOZ_FAT'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."FONE_VOZ_FAT"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo28: TfrxMemoView
          AllowVectorExport = True
          Left = 15.118120000000000000
          Top = 166.299320000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'INSC_ESTADUAL')
          ParentFont = False
          Style = 'Header'
        end
        object Memo29: TfrxMemoView
          AllowVectorExport = True
          Left = 189.015770000000000000
          Top = 166.299320000000000000
          Width = 355.889920000000000000
          Height = 18.897650000000000000
          DataField = 'INSC_ESTADUAL'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."INSC_ESTADUAL"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo30: TfrxMemoView
          AllowVectorExport = True
          Left = 532.913730000000000000
          Top = 317.480520000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'ENDERECO_COB')
          ParentFont = False
          Style = 'Header'
        end
        object Memo31: TfrxMemoView
          AllowVectorExport = True
          Left = 706.811380000000000000
          Top = 317.480520000000000000
          Width = 281.684910000000000000
          Height = 18.897650000000000000
          DataField = 'ENDERECO_COB'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."ENDERECO_COB"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo32: TfrxMemoView
          AllowVectorExport = True
          Left = 532.913730000000000000
          Top = 336.378170000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'BAIRRO_COB')
          ParentFont = False
          Style = 'Header'
        end
        object Memo33: TfrxMemoView
          AllowVectorExport = True
          Left = 706.811380000000000000
          Top = 332.598640000000000000
          Width = 289.252010000000000000
          Height = 18.897650000000000000
          DataField = 'BAIRRO_COB'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."BAIRRO_COB"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo34: TfrxMemoView
          AllowVectorExport = True
          Left = 532.913730000000000000
          Top = 355.275820000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'CIDADE_COB_ID')
          ParentFont = False
          Style = 'Header'
        end
        object Memo35: TfrxMemoView
          AllowVectorExport = True
          Left = 706.811380000000000000
          Top = 355.275820000000000000
          Width = 353.905690000000000000
          Height = 18.897650000000000000
          DataField = 'CIDADE_COB_ID'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."CIDADE_COB_ID"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo36: TfrxMemoView
          AllowVectorExport = True
          Left = 532.913730000000000000
          Top = 374.173470000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'CIDADE_COB_NOME')
          ParentFont = False
          Style = 'Header'
        end
        object Memo37: TfrxMemoView
          AllowVectorExport = True
          Left = 706.811380000000000000
          Top = 374.173470000000000000
          Width = 354.692950000000000000
          Height = 18.897650000000000000
          DataField = 'CIDADE_COB_NOME'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."CIDADE_COB_NOME"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo38: TfrxMemoView
          AllowVectorExport = True
          Left = 532.913730000000000000
          Top = 393.071120000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'ESTADO_COB_ID')
          ParentFont = False
          Style = 'Header'
        end
        object Memo39: TfrxMemoView
          AllowVectorExport = True
          Left = 706.811380000000000000
          Top = 393.071120000000000000
          Width = 355.378170000000000000
          Height = 18.897650000000000000
          DataField = 'ESTADO_COB_ID'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."ESTADO_COB_ID"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo40: TfrxMemoView
          AllowVectorExport = True
          Left = 532.913730000000000000
          Top = 411.968770000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'CEP_COB')
          ParentFont = False
          Style = 'Header'
        end
        object Memo41: TfrxMemoView
          AllowVectorExport = True
          Left = 706.811380000000000000
          Top = 411.968770000000000000
          Width = 353.905690000000000000
          Height = 18.897650000000000000
          DataField = 'CEP_COB'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."CEP_COB"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo42: TfrxMemoView
          AllowVectorExport = True
          Left = 15.118120000000000000
          Top = 480.000310000000000000
          Width = 83.188930000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'DDD_COB')
          ParentFont = False
          Style = 'Header'
        end
        object Memo43: TfrxMemoView
          AllowVectorExport = True
          Left = 94.527520000000000000
          Top = 480.000310000000000000
          Width = 101.031540000000000000
          Height = 18.897650000000000000
          DataField = 'DDD_COB'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."DDD_COB"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo44: TfrxMemoView
          AllowVectorExport = True
          Left = 207.874150000000000000
          Top = 480.000310000000000000
          Width = 117.204700000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'FONE_VOZ_COB')
          ParentFont = False
          Style = 'Header'
        end
        object Memo45: TfrxMemoView
          AllowVectorExport = True
          Left = 325.078850000000000000
          Top = 480.000310000000000000
          Width = 159.354360000000000000
          Height = 18.897650000000000000
          DataField = 'FONE_VOZ_COB'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."FONE_VOZ_COB"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo46: TfrxMemoView
          AllowVectorExport = True
          Left = 532.913730000000000000
          Top = 94.488250000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'TIPO_CLIENTE_ID')
          ParentFont = False
          Style = 'Header'
        end
        object Memo47: TfrxMemoView
          AllowVectorExport = True
          Left = 706.811380000000000000
          Top = 94.488250000000000000
          Width = 353.905690000000000000
          Height = 18.897650000000000000
          DataField = 'TIPO_CLIENTE_ID'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."TIPO_CLIENTE_ID"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo48: TfrxMemoView
          AllowVectorExport = True
          Left = 532.913730000000000000
          Top = 113.385900000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'TIPO_CLIENTE_NOME')
          ParentFont = False
          Style = 'Header'
        end
        object Memo49: TfrxMemoView
          AllowVectorExport = True
          Left = 706.811380000000000000
          Top = 113.385900000000000000
          Width = 353.504020000000000000
          Height = 18.897650000000000000
          DataField = 'TIPO_CLIENTE_NOME'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."TIPO_CLIENTE_NOME"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo50: TfrxMemoView
          AllowVectorExport = True
          Left = 15.118120000000000000
          Top = 211.653680000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'VENDEDOR_ID')
          ParentFont = False
          Style = 'Header'
        end
        object Memo51: TfrxMemoView
          AllowVectorExport = True
          Left = 189.015770000000000000
          Top = 211.653680000000000000
          Width = 353.905690000000000000
          Height = 18.897650000000000000
          DataField = 'VENDEDOR_ID'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."VENDEDOR_ID"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo52: TfrxMemoView
          AllowVectorExport = True
          Left = 15.118120000000000000
          Top = 230.551330000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'VENDEDOR_NOME')
          ParentFont = False
          Style = 'Header'
        end
        object Memo53: TfrxMemoView
          AllowVectorExport = True
          Left = 189.015770000000000000
          Top = 230.551330000000000000
          Width = 354.692950000000000000
          Height = 18.897650000000000000
          DataField = 'VENDEDOR_NOME'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."VENDEDOR_NOME"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo54: TfrxMemoView
          AllowVectorExport = True
          Left = 532.913730000000000000
          Top = 136.063080000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'ROTA_ID')
          ParentFont = False
          Style = 'Header'
        end
        object Memo55: TfrxMemoView
          AllowVectorExport = True
          Left = 706.811380000000000000
          Top = 136.063080000000000000
          Width = 354.023810000000000000
          Height = 18.897650000000000000
          DataField = 'ROTA_ID'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."ROTA_ID"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo56: TfrxMemoView
          AllowVectorExport = True
          Left = 532.913730000000000000
          Top = 154.960730000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'NOME_ROTA')
          ParentFont = False
          Style = 'Header'
        end
        object Memo57: TfrxMemoView
          AllowVectorExport = True
          Left = 706.811380000000000000
          Top = 154.960730000000000000
          Width = 354.692950000000000000
          Height = 18.897650000000000000
          DataField = 'NOME_ROTA'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."NOME_ROTA"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo58: TfrxMemoView
          AllowVectorExport = True
          Left = 532.913730000000000000
          Top = 173.858380000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'CONDICAO_ID')
          ParentFont = False
          Style = 'Header'
        end
        object Memo59: TfrxMemoView
          AllowVectorExport = True
          Left = 706.811380000000000000
          Top = 173.858380000000000000
          Width = 353.905690000000000000
          Height = 18.897650000000000000
          DataField = 'CONDICAO_ID'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."CONDICAO_ID"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo60: TfrxMemoView
          AllowVectorExport = True
          Left = 532.913730000000000000
          Top = 192.756030000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'DESCRICAO')
          ParentFont = False
          Style = 'Header'
        end
        object Memo61: TfrxMemoView
          AllowVectorExport = True
          Left = 706.811380000000000000
          Top = 192.756030000000000000
          Width = 353.504020000000000000
          Height = 18.897650000000000000
          DataField = 'DESCRICAO'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."DESCRICAO"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo62: TfrxMemoView
          AllowVectorExport = True
          Left = 532.913730000000000000
          Top = 480.000310000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'E_MAIL')
          ParentFont = False
          Style = 'Header'
        end
        object Memo64: TfrxMemoView
          AllowVectorExport = True
          Left = 532.913730000000000000
          Top = 211.653680000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'REGIAO_ID')
          ParentFont = False
          Style = 'Header'
        end
        object Memo65: TfrxMemoView
          AllowVectorExport = True
          Left = 706.811380000000000000
          Top = 211.653680000000000000
          Width = 357.685220000000000000
          Height = 18.897650000000000000
          DataField = 'REGIAO_ID'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."REGIAO_ID"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo66: TfrxMemoView
          AllowVectorExport = True
          Left = 532.913730000000000000
          Top = 230.551330000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'NOME_REGIAO')
          ParentFont = False
          Style = 'Header'
        end
        object Memo67: TfrxMemoView
          AllowVectorExport = True
          Left = 706.811380000000000000
          Top = 230.551330000000000000
          Width = 357.283550000000000000
          Height = 18.897650000000000000
          DataField = 'NOME_REGIAO'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."NOME_REGIAO"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo68: TfrxMemoView
          AllowVectorExport = True
          Left = 532.913730000000000000
          Top = 464.882190000000000000
          Width = 124.763760000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'FONE_CELULAR')
          ParentFont = False
          Style = 'Header'
        end
        object Memo69: TfrxMemoView
          AllowVectorExport = True
          Left = 646.338900000000000000
          Top = 464.882190000000000000
          Width = 212.267780000000000000
          Height = 18.897650000000000000
          DataField = 'FONE_CELULAR'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."FONE_CELULAR"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo70: TfrxMemoView
          AllowVectorExport = True
          Left = 15.118120000000000000
          Top = 188.976500000000000000
          Width = 155.000000000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clMaroon
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'TIPO_CADASTRO')
          ParentFont = False
          Style = 'Header'
        end
        object Memo71: TfrxMemoView
          AllowVectorExport = True
          Left = 189.015770000000000000
          Top = 188.976500000000000000
          Width = 356.606370000000000000
          Height = 18.897650000000000000
          DataField = 'TIPO_CADASTRO'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."TIPO_CADASTRO"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo76: TfrxMemoView
          AllowVectorExport = True
          Left = 15.118120000000000000
          Top = 442.205010000000000000
          Width = 98.267780000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'CONTATOS:')
          ParentFont = False
        end
        object Memo77: TfrxMemoView
          AllowVectorExport = True
          Left = 15.118120000000000000
          Top = 291.023810000000000000
          Width = 98.267780000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'ENDERE'#199'O')
          ParentFont = False
        end
        object Memo63: TfrxMemoView
          AllowVectorExport = True
          Left = 589.645950000000000000
          Top = 480.000310000000000000
          Width = 389.889300000000000000
          Height = 18.897650000000000000
          DataField = 'E_MAIL'
          DataSet = Frx_cadastro
          DataSetName = 'frx_cadastro'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Frame.Typ = []
          Memo.UTF8W = (
            '[frx_cadastro."E_MAIL"]')
          ParentFont = False
          Style = 'Data'
        end
        object Memo78: TfrxMemoView
          AllowVectorExport = True
          Left = 15.118120000000000000
          Top = 45.354360000000000000
          Width = 166.299320000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'INFORMA'#199#213'ES GERAIS')
          ParentFont = False
        end
      end
      object PageFooter1: TfrxPageFooter
        FillType = ftBrush
        FillGap.Top = 0
        FillGap.Left = 0
        FillGap.Bottom = 0
        FillGap.Right = 0
        Frame.Typ = []
        Height = 26.456710000000000000
        Top = 684.094930000000000000
        Width = 1046.929810000000000000
        object Memo72: TfrxMemoView
          Align = baWidth
          AllowVectorExport = True
          Width = 1046.929810000000000000
          Frame.Typ = [ftTop]
          Frame.Width = 2.000000000000000000
        end
        object Memo73: TfrxMemoView
          AllowVectorExport = True
          Top = 1.000000000000000000
          Height = 22.677180000000000000
          AutoWidth = True
          Frame.Typ = []
          Memo.UTF8W = (
            '[Date] [Time]')
        end
        object Memo74: TfrxMemoView
          Align = baRight
          AllowVectorExport = True
          Left = 971.339210000000000000
          Top = 1.000000000000000000
          Width = 75.590600000000000000
          Height = 22.677180000000000000
          Frame.Typ = []
          HAlign = haRight
          Memo.UTF8W = (
            'Page [Page#]')
        end
      end
      object PageHeader1: TfrxPageHeader
        FillType = ftBrush
        FillGap.Top = 0
        FillGap.Left = 0
        FillGap.Bottom = 0
        FillGap.Right = 0
        Frame.Typ = []
        Height = 22.677180000000000000
        Top = 18.897650000000000000
        Width = 1046.929810000000000000
        object Shape1: TfrxShapeView
          Align = baClient
          AllowVectorExport = True
          Width = 1046.929810000000000000
          Height = 22.677180000000000000
          Fill.BackColor = 16774348
          Frame.Typ = []
        end
        object Memo75: TfrxMemoView
          Align = baCenter
          AllowVectorExport = True
          Left = 430.866420000000000000
          Top = 1.779530000000000000
          Width = 185.196970000000000000
          Height = 18.897650000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -16
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Frame.Typ = []
          Memo.UTF8W = (
            'FICHA DE CADASTRO')
          ParentFont = False
        end
      end
    end
  end
  object Frx_cadastro: TfrxDBDataset
    UserName = 'frx_cadastro'
    CloseDataSource = False
    DataSet = qry_relCadastros
    BCDToCurrency = False
    DataSetOptions = []
    Left = 496
    Top = 88
  end
  object frxPDFExport1: TfrxPDFExport
    UseFileCache = True
    ShowProgress = True
    OverwritePrompt = False
    DataOnly = False
    EmbedFontsIfProtected = False
    InteractiveFormsFontSubset = 'A-Z,a-z,0-9,#43-#47 '
    OpenAfterExport = False
    PrintOptimized = False
    Outline = False
    Background = False
    HTMLTags = True
    Quality = 95
    Author = 'FastReport'
    Subject = 'FastReport PDF export'
    Creator = 'FastReport'
    ProtectionFlags = [ePrint, eModify, eCopy, eAnnot]
    HideToolbar = False
    HideMenubar = False
    HideWindowUI = False
    FitWindow = False
    CenterWindow = False
    PrintScaling = False
    PdfA = False
    PDFStandard = psNone
    PDFVersion = pv17
    Left = 432
    Top = 216
  end
  object frxXLSXExport1: TfrxXLSXExport
    UseFileCache = True
    ShowProgress = True
    OverwritePrompt = False
    DataOnly = False
    ChunkSize = 0
    OpenAfterExport = False
    PictureType = gpPNG
    Left = 488
    Top = 216
  end
end
