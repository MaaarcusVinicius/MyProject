object ViewMensagens: TViewMensagens
  Left = 0
  Top = 0
  BorderStyle = bsNone
  ClientHeight = 240
  ClientWidth = 680
  Color = clWhite
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnClose = FormClose
  OnKeyDown = FormKeyDown
  OnShow = FormShow
  TextHeight = 17
  object pnl_fundo: TPanel
    Left = 0
    Top = 0
    Width = 680
    Height = 240
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object shp_fundo: TShape
      Left = 0
      Top = 0
      Width = 680
      Height = 240
      Align = alClient
      ExplicitLeft = 128
      ExplicitTop = 80
      ExplicitWidth = 65
      ExplicitHeight = 65
    end
    object lbl_titulo_janela: TLabel
      Left = 24
      Top = 16
      Width = 74
      Height = 17
      Caption = 'ATEN'#199#195'O'
      Transparent = True
    end
    object pnl_linhaCabecario: TPanel
      Left = 24
      Top = 42
      Width = 632
      Height = 1
      BevelOuter = bvNone
      Color = clBtnShadow
      ParentBackground = False
      TabOrder = 0
    end
    object img_icone: TImage
      Left = 24
      Top = 62
      Width = 64
      Height = 64
      Center = True
      Proportional = True
      Stretch = True
    end
    object lbl_titulo_menssagem: TLabel
      Left = 108
      Top = 62
      Width = 548
      Height = 24
      Caption = 'T'#237'tulo'
      Transparent = True
    end
    object lbl_msg: TLabel
      Left = 108
      Top = 94
      Width = 548
      Height = 76
      AutoSize = False
      Caption = 'Texto Mensagem'
      Transparent = True
      WordWrap = True
    end
    object btn_sim: TSacBotao
      Left = 384
      Top = 184
      Width = 132
      Height = 34
      Cursor = crHandPoint
      Caption = 'SIM (ENTER)'
      TabOrder = 1
      OnClick = btn_simClick
    end
    object btn_nao: TSacBotao
      Left = 524
      Top = 184
      Width = 132
      Height = 34
      Cursor = crHandPoint
      Caption = 'N'#195'O (ESC)'
      TabOrder = 2
      OnClick = btn_naoClick
    end
  end
end
