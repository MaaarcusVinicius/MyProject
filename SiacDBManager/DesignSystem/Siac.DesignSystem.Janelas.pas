unit Siac.DesignSystem.Janelas;

interface

uses
  System.Classes, System.Types, Winapi.Messages, Vcl.Controls, Vcl.ExtCtrls,
  Vcl.Forms, Siac.DesignSystem.Controles, Siac.DesignSystem.Icones;

type
  TSacJanelaSemTitulo = class(TForm)
  private
    FTituloNativo: Boolean;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure CreateWnd; override;
    procedure WndProc(var Message: TMessage); override;
    property TituloNativo: Boolean read FTituloNativo write FTituloNativo;
  end;

  TSacBotoesJanela = class(TPanel)
  private
    FMinimizar, FMaximizar, FFechar: TSacBotao;
    procedure Minimizar(Sender: TObject);
    procedure MaximizarRestaurar(Sender: TObject);
    procedure Fechar(Sender: TObject);
    procedure AtualizarEstado;
  protected
    procedure Resize; override;
  public
    constructor Create(Formulario: TForm; Cabecalho: TWinControl; Margem: Integer;
      BotaoFechar: TSacBotao = nil; ApenasFechar: Boolean = False); reintroduce;
    property FecharJanela: TSacBotao read FFechar;
  end;

function SacCriarBotaoJanela(Dono: TComponent; Cabecalho: TWinControl;
  const Titulo: string; Icone: TIconeSac; Acao: TNotifyEvent): TSacBotao;
procedure SacAplicarMolduraSemTitulo(Formulario: TForm);
procedure SacVincularCabecalho(Formulario: TForm; Cabecalho: TControl);
function SacCriarCabecalho(Formulario: TForm; const Titulo: string; Icone: TIconeSac): TPanel;

implementation

uses
  System.Math, Winapi.Windows, Vcl.Graphics, Vcl.StdCtrls, Siac.DesignSystem.Tema;

type
  TControleAcesso = class(TControl);

  TMolduraSac = class(TComponent)
  private
    FFormulario: TForm;
    FProcAnterior: TWndMethod;
    procedure Processar(var Msg: TMessage);
  public
    constructor Create(Formulario: TForm); reintroduce;
    destructor Destroy; override;
  end;

  TArrasteSac = class(TComponent)
  private
    procedure Mover(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure AlternarMaximizacao(Sender: TObject);
  public
    constructor Create(Formulario: TForm; Cabecalho: TControl); reintroduce;
  end;

const
  BordasEstendidas = WS_EX_CLIENTEDGE or WS_EX_WINDOWEDGE or WS_EX_DLGMODALFRAME;
  NomeBotoesJanela = 'SacBotoesDaJanela';
  LadoBotaoJanela = 34;

procedure LimparEstilo(var Estilo: DWORD; FilhaMDI: Boolean);
begin
  // A faixa do MDI identifica as janelas recolhidas pelo nome.
  if not FilhaMDI or (Estilo and WS_MINIMIZE = 0) then
    Estilo := Estilo and not WS_CAPTION;
end;

procedure RemoverLegenda(Formulario: TForm);
var
  Janela: HWND;
  Estilo, Extendido: DWORD;
begin
  Janela := Formulario.Handle;
  Estilo := GetWindowLong(Janela, GWL_STYLE);
  LimparEstilo(Estilo, Formulario.FormStyle = fsMDIChild);
  SetWindowLong(Janela, GWL_STYLE, Estilo);
  Extendido := GetWindowLong(Janela, GWL_EXSTYLE);
  SetWindowLong(Janela, GWL_EXSTYLE, Extendido and not BordasEstendidas);
  SetWindowPos(Janela, 0, 0, 0, 0, 0,
    SWP_FRAMECHANGED or SWP_NOMOVE or SWP_NOSIZE or SWP_NOZORDER or SWP_NOACTIVATE);
end;

procedure AjustarPosicao(Formulario: TForm; Posicao: PWindowPos);
var
  Janela: HWND;
  Limites, AreaUtil: TRect;
  MonitorDestino: TMonitor;
  Estilo, NovoEstilo: Longint;
  Maximizada, FilhaMDI: Boolean;
begin
  if not Formulario.HandleAllocated then Exit;
  Janela := Formulario.Handle;
  FilhaMDI := Formulario.FormStyle = fsMDIChild;
  Maximizada := IsZoomed(Janela);
  Estilo := GetWindowLong(Janela, GWL_STYLE);
  NovoEstilo := Estilo and not WS_CAPTION;
  if FilhaMDI and IsIconic(Janela) then
    NovoEstilo := NovoEstilo or WS_CAPTION;
  if Formulario.BorderStyle in [bsSizeable, bsSizeToolWin] then
  begin
    if Maximizada then
      NovoEstilo := NovoEstilo and not WS_THICKFRAME
    else
      NovoEstilo := NovoEstilo or WS_THICKFRAME;
  end;
  if NovoEstilo <> Estilo then
  begin
    SetWindowLong(Janela, GWL_STYLE, NovoEstilo);
    Posicao.Flags := Posicao.Flags or SWP_FRAMECHANGED;
  end;

  if not Maximizada or
    (Posicao.Flags and (SWP_NOMOVE or SWP_NOSIZE) = (SWP_NOMOVE or SWP_NOSIZE)) then
    Exit;

  if FilhaMDI then
  begin
    if not Winapi.Windows.GetClientRect(Winapi.Windows.GetParent(Janela), AreaUtil) then Exit;
  end
  else
  begin
    if Formulario.Parent <> nil then Exit;
    if not GetWindowRect(Janela, Limites) then Exit;
    if Posicao.Flags and SWP_NOMOVE = 0 then
      OffsetRect(Limites, Posicao.X - Limites.Left, Posicao.Y - Limites.Top);
    if Posicao.Flags and SWP_NOSIZE = 0 then
    begin
      Limites.Right := Limites.Left + Posicao.cx;
      Limites.Bottom := Limites.Top + Posicao.cy;
    end;
    MonitorDestino := Screen.MonitorFromRect(Limites);
    if not Assigned(MonitorDestino) then Exit;
    AreaUtil := MonitorDestino.WorkareaRect;
  end;

  // A janela ocupa a área útil do monitor ou da área de trabalho MDI.
  if AreaUtil.IsEmpty then Exit;
  Posicao.X := AreaUtil.Left;
  Posicao.Y := AreaUtil.Top;
  Posicao.cx := AreaUtil.Width;
  Posicao.cy := AreaUtil.Height;
  Posicao.Flags := Posicao.Flags and not (SWP_NOMOVE or SWP_NOSIZE);
end;

function Redimensionamento(Formulario: TForm; const Ponto: TSmallPoint): LRESULT;
var
  Limites: TRect;
  Faixa: Integer;
  Esquerda, Direita, Topo, Base: Boolean;
begin
  Result := HTCLIENT;
  if not Formulario.HandleAllocated or IsZoomed(Formulario.Handle) or
    not (Formulario.BorderStyle in [bsSizeable, bsSizeToolWin]) then Exit;
  if not GetWindowRect(Formulario.Handle, Limites) then Exit;
  Faixa := SacPx(6, Formulario.CurrentPPI);
  Esquerda := Ponto.X < Limites.Left + Faixa;
  Direita := Ponto.X >= Limites.Right - Faixa;
  Topo := Ponto.Y < Limites.Top + Faixa;
  Base := Ponto.Y >= Limites.Bottom - Faixa;
  if Topo then
  begin
    if Esquerda then Result := HTTOPLEFT
    else if Direita then Result := HTTOPRIGHT
    else Result := HTTOP;
  end
  else if Base then
  begin
    if Esquerda then Result := HTBOTTOMLEFT
    else if Direita then Result := HTBOTTOMRIGHT
    else Result := HTBOTTOM;
  end
  else if Esquerda then Result := HTLEFT
  else if Direita then Result := HTRIGHT;
end;

function EspessuraContorno(Formulario: TForm): Integer;
begin
  Result := 0;
  if (Formulario.FormStyle = fsMDIForm) or (Formulario.BorderStyle = bsNone) then Exit;
  if Formulario.HandleAllocated then
  begin
    if IsZoomed(Formulario.Handle) then Exit;
  end
  else if Formulario.WindowState = wsMaximized then Exit;
  Result := SacPx(1, Formulario.CurrentPPI);
end;

procedure DesenharContorno(Formulario: TForm; Espessura: Integer);
var
  Janela: HWND;
  Area: TRect;
  DC: HDC;
  Pincel: HBRUSH;
  I: Integer;
begin
  if (Espessura = 0) or not Formulario.HandleAllocated then Exit;
  Janela := Formulario.Handle;
  if not GetWindowRect(Janela, Area) then Exit;
  OffsetRect(Area, -Area.Left, -Area.Top);
  DC := GetWindowDC(Janela);
  if DC = 0 then Exit;
  try
    Pincel := CreateSolidBrush(ColorToRGB(SacCorBorda));
    if Pincel = 0 then Exit;
    try
      for I := 1 to Espessura do
      begin
        Winapi.Windows.FrameRect(DC, Area, Pincel);
        InflateRect(Area, -1, -1);
      end;
    finally
      DeleteObject(Pincel);
    end;
  finally
    ReleaseDC(Janela, DC);
  end;
end;

function TratarMoldura(Formulario: TForm; var Msg: TMessage): Boolean;
var
  FilhaMDI: Boolean;
  Espessura: Integer;
  Estilo: PStyleStruct;
begin
  Result := False;
  FilhaMDI := Formulario.FormStyle = fsMDIChild;
  if Msg.Msg = WM_STYLECHANGING then
  begin
    Estilo := PStyleStruct(Msg.LParam);
    case NativeInt(Msg.WParam) of
      GWL_STYLE: LimparEstilo(Estilo^.styleNew, FilhaMDI);
      GWL_EXSTYLE: Estilo^.styleNew := Estilo^.styleNew and not BordasEstendidas;
    end;
    Exit;
  end;
  if not (Msg.Msg in [WM_NCCALCSIZE, WM_NCPAINT, WM_NCACTIVATE, WM_NCHITTEST]) then Exit;
  if Formulario.HandleAllocated and
    ((FilhaMDI and IsIconic(Formulario.Handle)) or
     (not FilhaMDI and (GetMenu(Formulario.Handle) <> 0))) then Exit;

  case Msg.Msg of
    WM_NCCALCSIZE:
      begin
        // O primeiro retangulo tambem e valido quando lParam aponta para TNCCalcSizeParams.
        Espessura := EspessuraContorno(Formulario);
        InflateRect(PRect(Msg.LParam)^, -Espessura, -Espessura);
        Msg.Result := 0;
        Result := True;
      end;
    WM_NCPAINT:
      begin
        DesenharContorno(Formulario, EspessuraContorno(Formulario));
        Msg.Result := 0;
        Result := True;
      end;
    WM_NCACTIVATE: Msg.LParam := -1;
    WM_NCHITTEST:
      begin
        Msg.Result := Redimensionamento(Formulario, TSmallPoint(Msg.LParam));
        Result := True;
      end;
  end;
end;

procedure CompletarMoldura(Formulario: TForm; const Msg: TMessage);
var
  Botoes: TSacBotoesJanela;
begin
  case Msg.Msg of
    WM_WINDOWPOSCHANGING: AjustarPosicao(Formulario, PWindowPos(Msg.LParam));
    WM_DPICHANGED:
      if Formulario.HandleAllocated then
        SetWindowPos(Formulario.Handle, 0, 0, 0, 0, 0,
          SWP_FRAMECHANGED or SWP_NOMOVE or SWP_NOSIZE or SWP_NOZORDER or SWP_NOACTIVATE);
    WM_SIZE:
      begin
        Botoes := Formulario.FindComponent(NomeBotoesJanela) as TSacBotoesJanela;
        if Assigned(Botoes) then Botoes.AtualizarEstado;
      end;
  end;
end;

procedure TSacJanelaSemTitulo.CreateParams(var Params: TCreateParams);
begin
  inherited;
  if FTituloNativo or (csDesigning in ComponentState) then Exit;
  LimparEstilo(Params.Style, FormStyle = fsMDIChild);
  Params.ExStyle := Params.ExStyle and not BordasEstendidas;
end;

procedure TSacJanelaSemTitulo.CreateWnd;
begin
  inherited;
  if not FTituloNativo and not (csDesigning in ComponentState) then
    RemoverLegenda(Self);
end;

procedure TSacJanelaSemTitulo.WndProc(var Message: TMessage);
begin
  if FTituloNativo or (csDesigning in ComponentState) or (csDestroying in ComponentState) then
    inherited
  else
  begin
    if TratarMoldura(Self, Message) then Exit;
    inherited;
    CompletarMoldura(Self, Message);
  end;
end;

constructor TMolduraSac.Create(Formulario: TForm);
begin
  inherited Create(Formulario);
  Name := 'SacMolduraSemTitulo';
  FFormulario := Formulario;
  FProcAnterior := Formulario.WindowProc;
  Formulario.WindowProc := Processar;
  RemoverLegenda(Formulario);
end;

destructor TMolduraSac.Destroy;
begin
  if Assigned(FFormulario) and (TMethod(FFormulario.WindowProc).Data = Self) then
    FFormulario.WindowProc := FProcAnterior;
  inherited;
end;

procedure TMolduraSac.Processar(var Msg: TMessage);
begin
  if TratarMoldura(FFormulario, Msg) then Exit;
  FProcAnterior(Msg);
  CompletarMoldura(FFormulario, Msg);
end;

procedure SacAplicarMolduraSemTitulo(Formulario: TForm);
begin
  if not (Formulario is TSacJanelaSemTitulo) and
    not (csDesigning in Formulario.ComponentState) and
    (Formulario.FindComponent('SacMolduraSemTitulo') = nil) then
    TMolduraSac.Create(Formulario);
end;

constructor TArrasteSac.Create(Formulario: TForm; Cabecalho: TControl);
begin
  inherited Create(Formulario);
  if not Assigned(TControleAcesso(Cabecalho).OnMouseDown) then
    TControleAcesso(Cabecalho).OnMouseDown := Mover;
  if not Assigned(TControleAcesso(Cabecalho).OnDblClick) then
    TControleAcesso(Cabecalho).OnDblClick := AlternarMaximizacao;
end;

procedure TArrasteSac.Mover(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  Formulario: TForm;
  P: TPoint;
  MenuSistema: HMENU;
  Comando: UINT;
begin
  Formulario := TForm(Owner);
  P := TControl(Sender).ClientToScreen(Point(X, Y));
  if (Button = mbLeft) and not (ssDouble in Shift) then
  begin
    ReleaseCapture;
    SendMessage(Formulario.Handle, WM_NCLBUTTONDOWN, HTCAPTION, MakeLParam(P.X, P.Y));
  end
  else if Button = mbRight then
  begin
    MenuSistema := GetSystemMenu(Formulario.Handle, False);
    if MenuSistema = 0 then Exit;
    Comando := UINT(TrackPopupMenu(MenuSistema, TPM_RETURNCMD or TPM_RIGHTBUTTON,
      P.X, P.Y, 0, Formulario.Handle, nil));
    if Comando <> 0 then
      PostMessage(Formulario.Handle, WM_SYSCOMMAND, Comando, MakeLParam(P.X, P.Y));
  end;
end;

procedure AlternarEstado(Formulario: TForm);
var
  Comando: Cardinal;
begin
  if IsZoomed(Formulario.Handle) then
    Comando := SC_RESTORE
  else
    Comando := SC_MAXIMIZE;
  SendMessage(Formulario.Handle, WM_SYSCOMMAND, Comando, 0);
end;

procedure TArrasteSac.AlternarMaximizacao(Sender: TObject);
var
  Formulario: TForm;
begin
  Formulario := TForm(Owner);
  if biMaximize in Formulario.BorderIcons then
    AlternarEstado(Formulario);
end;

procedure SacVincularCabecalho(Formulario: TForm; Cabecalho: TControl);
begin
  TArrasteSac.Create(Formulario, Cabecalho);
end;

procedure ConfigurarBotaoJanela(Botao: TSacBotao; const Titulo: string; Icone: TIconeSac);
begin
  Botao.Papel := sbJanela;
  Botao.SomenteIcone := True;
  Botao.Icone := Icone;
  Botao.Caption := Titulo;
  Botao.Hint := Titulo;
  Botao.ShowHint := True;
end;

function SacCriarBotaoJanela(Dono: TComponent; Cabecalho: TWinControl;
  const Titulo: string; Icone: TIconeSac; Acao: TNotifyEvent): TSacBotao;
begin
  Result := TSacBotao.Create(Dono);
  Result.Parent := Cabecalho;
  ConfigurarBotaoJanela(Result, Titulo, Icone);
  Result.OnClick := Acao;
end;

constructor TSacBotoesJanela.Create(Formulario: TForm; Cabecalho: TWinControl; Margem: Integer;
  BotaoFechar: TSacBotao; ApenasFechar: Boolean);
var
  PPI, Largura: Integer;
begin
  inherited Create(Formulario);
  Name := NomeBotoesJanela;
  Parent := Cabecalho;
  SacAplicarSuperficie(Self, SacCorCabecalho);
  ShowCaption := False;
  StyleElements := StyleElements - [seClient, seBorder];
  TabStop := False;

  if not ApenasFechar then
  begin
    if biMinimize in Formulario.BorderIcons then
      FMinimizar := SacCriarBotaoJanela(Self, Self, 'Minimizar', siMinimizar, Minimizar);
    if biMaximize in Formulario.BorderIcons then
      FMaximizar := SacCriarBotaoJanela(Self, Self, 'Maximizar', siMaximizar, MaximizarRestaurar);
  end;

  if Assigned(BotaoFechar) then
  begin
    FFechar := BotaoFechar;
    FFechar.Anchors := [akLeft, akTop];
    FFechar.Parent := Self;
    FFechar.TabOrder := ControlCount - 1;
    if FFechar.Caption = '' then
      FFechar.Caption := 'Fechar';
    ConfigurarBotaoJanela(FFechar, FFechar.Caption, siFechar);
    FFechar.Hint := 'Fechar';
  end
  else
    FFechar := SacCriarBotaoJanela(Self, Self, 'Fechar', siFechar, Fechar);

  PPI := Cabecalho.CurrentPPI;
  Largura := ControlCount * SacPx(LadoBotaoJanela, PPI);
  SetBounds(Cabecalho.ClientWidth - SacPx(Margem, PPI) - Largura, 0,
    Largura, Cabecalho.ClientHeight);
  Anchors := [akTop, akRight, akBottom];
  AtualizarEstado;
end;

procedure TSacBotoesJanela.Resize;
var
  I, Lado: Integer;
begin
  inherited;
  if (csDestroying in ComponentState) or not Assigned(FFechar) or (ControlCount = 0) then Exit;
  Lado := Width div ControlCount;
  for I := 0 to ControlCount - 1 do
    Controls[I].SetBounds(I * Lado, (Height - Lado) div 2, Lado, Lado);
end;

procedure TSacBotoesJanela.AtualizarEstado;
begin
  if not Assigned(FMaximizar) then Exit;
  if TForm(Owner).WindowState = wsMaximized then
    ConfigurarBotaoJanela(FMaximizar, 'Restaurar tamanho', siRestaurar)
  else
    ConfigurarBotaoJanela(FMaximizar, 'Maximizar', siMaximizar);
end;

procedure TSacBotoesJanela.Minimizar(Sender: TObject);
begin
  SendMessage(TForm(Owner).Handle, WM_SYSCOMMAND, SC_MINIMIZE, 0);
end;

procedure TSacBotoesJanela.MaximizarRestaurar(Sender: TObject);
begin
  AlternarEstado(TForm(Owner));
end;

procedure TSacBotoesJanela.Fechar(Sender: TObject);
begin
  TForm(Owner).Close;
end;

function SacCriarCabecalho(Formulario: TForm; const Titulo: string; Icone: TIconeSac): TPanel;
var
  Marca: TSacIcone;
  Rotulo: TLabel;
  Botoes: TSacBotoesJanela;
  PPI: Integer;
begin
  PPI := Formulario.CurrentPPI;
  Result := TPanel.Create(Formulario);
  Result.Parent := Formulario;
  SacAplicarSuperficie(Result, SacCorCabecalho);
  Result.Height := SacPx(48, PPI);
  Result.Top := -Result.Height;
  Result.Align := alTop;
  Result.ShowCaption := False;

  Marca := TSacIcone.Create(Result);
  Marca.Parent := Result;
  Marca.Icone := Icone;
  Marca.Cor := clWhite;
  Marca.SetBounds(SacPx(16, PPI), SacPx(15, PPI), SacPx(18, PPI), SacPx(18, PPI));

  Rotulo := TLabel.Create(Result);
  Rotulo.Parent := Result;
  Rotulo.Caption := Titulo;
  Rotulo.ShowAccelChar := False;
  Rotulo.AutoSize := False;
  Rotulo.Layout := tlCenter;
  Rotulo.EllipsisPosition := epEndEllipsis;
  Rotulo.StyleElements := Rotulo.StyleElements - [seFont];
  Rotulo.Font.Color := clWhite;
  Rotulo.Font.Size := 12;
  Rotulo.Font.Style := [fsBold];
  Botoes := TSacBotoesJanela.Create(Formulario, Result, SacEspacoCurto, nil, True);
  Rotulo.SetBounds(SacPx(44, PPI), 0, Max(0, Botoes.Left - SacPx(52, PPI)), Result.Height);
  Rotulo.Anchors := [akLeft, akTop, akRight, akBottom];
  SacVincularCabecalho(Formulario, Result);
  SacVincularCabecalho(Formulario, Rotulo);
  SacVincularCabecalho(Formulario, Marca);
end;

end.
