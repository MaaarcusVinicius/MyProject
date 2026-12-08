unit Siac.DesignSystem.Controles;

interface

uses
  System.Classes, System.Types, Winapi.Messages, Vcl.Controls, Vcl.DBGrids,
  Vcl.ExtCtrls, Vcl.Graphics, Vcl.Grids, Vcl.StdCtrls, Vcl.ComCtrls,
  Siac.DesignSystem.Icones;

const
  WM_SAC_AJUSTAR_COLUNAS = WM_APP + 21;

type
  TSacPapelBotao = (sbSecundario, sbPrincipal, sbJanela, sbPerigo);
  TSacLayoutIcone = (liEsquerda, liTopo);
  TSacBotao = class(TButton)
  private
    FPapel: TSacPapelBotao;
    FPadraoAtivo, FSobre, FSomenteIcone: Boolean;
    FIcone: TIconeSac;
    FLayoutIcone: TSacLayoutIcone;
    procedure SetPapel(Value: TSacPapelBotao);
    procedure SetIcone(Value: TIconeSac);
    procedure SetSomenteIcone(Value: Boolean);
    procedure SetLayoutIcone(Value: TSacLayoutIcone);
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure CNDrawItem(var Message: TWMDrawItem); message CN_DRAWITEM;
    function TemSimbolo: Boolean;
    procedure DesenharSimbolo(Tela: TCanvas; Destino: TRect; Cor: TColor;
      Ativo: Boolean);
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure SetButtonStyle(ADefault: Boolean); override;
    property EmHover: Boolean read FSobre;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property Papel: TSacPapelBotao read FPapel write SetPapel default sbSecundario;
    property Icone: TIconeSac read FIcone write SetIcone default siNenhum;
    property SomenteIcone: Boolean read FSomenteIcone write SetSomenteIcone default False;
    property LayoutIcone: TSacLayoutIcone read FLayoutIcone write SetLayoutIcone default liEsquerda;
  end;

  TSacCampoTexto = class(TEdit)
  protected
    procedure ChangeScale(M, D: Integer; isDpiChange: Boolean); override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

  TSacCombo = class(TComboBox)
  private
    procedure AjustarAltura(Altura: Integer);
  protected
    procedure CreateWnd; override;
    procedure ChangeScale(M, D: Integer; isDpiChange: Boolean); override;
    procedure DrawItem(Index: Integer; Rect: TRect; State: TOwnerDrawState); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure AlinharAltura(Campo: TCustomEdit);
  end;

  TSacEstilizarCelulaEvent = procedure(Sender: TObject; Coluna: TColumn;
    Marcado: Boolean; var Texto: string; Fonte: TFont) of object;

  TSacGrade = class(TDBGrid)
  private
    FCompacta: Boolean;
    FCampoMarcacao: string;
    FCampoPendencia: string;
    FOnEstilizarCelula: TSacEstilizarCelulaEvent;
    FAjustarColunas: Boolean;
    FLarguraMinima, FLarguraMaxima: Integer;
    FAjusteEmCurso: Boolean;
    FUltimaLargura: Integer;
    procedure SetCompacta(Value: Boolean);
    procedure SetCampoMarcacao(const Value: string);
    procedure SetCampoPendencia(const Value: string);
    procedure SetAjustarColunas(Value: Boolean);
    procedure SetLarguraMinima(Value: Integer);
    procedure SetLarguraMaxima(Value: Integer);
    procedure AjustarAlturaLinhas(PPI: Integer);
    procedure WMSacAjustarColunas(var Msg: TMessage); message WM_SAC_AJUSTAR_COLUNAS;
  protected
    procedure ChangeScale(M, D: Integer; isDpiChange: Boolean); override;
    procedure Resize; override;
    procedure SetColumnAttributes; override;
    procedure DrawColumnCell(const Rect: TRect; DataCol: Integer;
      Column: TColumn; State: TGridDrawState); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure AjustarLarguras;
  published
    property Compacta: Boolean read FCompacta write SetCompacta default False;
    property CampoMarcacao: string read FCampoMarcacao write SetCampoMarcacao;
    property CampoPendencia: string read FCampoPendencia write SetCampoPendencia;
    property OnEstilizarCelula: TSacEstilizarCelulaEvent read FOnEstilizarCelula write FOnEstilizarCelula;
    property AjustarColunas: Boolean read FAjustarColunas write SetAjustarColunas default False;
    property LarguraMinima: Integer read FLarguraMinima write SetLarguraMinima default 70;
    property LarguraMaxima: Integer read FLarguraMaxima write SetLarguraMaxima default 260;
  end;

  TSacBarraStatus = class(TPanel)
  private
    FTexto: TLabel;
    FProgresso: TProgressBar;
  public
    constructor Create(AOwner: TComponent); override;
    procedure MostrarMensagem(const Texto: string; Erro: Boolean = False;
      ManterProgresso: Boolean = False);
    procedure MostrarProgresso(const Texto: string; Atual, Total: Integer);
    procedure EncerrarProgresso;
  end;

procedure SacAplicarGradeConsulta(Grade: TDBGrid);

implementation

uses
  System.Math, System.SysUtils, System.UITypes, Winapi.Windows, Data.DB,
  Vcl.Themes, Siac.DesignSystem.Tema;

constructor TSacBotao.Create(AOwner: TComponent);
begin
  inherited;
  Height := SacAlturaBotao;
end;

procedure TSacBotao.SetPapel(Value: TSacPapelBotao);
begin
  if FPapel = Value then Exit;
  FPapel := Value;
  Invalidate;
end;

procedure TSacBotao.SetIcone(Value: TIconeSac);
begin
  if FIcone = Value then Exit;
  FIcone := Value;
  Invalidate;
end;

procedure TSacBotao.SetSomenteIcone(Value: Boolean);
begin
  if FSomenteIcone = Value then Exit;
  FSomenteIcone := Value;
  Invalidate;
end;

procedure TSacBotao.SetLayoutIcone(Value: TSacLayoutIcone);
begin
  if FLayoutIcone = Value then Exit;
  FLayoutIcone := Value;
  Invalidate;
end;

function TSacBotao.TemSimbolo: Boolean;
begin
  Result := (Assigned(Images) and (ImageIndex >= 0)) or (FIcone <> siNenhum);
end;

procedure TSacBotao.DesenharSimbolo(Tela: TCanvas; Destino: TRect; Cor: TColor;
  Ativo: Boolean);
begin
  if Assigned(Images) and (ImageIndex >= 0) then
    Images.Draw(Tela, Destino.Left, Destino.Top, ImageIndex, Ativo)
  else if FIcone <> siNenhum then
    SacDesenharIcone(Tela, FIcone, Destino, Cor);
end;

procedure TSacBotao.CMMouseEnter(var Message: TMessage);begin
  inherited;
  FSobre := True;
  Invalidate;
end;

procedure TSacBotao.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  FSobre := False;
  Invalidate;
end;

procedure TSacBotao.CreateParams(var Params: TCreateParams);
begin
  inherited;
  Params.Style := (Params.Style and not $000F) or BS_OWNERDRAW;
end;

procedure TSacBotao.SetButtonStyle(ADefault: Boolean);
begin
  if FPadraoAtivo = ADefault then Exit;
  FPadraoAtivo := ADefault;
  Invalidate;
end;

procedure TSacBotao.CNDrawItem(var Message: TWMDrawItem);
var
  Tela: TCanvas;
  R, Texto, IconeR, Medida: TRect;
  Estado, Formato: UINT;
  EstadoUI: LRESULT;
  Lado, Intervalo, X, Y: Integer;
  Fundo, Borda, CorTexto: TColor;
  MostrarIcone, TemImagem, Ativo: Boolean;
begin
  Tela := TCanvas.Create;
  try
    Tela.Handle := Message.DrawItemStruct^.hDC;
    R := Message.DrawItemStruct^.rcItem;
    Estado := Message.DrawItemStruct^.itemState;
    StyleServices.DrawParentBackground(Handle, Tela.Handle, nil, False, @R);

    Tela.Font.Assign(Font);
    CorTexto := SacCorTexto;
    Fundo := SacCorSuperficie;
    Borda := SacCorBorda;
    if FPapel = sbJanela then
    begin
      Fundo := SacCorCabecalho;
      CorTexto := clWhite;
      if Estado and ODS_DISABLED <> 0 then
        CorTexto := SacCorBorda
      else if FSobre or (Estado and ODS_SELECTED <> 0) then
      begin
        Fundo := TColor($00645241);
        if FIcone = siFechar then
          Fundo := SacCorErro;
      end;
      Borda := Fundo;
    end
    else if Estado and ODS_DISABLED <> 0 then
    begin
      Fundo := SacCorSuperficiePressionada;
      CorTexto := SacCorTextoSecundario;
    end
    else if FPapel = sbPrincipal then
    begin
      Fundo := SacCorPrincipal;
      if FSobre or (Estado and ODS_SELECTED <> 0) then
        Fundo := SacCorPrincipalPressionada;
      Borda := Fundo;
      CorTexto := clWhite;
    end
    else if FPapel = sbPerigo then
    begin
      Fundo := SacCorErro;
      if FSobre or (Estado and ODS_SELECTED <> 0) then
        Fundo := TColor($0024248A);
      Borda := Fundo;
      CorTexto := clWhite;
    end
    else
    begin
      if FSobre then
        Fundo := SacCorSuperficieAlternada;
      if Estado and ODS_SELECTED <> 0 then
        Fundo := SacCorSuperficiePressionada;
      if FPadraoAtivo or (Estado and ODS_FOCUS <> 0) then
        Borda := SacCorPrincipal;
    end;

    SacDesenharSuperficie(Tela, R, SacPx(5, CurrentPPI), Fundo, Borda);
    Tela.Font.Color := CorTexto;
    Tela.Brush.Style := bsClear;
    Texto := R;
    InflateRect(Texto, -SacPx(8, CurrentPPI), -SacPx(4, CurrentPPI));
    EstadoUI := Perform(WM_QUERYUISTATE, 0, 0);
    Formato := DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS;
    if EstadoUI and UISF_HIDEACCEL <> 0 then
      Formato := Formato or DT_HIDEPREFIX;

    TemImagem := Assigned(Images) and (ImageIndex >= 0);
    Ativo := (Estado and ODS_DISABLED) = 0;

    Lado := SacPx(16, CurrentPPI);
    if FPapel = sbJanela then
      Lado := SacPx(18, CurrentPPI);
    if TemImagem then
      Lado := Images.Width;
    Intervalo := SacPx(6, CurrentPPI);
    Medida := Rect(0, 0, 0, 0);

    if FSomenteIcone then
    begin
      if not TemImagem then
        Lado := SacPx(20, CurrentPPI);
      X := R.Left + (R.Width - Lado) div 2;
      Y := R.Top + (R.Height - Lado) div 2;
      IconeR := Rect(X, Y, X + Lado, Y + Lado);
      DesenharSimbolo(Tela, IconeR, CorTexto, Ativo);
    end
    else if TemSimbolo and (FLayoutIcone = liTopo) then
    begin
      if not TemImagem then
        Lado := SacPx(24, CurrentPPI);
      IconeR := Rect(0, 0, Lado, Lado);
      OffsetRect(IconeR, R.Left + (R.Width - Lado) div 2,
        R.Top + SacPx(6, CurrentPPI));
      if IconeR.Bottom > R.Bottom - SacPx(16, CurrentPPI) then
        OffsetRect(IconeR, 0, R.Bottom - SacPx(16, CurrentPPI) - IconeR.Bottom);
      DesenharSimbolo(Tela, IconeR, CorTexto, Ativo);

      Texto := R;
      Texto.Top := IconeR.Bottom + SacPx(2, CurrentPPI);
      Texto.Left := R.Left + SacPx(4, CurrentPPI);
      Texto.Right := R.Right - SacPx(4, CurrentPPI);
      DrawText(Tela.Handle, PChar(Caption), Length(Caption), Texto,
        DT_CENTER or DT_VCENTER or DT_WORDBREAK or DT_NOPREFIX);
    end
    else
    begin
      if TemSimbolo then
        DrawText(Tela.Handle, PChar(Caption), Length(Caption), Medida,
          DT_SINGLELINE or DT_CALCRECT);
      MostrarIcone := TemSimbolo and
        (Medida.Width + Lado + Intervalo <= Texto.Width);
      if MostrarIcone then
      begin
        X := R.Left + (R.Width - (Lado + Intervalo + Medida.Width)) div 2;
        Y := R.Top + (R.Height - Lado) div 2;
        IconeR := Rect(X, Y, X + Lado, Y + Lado);
        DesenharSimbolo(Tela, IconeR, CorTexto, Ativo);
        Texto.Left := IconeR.Right + Intervalo;
        Formato := Formato and not DT_CENTER;
      end;
      DrawText(Tela.Handle, PChar(Caption), Length(Caption), Texto, Formato);
    end;
    if (Estado and ODS_FOCUS <> 0) and (EstadoUI and UISF_HIDEFOCUS = 0) then
    begin
      InflateRect(R, -SacPx(3, CurrentPPI), -SacPx(3, CurrentPPI));
      DrawFocusRect(Tela.Handle, R);
    end;
  finally
    Tela.Handle := 0;
    Tela.Free;
  end;
  Message.Result := 1;
end;

constructor TSacCampoTexto.Create(AOwner: TComponent);
begin
  inherited;
  ControlStyle := ControlStyle - [csSetCaption];
  AutoSize := False;
  Height := SacAlturaCampo;
end;

procedure TSacCampoTexto.ChangeScale(M, D: Integer; isDpiChange: Boolean);
begin
  inherited;
  if isDpiChange then
    Height := SacPx(SacAlturaCampo, M);
end;

constructor TSacCombo.Create(AOwner: TComponent);
begin
  inherited;
  Style := csOwnerDrawFixed;
  ItemHeight := SacAlturaItemCombo;
  Height := SacAlturaCampo;
end;

procedure TSacCombo.AjustarAltura(Altura: Integer);
var
  AlturaSelecao: LRESULT;
begin
  if Height = Altura then Exit;
  AlturaSelecao := SendMessage(Handle, CB_GETITEMHEIGHT, WPARAM(-1), 0);
  if (AlturaSelecao <> CB_ERR) and (Height <> Altura) then
    SendMessage(Handle, CB_SETITEMHEIGHT, WPARAM(-1), AlturaSelecao + Altura - Height);
end;

procedure TSacCombo.CreateWnd;
begin
  inherited;
  AjustarAltura(SacPx(SacAlturaCampo, CurrentPPI));
end;

procedure TSacCombo.ChangeScale(M, D: Integer; isDpiChange: Boolean);
begin
  inherited;
  if isDpiChange and HandleAllocated then
    AjustarAltura(SacPx(SacAlturaCampo, M));
end;

procedure TSacCombo.AlinharAltura(Campo: TCustomEdit);
begin
  HandleNeeded;
  AjustarAltura(Campo.Height);
end;

procedure TSacCombo.DrawItem(Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  Texto: string;
  Y: Integer;
begin
  if Assigned(OnDrawItem) or (Index < 0) then
  begin
    inherited;
    Exit;
  end;
  Texto := Items[Index];
  Y := Rect.Top + (Rect.Height - Canvas.TextHeight(Texto)) div 2;
  Canvas.TextRect(Rect, Rect.Left + SacPx(2, CurrentPPI), Y, Texto);
end;

procedure SacAplicarGradeConsulta(Grade: TDBGrid);
begin
  Grade.DoubleBuffered := True;
  Grade.Color := SacCorSuperficie;
  Grade.FixedColor := SacCorSuperficiePressionada;
  SacAplicarFonte(Grade.Font);
  Grade.TitleFont.Assign(Grade.Font);
  Grade.TitleFont.Style := [fsBold];
end;

constructor TSacGrade.Create(AOwner: TComponent);
begin
  inherited;
  FAjustarColunas := False;
  FLarguraMinima := 70;
  FLarguraMaxima := 260;
  FUltimaLargura := 0;
  SacAplicarGradeConsulta(Self);
  Options := [dgTitles, dgColumnResize, dgColLines, dgRowLines, dgRowSelect,
    dgAlwaysShowSelection];
  ReadOnly := True;
  DefaultDrawing := False;
  AjustarAlturaLinhas(96);
end;

procedure TSacGrade.AjustarAlturaLinhas(PPI: Integer);
var
  Altura: Integer;
begin
  if FCompacta then
    Altura := SacPx(SacAlturaLinhaCompacta, PPI)
  else
    Altura := SacPx(SacAlturaLinha, PPI);
  if DefaultRowHeight <> Altura then
    DefaultRowHeight := Altura;
  if (dgTitles in Options) and (RowCount > 0) and (RowHeights[0] <> Altura) then
    RowHeights[0] := Altura;
end;

procedure TSacGrade.SetColumnAttributes;
begin
  inherited;
  // O DBGrid mede as linhas novamente ao alterar colunas, fonte ou dataset.
  AjustarAlturaLinhas(CurrentPPI);
  if FAjustarColunas and not FAjusteEmCurso and HandleAllocated then
    PostMessage(Handle, WM_SAC_AJUSTAR_COLUNAS, 0, 0);
end;

procedure TSacGrade.SetCompacta(Value: Boolean);
begin
  if FCompacta = Value then Exit;
  FCompacta := Value;
  AjustarAlturaLinhas(CurrentPPI);
end;

procedure TSacGrade.SetCampoMarcacao(const Value: string);
begin
  if FCampoMarcacao = Value then Exit;
  FCampoMarcacao := Value;
  Invalidate;
end;

procedure TSacGrade.SetCampoPendencia(const Value: string);
begin
  if FCampoPendencia = Value then Exit;
  FCampoPendencia := Value;
  Invalidate;
end;

procedure TSacGrade.SetAjustarColunas(Value: Boolean);
begin
  if FAjustarColunas = Value then Exit;
  FAjustarColunas := Value;
  if FAjustarColunas then
    AjustarLarguras;
end;

procedure TSacGrade.SetLarguraMinima(Value: Integer);
begin
  if Value < 20 then Value := 20;
  if FLarguraMinima = Value then Exit;
  FLarguraMinima := Value;
  if FAjustarColunas then
    AjustarLarguras;
end;

procedure TSacGrade.SetLarguraMaxima(Value: Integer);
begin
  if Value < 60 then Value := 60;
  if FLarguraMaxima = Value then Exit;
  FLarguraMaxima := Value;
  if FAjustarColunas then
    AjustarLarguras;
end;

{ Ajusta a largura das colunas ao conteudo, limitada por LarguraMinima e
  LarguraMaxima, e distribui a sobra para preencher a grade. }
procedure TSacGrade.AjustarLarguras;
const
  Amostra = 150;
var
  I, J, Larg, LargTitulo, LargConteudo: Integer;
  Total, Sobra, Divisao, Resto, Visiveis, LimiteExpansao: Integer;
  Excesso, Redutivel, Piso, Corte: Integer;
  Col: TColumn;
  Campo: TField;
  Ds: TDataSet;
  Marca: TBookmark;
  Larguras: array of Integer;
begin
  if FAjusteEmCurso or not FAjustarColunas then Exit;
  if (Columns.Count = 0) or (DataSource = nil) then Exit;

  Ds := DataSource.DataSet;
  if (Ds = nil) or not Ds.Active then Exit;

  FAjusteEmCurso := True;
  BeginUpdate;
  try
    Canvas.Font.Assign(Font);
    SetLength(Larguras, Columns.Count);
    Total := 0;
    Visiveis := 0;

    for I := 0 to Columns.Count - 1 do
    begin
      Col := Columns[I];
      if not Col.Visible then Continue;

      LargTitulo := Canvas.TextWidth(Col.Title.Caption) + SacPx(28, CurrentPPI);
      LargConteudo := 0;

      Campo := nil;
      if Col.FieldName <> '' then
        Campo := Ds.FindField(Col.FieldName);

      if Assigned(Campo) then
      begin
        Marca := nil;
        Ds.DisableControls;
        try
          try
            Marca := Ds.GetBookmark;
            Ds.First;
            J := 0;
            while (not Ds.Eof) and (J < Amostra) do
            begin
              LargConteudo := Max(LargConteudo, Canvas.TextWidth(Campo.DisplayText));
              Ds.Next;
              Inc(J);
            end;
          except
            // conjuntos sem navegacao: usa apenas o titulo
          end;
        finally
          if Marca <> nil then
          begin
            if Ds.BookmarkValid(Marca) then
              Ds.GotoBookmark(Marca);
            Ds.FreeBookmark(Marca);
          end;
          Ds.EnableControls;
        end;
        Inc(LargConteudo, SacPx(18, CurrentPPI));
      end;

      Larg := Max(LargTitulo, LargConteudo);
      Larg := EnsureRange(Larg, SacPx(FLarguraMinima, CurrentPPI),
        SacPx(FLarguraMaxima, CurrentPPI));
      Col.Width := Larg;
      Larguras[I] := Larg;
      Inc(Total, Larg);
      Inc(Visiveis);
    end;

    if (Visiveis > 0) and (ClientWidth > Total) then
    begin
      Sobra := ClientWidth - Total - 2;
      Divisao := Sobra div Visiveis;
      Resto := Sobra mod Visiveis;
      LimiteExpansao := SacPx(FLarguraMaxima * 2, CurrentPPI);
      for I := 0 to Columns.Count - 1 do
      begin
        if not Columns[I].Visible then Continue;
        Larg := Larguras[I] + Divisao;
        if Resto > 0 then
        begin
          Inc(Larg);
          Dec(Resto);
        end;
        Columns[I].Width := Min(Larg, LimiteExpansao);
      end;
    end
    else if (Visiveis > 0) and (Total > ClientWidth) then
    begin
      // Conteudo nao cabe: reduz proporcionalmente ate o piso minimo.
      Excesso := Total - (ClientWidth - 2);
      Piso := SacPx(52, CurrentPPI);
      Redutivel := 0;
      for I := 0 to Columns.Count - 1 do
        if Columns[I].Visible then
          Inc(Redutivel, Max(0, Larguras[I] - Piso));

      if (Redutivel > 0) and (Excesso > 0) then
      begin
        if Excesso > Redutivel then
          Excesso := Redutivel;
        for I := 0 to Columns.Count - 1 do
        begin
          if not Columns[I].Visible then Continue;
          if Larguras[I] <= Piso then Continue;
          Corte := (Excesso * (Larguras[I] - Piso)) div Redutivel;
          Larguras[I] := Larguras[I] - Corte;
          Columns[I].Width := Larguras[I];
        end;
      end;
    end;

    FUltimaLargura := ClientWidth;
  finally
    EndUpdate;
    FAjusteEmCurso := False;
  end;
end;

procedure TSacGrade.WMSacAjustarColunas(var Msg: TMessage);
begin
  AjustarLarguras;
end;

procedure TSacGrade.Resize;
begin
  inherited;
  if FAjustarColunas and not FAjusteEmCurso and (ClientWidth <> FUltimaLargura) then
    AjustarLarguras;
end;

procedure TSacGrade.ChangeScale(M, D: Integer; isDpiChange: Boolean);
begin
  inherited;
  if isDpiChange then
    AjustarAlturaLinhas(M);
end;

procedure TSacGrade.DrawColumnCell(const Rect: TRect; DataCol: Integer;
  Column: TColumn; State: TGridDrawState);
const
  Alinhamentos: array[TAlignment] of UINT = (DT_LEFT, DT_RIGHT, DT_CENTER);
var
  Campo: TField;
  TemDados, Marcado: Boolean;
  R: TRect;
  Caixa: Integer;
  Flags: UINT;
  Texto: string;
begin
  if not DefaultDrawing then
  begin
    TemDados := DataLink.Active and (DataLink.RecordCount > 0);
    Campo := nil;
    if TemDados and (FCampoMarcacao <> '') then
      Campo := DataLink.DataSet.FindField(FCampoMarcacao);
    Marcado := Assigned(Campo) and (Campo.DataType = ftBoolean) and Campo.AsBoolean;

    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := Column.Color;
    if Marcado then
      Canvas.Brush.Color := SacCorMarcado
    else if (gdSelected in State) or (gdRowSelected in State) then
      Canvas.Brush.Color := SacCorSelecao
    else if (Column.Color = Color) and Odd(DataLink.ActiveRecord) then
      Canvas.Brush.Color := SacCorSuperficieAlternada;
    Canvas.FillRect(Rect);

    if Assigned(Campo) and (Campo = Column.Field) and (Campo.DataType = ftBoolean) then
    begin
      if Marcado then
      begin
        R := Rect;
        R.Right := R.Left + SacPx(4, CurrentPPI);
        Canvas.Brush.Color := SacCorPrincipal;
        Canvas.FillRect(R);
      end;
      Caixa := Min(SacPx(18, CurrentPPI), Min(Rect.Width, Rect.Height));
      R.Left := Rect.Left + (Rect.Width - Caixa) div 2;
      R.Top := Rect.Top + (Rect.Height - Caixa) div 2;
      R.Right := R.Left + Caixa;
      R.Bottom := R.Top + Caixa;
      Flags := DFCS_BUTTONCHECK;
      if Marcado then
        Flags := Flags or DFCS_CHECKED;
      if not Enabled then
        Flags := Flags or DFCS_INACTIVE;
      DrawFrameControl(Canvas.Handle, R, DFC_BUTTON, Flags);
    end
    else if TemDados and Assigned(Column.Field) then
    begin
      Texto := Column.Field.DisplayText;
      Canvas.Font.Assign(Column.Font);
      if (Texto <> '') and SameText(Column.FieldName, FCampoPendencia) then
        Canvas.Font.Color := SacCorErro;
      if Assigned(FOnEstilizarCelula) then
        FOnEstilizarCelula(Self, Column, Marcado, Texto, Canvas.Font);
      if not Enabled then
        Canvas.Font.Color := clGrayText;

      R := Rect;
      InflateRect(R, -SacPx(7, CurrentPPI), 0);
      Canvas.Brush.Style := bsClear;
      DrawText(Canvas.Handle, PChar(Texto), Length(Texto), R,
        Alinhamentos[Column.Alignment] or DT_VCENTER or DT_SINGLELINE or
        DT_END_ELLIPSIS or DT_NOPREFIX);
      Canvas.Brush.Style := bsSolid;
    end;

    if (gdFocused in State) and Focused then
      DrawFocusRect(Canvas.Handle, Rect);
  end;
  inherited;
end;

constructor TSacBarraStatus.Create(AOwner: TComponent);
begin
  inherited;
  SacAplicarSuperficie(Self, SacCorFundo);
  ShowCaption := False;
  Height := 40;
  TabStop := False;

  FProgresso := TProgressBar.Create(Self);
  FProgresso.Parent := Self;
  FProgresso.Height := 4;
  FProgresso.Align := alTop;
  FProgresso.Visible := False;

  FTexto := TLabel.Create(Self);
  FTexto.Parent := Self;
  FTexto.AutoSize := False;
  FTexto.Layout := tlCenter;
  FTexto.EllipsisPosition := epEndEllipsis;
  FTexto.WordWrap := True;
  FTexto.ParentShowHint := False;
  FTexto.ShowHint := True;
  FTexto.AlignWithMargins := True;
  FTexto.Margins.SetBounds(SacMargem, 0, SacMargem, 0);
  FTexto.Align := alClient;
  FTexto.Font.Color := SacCorTextoSecundario;
end;

procedure TSacBarraStatus.MostrarMensagem(const Texto: string; Erro, ManterProgresso: Boolean);
begin
  if not ManterProgresso then
    EncerrarProgresso;
  FTexto.Caption := Texto;
  FTexto.Hint := Texto;
  if Erro then
    FTexto.Font.Color := SacCorErro
  else
    FTexto.Font.Color := SacCorTextoSecundario;
end;

procedure TSacBarraStatus.MostrarProgresso(const Texto: string; Atual, Total: Integer);
begin
  MostrarMensagem(Texto, False, True);
  FProgresso.Max := Max(1, Total);
  FProgresso.Position := EnsureRange(Atual, 0, FProgresso.Max);
  FProgresso.Visible := True;
  FProgresso.Repaint;
end;

procedure TSacBarraStatus.EncerrarProgresso;
begin
  FProgresso.Visible := False;
end;

initialization
  RegisterClasses([TSacBotao, TSacCampoTexto, TSacCombo, TSacGrade, TSacBarraStatus]);

end.
