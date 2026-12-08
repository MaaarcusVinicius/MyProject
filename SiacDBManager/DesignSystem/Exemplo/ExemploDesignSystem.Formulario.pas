unit ExemploDesignSystem.Formulario;

interface

uses
  System.Classes, Data.DB, Datasnap.DBClient, Vcl.ComCtrls, Vcl.Controls,
  Vcl.DBGrids, Vcl.ExtCtrls, Vcl.Forms, Vcl.StdCtrls,
  Siac.DesignSystem.Controles, Siac.DesignSystem.Icones, Siac.DesignSystem.Janelas;

type
  TFrmExemploDesignSystem = class(TSacJanelaSemTitulo)
  private
    FCabecalho, FFiltros, FRodape: TPanel;
    FTitulo, FRotuloSituacao, FRotuloBusca, FRotuloDe, FRotuloAte: TLabel;
    FQuantidade, FValor: TLabel;
    FBusca: TSacCampoTexto;
    FSituacao: TSacCombo;
    FInicio, FFim: TDateTimePicker;
    FBuscar, FConferir: TSacBotao;
    FGrade: TSacGrade;
    FStatus: TSacBarraStatus;
    FItens: TClientDataSet;
    FTimer: TTimer;
    FAjustando: Boolean;
    FTermo: string;
    FiltroSituacao: Integer;
    FDataInicial, FDataFinal: TDateTime;
    FTemInicio, FTemFim: Boolean;
    FPasso, FPendentes: Integer;
    procedure MontarCabecalho;
    procedure MontarFiltros;
    procedure MontarGrade;
    procedure MontarRodape;
    procedure CarregarDados;
    procedure AjustarLayout;
    procedure DpiAlterado(Sender: TObject; OldDPI, NewDPI: Integer);
    procedure BuscarClick(Sender: TObject);
    procedure BuscaKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FiltrarRegistro(DataSet: TDataSet; var Accept: Boolean);
    procedure GradeClick(Column: TColumn);
    procedure GradeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure AlternarMarcacao;
    procedure AtualizarTotais;
    procedure ConferirClick(Sender: TObject);
    procedure ConferirPasso(Sender: TObject);
  protected
    procedure Resize; override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

implementation

uses
  System.DateUtils, System.Math, System.SysUtils, System.UITypes,
  Winapi.Windows, Vcl.Graphics, MidasLib, Siac.DesignSystem.Tema,
  Siac.DesignSystem.Layout;

constructor TFrmExemploDesignSystem.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := 'Design System SIAC / Consulta de títulos';
  Position := poScreenCenter;
  Color := SacCorFundo;
  SacAplicarFonte(Font);
  ClientWidth := 1040;
  ClientHeight := 690;
  Constraints.MinWidth := 840;
  Constraints.MinHeight := 480;
  DoubleBuffered := True;
  OnAfterMonitorDpiChanged := DpiAlterado;

  DisableAlign;
  try
    MontarCabecalho;
    MontarFiltros;
    MontarRodape;
    MontarGrade;
    CarregarDados;
  finally
    EnableAlign;
  end;
  FTimer := TTimer.Create(Self);
  FTimer.Enabled := False;
  FTimer.Interval := 180;
  FTimer.OnTimer := ConferirPasso;
  AjustarLayout;
  AtualizarTotais;
  ActiveControl := FBusca;
  FStatus.MostrarMensagem('Dados fictícios para demonstração.');
end;

procedure TFrmExemploDesignSystem.MontarCabecalho;
begin
  FCabecalho := TPanel.Create(Self);
  FCabecalho.Parent := Self;
  SacAplicarSuperficie(FCabecalho, SacCorCabecalho);
  FCabecalho.Align := alTop;

  FTitulo := TLabel.Create(Self);
  FTitulo.Parent := FCabecalho;
  FTitulo.Caption := 'Consulta de títulos';
  FTitulo.Font.Size := SacFonteTitulo;
  FTitulo.Font.Color := clWhite;
  FTitulo.Font.Style := [fsBold];
  SacVincularCabecalho(Self, FCabecalho);
  SacVincularCabecalho(Self, FTitulo);

  TSacBotoesJanela.Create(Self, FCabecalho, SacMargem).FecharJanela.Cancel := True;
end;

procedure TFrmExemploDesignSystem.MontarFiltros;
begin
  FFiltros := TPanel.Create(Self);
  FFiltros.Parent := Self;
  SacAplicarSuperficie(FFiltros);
  FFiltros.Top := FCabecalho.Height;
  FFiltros.Align := alTop;

  FSituacao := TSacCombo.Create(Self);
  FSituacao.Name := 'Situacao';
  FSituacao.Parent := FFiltros;
  FSituacao.Items.Add('Todos');
  FSituacao.Items.Add('Sem pendência');
  FSituacao.Items.Add('Com pendência');
  FSituacao.ItemIndex := 0;
  FRotuloSituacao := TLabel.Create(Self);
  FRotuloSituacao.Parent := FFiltros;
  FRotuloSituacao.Caption := '&Situação';
  FRotuloSituacao.FocusControl := FSituacao;

  FBusca := TSacCampoTexto.Create(Self);
  FBusca.Name := 'Busca';
  FBusca.Parent := FFiltros;
  FBusca.OnKeyDown := BuscaKeyDown;
  FRotuloBusca := TLabel.Create(Self);
  FRotuloBusca.Parent := FFiltros;
  FRotuloBusca.Caption := '&Cliente ou documento';
  FRotuloBusca.FocusControl := FBusca;

  FInicio := TDateTimePicker.Create(Self);
  FInicio.Name := 'VencimentoDe';
  FInicio.Parent := FFiltros;
  FInicio.Format := 'dd/MM/yyyy';
  FInicio.ShowCheckbox := True;
  FInicio.Date := StartOfTheMonth(Date);
  FInicio.Checked := False;
  FRotuloDe := TLabel.Create(Self);
  FRotuloDe.Parent := FFiltros;
  FRotuloDe.Caption := 'Vencimento &de';
  FRotuloDe.FocusControl := FInicio;

  FFim := TDateTimePicker.Create(Self);
  FFim.Name := 'VencimentoAte';
  FFim.Parent := FFiltros;
  FFim.Format := 'dd/MM/yyyy';
  FFim.ShowCheckbox := True;
  FFim.Date := EndOfTheMonth(Date);
  FFim.Checked := False;
  FRotuloAte := TLabel.Create(Self);
  FRotuloAte.Parent := FFiltros;
  FRotuloAte.Caption := '&até';
  FRotuloAte.FocusControl := FFim;

  FBuscar := TSacBotao.Create(Self);
  FBuscar.Name := 'Buscar';
  FBuscar.Parent := FFiltros;
  FBuscar.Caption := '&Buscar';
  FBuscar.Icone := siBusca;
  FBuscar.OnClick := BuscarClick;
end;

procedure TFrmExemploDesignSystem.MontarGrade;
var
  Fonte: TDataSource;

  procedure Coluna(const Campo, Titulo: string);
  begin
    with FGrade.Columns.Add do
    begin
      FieldName := Campo;
      Title.Caption := Titulo;
    end;
  end;

begin
  FItens := TClientDataSet.Create(Self);
  FItens.OnFilterRecord := FiltrarRegistro;
  Fonte := TDataSource.Create(Self);
  Fonte.DataSet := FItens;

  FGrade := TSacGrade.Create(Self);
  FGrade.Name := 'Titulos';
  FGrade.Parent := Self;
  FGrade.TabOrder := FFiltros.TabOrder + 1;
  FGrade.AlignWithMargins := True;
  FGrade.Align := alClient;
  FGrade.CampoMarcacao := 'INCLUIR';
  FGrade.CampoPendencia := 'PENDENCIA';
  FGrade.DataSource := Fonte;
  FGrade.OnCellClick := GradeClick;
  FGrade.OnKeyDown := GradeKeyDown;
  Coluna('INCLUIR', 'Incluir');
  Coluna('DOCUMENTO', 'Documento');
  Coluna('CLIENTE', 'Cliente');
  Coluna('VENCIMENTO', 'Vencimento');
  Coluna('VALOR', 'Valor (R$)');
  Coluna('PENDENCIA', 'Pendência');
  FGrade.Columns[4].Alignment := taRightJustify;
end;

procedure TFrmExemploDesignSystem.MontarRodape;
begin
  FStatus := TSacBarraStatus.Create(Self);
  FStatus.Name := 'Status';
  FStatus.Parent := Self;
  FStatus.Top := ClientHeight - FStatus.Height;
  FStatus.Align := alBottom;

  FRodape := TPanel.Create(Self);
  FRodape.Parent := Self;
  SacAplicarSuperficie(FRodape);
  FRodape.Top := FStatus.Top - FRodape.Height;
  FRodape.Align := alBottom;

  FQuantidade := TLabel.Create(Self);
  FQuantidade.Parent := FRodape;
  FQuantidade.Font.Color := SacCorTextoSecundario;
  FValor := TLabel.Create(Self);
  FValor.Parent := FRodape;
  FValor.Font.Size := 18;
  FValor.Font.Style := [fsBold];

  FConferir := TSacBotao.Create(Self);
  FConferir.Name := 'Conferir';
  FConferir.Parent := FRodape;
  FConferir.Papel := sbPrincipal;
  FConferir.Caption := 'C&onferir seleção';
  FConferir.Icone := siConferido;
  FConferir.OnClick := ConferirClick;
end;

procedure TFrmExemploDesignSystem.CarregarDados;
begin
  FItens.FieldDefs.Add('INCLUIR', ftBoolean);
  FItens.FieldDefs.Add('DOCUMENTO', ftString, 16);
  FItens.FieldDefs.Add('CLIENTE', ftString, 80);
  FItens.FieldDefs.Add('VENCIMENTO', ftDate);
  FItens.FieldDefs.Add('VALOR', ftCurrency);
  FItens.FieldDefs.Add('PENDENCIA', ftString, 80);
  FItens.CreateDataSet;
  FItens.LogChanges := False;
  TDateField(FItens.FieldByName('VENCIMENTO')).DisplayFormat := 'dd/mm/yyyy';
  TCurrencyField(FItens.FieldByName('VALOR')).DisplayFormat := '#,##0.00';
  FItens.AppendRecord([True, '010401', 'Mercado Horizonte', Date + 2, Currency(350), '']);
  FItens.AppendRecord([False, '010402', 'Padaria Central', Date + 4, Currency(475.50), 'Cadastro incompleto']);
  FItens.AppendRecord([True, '010403', 'Distribuidora Avenida', Date + 6, Currency(680), '']);
  FItens.AppendRecord([False, '010404', 'Papelaria Estação', Date + 9, Currency(292.30), '']);
  FItens.AppendRecord([False, '010405', 'Oficina São Bento', Date + 12, Currency(920), 'Revisar documento']);
  FItens.First;
end;

procedure TFrmExemploDesignSystem.Resize;
begin
  inherited;
  if Assigned(FTimer) and not (csDestroying in ComponentState) then
    AjustarLayout;
end;

procedure TFrmExemploDesignSystem.DpiAlterado(Sender: TObject; OldDPI, NewDPI: Integer);
begin
  AjustarLayout;
end;

procedure TFrmExemploDesignSystem.AjustarLayout;
var
  PPI, Margem, TopoRotulo, TopoCampo, LarguraVariavel: Integer;
  Compacto: Boolean;

  function Px(Valor: Integer): Integer;
  begin
    Result := SacPx(Valor, PPI);
  end;

begin
  if FAjustando or not Assigned(FTimer) then Exit;
  FAjustando := True;
  try
    PPI := CurrentPPI;
    Compacto := ClientHeight < Px(590);
    Margem := Px(SacMargem);
    TopoRotulo := Px(10);
    if Compacto then
      TopoRotulo := Px(4);
    DisableAlign;
    try
      FCabecalho.Height := Px(68);
      FTitulo.Left := Margem;
      FTitulo.Top := (FCabecalho.ClientHeight - FTitulo.Height) div 2;

      FRotuloSituacao.Left := Margem;
      FRotuloSituacao.Top := TopoRotulo;
      FRotuloBusca.Top := TopoRotulo;
      TopoCampo := TopoRotulo + Max(FRotuloSituacao.Height, FRotuloBusca.Height) + Px(4);
      FSituacao.SetBounds(Margem, TopoCampo, Px(218), FSituacao.Height);
      FBuscar.SetBounds(ClientWidth - Margem - Px(116),
        TopoCampo - Px(2), Px(116), Px(SacAlturaBotao));
      FBusca.SetBounds(FSituacao.Left + FSituacao.Width + Px(SacEspaco), TopoCampo,
        Max(Px(80), FBuscar.Left - FSituacao.Left - FSituacao.Width - Px(2 * SacEspaco)),
        Px(SacAlturaCampo));
      FRotuloBusca.Left := FBusca.Left;
      FSituacao.AlinharAltura(FBusca);

      FRotuloDe.Left := Margem;
      FInicio.Left := FRotuloDe.Left + FRotuloDe.Width + Px(SacEspacoCurto);
      FInicio.Width := Px(144);
      FRotuloAte.Left := FInicio.Left + FInicio.Width + Px(SacEspacoCurto);
      FFim.Left := FRotuloAte.Left + FRotuloAte.Width + Px(SacEspacoCurto);
      FFim.Width := FInicio.Width;
      SacPosicionarLinhaAbaixo(FFiltros, FBusca, [FRotuloDe, FInicio, FRotuloAte, FFim], Compacto);

      FGrade.Margins.SetBounds(Margem, Px(12), Margem, Px(12));
      FRodape.Height := Px(72);
      FQuantidade.Left := Margem;
      FQuantidade.Top := Px(10);
      FValor.Left := Margem;
      FValor.Top := FQuantidade.Top + FQuantidade.Height + Px(3);
      FConferir.SetBounds(ClientWidth - Margem - Px(190),
        (FRodape.ClientHeight - Px(42)) div 2, Px(190), Px(42));
    finally
      EnableAlign;
    end;
    FGrade.Compacta := Compacto;
    FGrade.Columns[0].Width := Px(72);
    FGrade.Columns[1].Width := Px(108);
    FGrade.Columns[3].Width := Px(104);
    FGrade.Columns[4].Width := Px(104);
    LarguraVariavel := FGrade.ClientWidth - Px(SacEspacoCurto) -
      FGrade.Columns[0].Width - FGrade.Columns[1].Width -
      FGrade.Columns[3].Width - FGrade.Columns[4].Width;
    FGrade.Columns[2].Width := Max(Px(160), LarguraVariavel * 54 div 100);
    FGrade.Columns[5].Width := Max(Px(150), LarguraVariavel - FGrade.Columns[2].Width);
  finally
    FAjustando := False;
  end;
end;

procedure TFrmExemploDesignSystem.BuscarClick(Sender: TObject);
begin
  if FTimer.Enabled then Exit;
  if FInicio.Checked and FFim.Checked and (DateOf(FInicio.Date) > DateOf(FFim.Date)) then
  begin
    FStatus.MostrarMensagem('O vencimento inicial deve ser anterior ou igual ao final.', True);
    FInicio.SetFocus;
    Exit;
  end;

  FTermo := UpperCase(Trim(FBusca.Text));
  FiltroSituacao := FSituacao.ItemIndex;
  FTemInicio := FInicio.Checked;
  FTemFim := FFim.Checked;
  FDataInicial := DateOf(FInicio.Date);
  FDataFinal := DateOf(FFim.Date);
  FItens.DisableControls;
  try
    FItens.Filtered := False;
    FItens.Filtered := (FTermo <> '') or (FiltroSituacao > 0) or FTemInicio or FTemFim;
    FItens.First;
  finally
    FItens.EnableControls;
  end;
  AtualizarTotais;
  if FItens.RecordCount = 1 then
    FStatus.MostrarMensagem('1 título encontrado.')
  else
    FStatus.MostrarMensagem(Format('%d títulos encontrados.', [FItens.RecordCount]));
end;

procedure TFrmExemploDesignSystem.BuscaKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    BuscarClick(Sender);
  end;
end;

procedure TFrmExemploDesignSystem.FiltrarRegistro(DataSet: TDataSet; var Accept: Boolean);
var
  Pendencia: Boolean;
  Vencimento: TDateTime;
begin
  Pendencia := DataSet.FieldByName('PENDENCIA').AsString <> '';
  Vencimento := DataSet.FieldByName('VENCIMENTO').AsDateTime;
  Accept := ((FTermo = '') or (Pos(FTermo, UpperCase(DataSet.FieldByName('CLIENTE').AsString)) > 0) or
    (Pos(FTermo, DataSet.FieldByName('DOCUMENTO').AsString) > 0)) and
    ((FiltroSituacao <= 0) or (Pendencia = (FiltroSituacao = 2))) and
    (not FTemInicio or (Vencimento >= FDataInicial)) and
    (not FTemFim or (Vencimento <= FDataFinal));
end;

procedure TFrmExemploDesignSystem.GradeClick(Column: TColumn);
begin
  if Column.FieldName = FGrade.CampoMarcacao then
    AlternarMarcacao;
end;

procedure TFrmExemploDesignSystem.GradeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_SPACE then
  begin
    Key := 0;
    AlternarMarcacao;
  end;
end;

procedure TFrmExemploDesignSystem.AlternarMarcacao;
var
  Marcado: TField;
begin
  if FTimer.Enabled or FItens.IsEmpty then Exit;
  Marcado := FItens.FieldByName('INCLUIR');
  FItens.Edit;
  Marcado.AsBoolean := not Marcado.AsBoolean;
  FItens.Post;
  AtualizarTotais;
end;

procedure TFrmExemploDesignSystem.AtualizarTotais;
var
  Posicao: TBookmark;
  Quantidade: Integer;
  Valor: Currency;
begin
  Quantidade := 0;
  Valor := 0;
  FPendentes := 0;
  Posicao := FItens.GetBookmark;
  FItens.DisableControls;
  try
    FItens.First;
    while not FItens.Eof do
    begin
      if FItens.FieldByName('INCLUIR').AsBoolean then
      begin
        Inc(Quantidade);
        Valor := Valor + FItens.FieldByName('VALOR').AsCurrency;
        if FItens.FieldByName('PENDENCIA').AsString <> '' then
          Inc(FPendentes);
      end;
      FItens.Next;
    end;
    if FItens.BookmarkValid(Posicao) then
      FItens.GotoBookmark(Posicao);
  finally
    FItens.FreeBookmark(Posicao);
    FItens.EnableControls;
  end;
  if Quantidade = 1 then
    FQuantidade.Caption := '1 título selecionado'
  else
    FQuantidade.Caption := Format('%d títulos selecionados', [Quantidade]);
  FValor.Caption := 'R$ ' + FormatFloat('#,##0.00', Valor);
  FConferir.Enabled := Quantidade > 0;
end;

procedure TFrmExemploDesignSystem.ConferirClick(Sender: TObject);
begin
  FConferir.Enabled := False;
  FBuscar.Enabled := False;
  FGrade.Enabled := False;
  FPasso := 0;
  FStatus.MostrarProgresso('Conferindo seleção…', FPasso, 3);
  FTimer.Enabled := True;
end;

procedure TFrmExemploDesignSystem.ConferirPasso(Sender: TObject);
begin
  Inc(FPasso);
  if FPasso < 3 then
  begin
    FStatus.MostrarProgresso('Conferindo seleção…', FPasso, 3);
    Exit;
  end;
  FTimer.Enabled := False;
  FGrade.Enabled := True;
  FBuscar.Enabled := True;
  FConferir.Enabled := True;
  if FPendentes > 0 then
    FStatus.MostrarMensagem('Confira os títulos com pendência na grade.', True)
  else
    FStatus.MostrarMensagem('Seleção conferida.');
end;

end.
