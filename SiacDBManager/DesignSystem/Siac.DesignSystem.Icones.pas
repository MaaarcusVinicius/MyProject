unit Siac.DesignSystem.Icones;

interface

uses
  System.Classes, System.Types, Vcl.Controls, Vcl.Graphics,
  Siac.DesignSystem.Tema;

type
  TIconeSac = (siNenhum, siMarca, siInicio, siAdministrativo, siRelatorios,
    siBanco, siPessoas, siOutros, siSair, siCalendario, siGrade, siBusca, siEditar,
    siRelogio, siCartao, siNota, siArquivo, siConferido, siPino, siSeta, siChevron,
    siJanelas, siMinimizar, siMaximizar, siRestaurar, siFechar,
    siSalvar, siExcluir, siImprimir, siPasta, siCopiar, siEnviar, siLink, siChave, siLimpar);
  TSacIcone = class(TGraphicControl)
  private
    FIcone: TIconeSac;
    FCor: TColor;
    procedure SetIcone(Value: TIconeSac);
    procedure SetCor(Value: TColor);
  protected
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property Align;
    property Anchors;
    property Hint;
    property ShowHint;
    property Visible;
    property Icone: TIconeSac read FIcone write SetIcone default siNenhum;
    property Cor: TColor read FCor write SetCor default SacCorPrincipal;
    property OnMouseDown;
    property OnDblClick;
  end;

procedure SacDesenharIcone(Tela: TCanvas; Icone: TIconeSac; const R: TRect; Cor: TColor);
procedure SacPreencher(Tela: TCanvas; const R: TRect; Cor: TColor);
procedure SacDesenharSuperficie(Tela: TCanvas; const R: TRect; Raio: Integer;
  Enchimento, Borda: TColor);

implementation

uses
  System.Math, Winapi.Windows, Winapi.GDIPAPI, Winapi.GDIPOBJ;

function CorGDI(Cor: TColor): TGPColor;
var
  RGB: COLORREF;
begin
  RGB := ColorToRGB(Cor);
  Result := MakeColor(GetRValue(RGB), GetGValue(RGB), GetBValue(RGB));
end;

procedure SacPreencher(Tela: TCanvas; const R: TRect; Cor: TColor);
begin
  Tela.Brush.Style := bsSolid;
  Tela.Brush.Color := Cor;
  Tela.FillRect(R);
end;

procedure SacDesenharSuperficie(Tela: TCanvas; const R: TRect; Raio: Integer; Enchimento, Borda: TColor);
var
  G: TGPGraphics;
  Caminho: TGPGraphicsPath;
  Pincel: TGPSolidBrush;
  Pena: TGPPen;
  X, Y, W, H, D: Single;
begin
  if Raio = 0 then
  begin
    SacPreencher(Tela, R, Enchimento);
    Exit;
  end;
  G := TGPGraphics.Create(Tela.Handle);
  Caminho := TGPGraphicsPath.Create;
  Pincel := TGPSolidBrush.Create(CorGDI(Enchimento));
  try
    G.SetSmoothingMode(SmoothingModeAntiAlias);
    G.SetPixelOffsetMode(PixelOffsetModeHalf);
    X := R.Left + 0.5;
    Y := R.Top + 0.5;
    W := R.Width - 1;
    H := R.Height - 1;
    D := Min(2 * Raio, Min(W, H));
    if D <= 0 then
      Exit;
    Caminho.AddArc(X, Y, D, D, 180, 90);
    Caminho.AddArc(X + W - D, Y, D, D, 270, 90);
    Caminho.AddArc(X + W - D, Y + H - D, D, D, 0, 90);
    Caminho.AddArc(X, Y + H - D, D, D, 90, 90);
    Caminho.CloseFigure;
    G.FillPath(Pincel, Caminho);
    Pena := TGPPen.Create(CorGDI(Borda), 1);
    try
      G.DrawPath(Pena, Caminho);
    finally
      Pena.Free;
    end;
  finally
    Pincel.Free;
    Caminho.Free;
    G.Free;
  end;
end;

procedure SacDesenharIcone(Tela: TCanvas; Icone: TIconeSac; const R: TRect; Cor: TColor);
var
  G: TGPGraphics;
  Pena: TGPPen;
  Pincel: TGPSolidBrush;

  procedure Traco(const Coordenadas: array of Single);
  var
    Pontos: array [0..8] of TGPPointF;
    I, N: Integer;
  begin
    N := Length(Coordenadas) div 2;
    for I := 0 to N - 1 do
      Pontos[I] := MakePoint(Coordenadas[2 * I], Coordenadas[2 * I + 1]);
    G.DrawLines(Pena, PGPPointF(@Pontos[0]), N);
  end;

  procedure Caixa(X, Y, W, H: Single);
  begin
    G.DrawRectangle(Pena, X, Y, W, H);
  end;

  procedure Circulo(X, Y, D: Single);
  begin
    G.DrawEllipse(Pena, X, Y, D, D);
  end;

  procedure Marca(const Coordenadas: array of Single; CorMarca: TColor);
  var
    Pontos: array [0..3] of TGPPointF;
    I: Integer;
  begin
    for I := 0 to 3 do
      Pontos[I] := MakePoint(Coordenadas[2 * I], Coordenadas[2 * I + 1]);
    Pincel := TGPSolidBrush.Create(CorGDI(CorMarca));
    try
      G.FillPolygon(Pincel, PGPPointF(@Pontos[0]), Length(Pontos));
    finally
      Pincel.Free;
    end;
  end;

begin
  if Icone = siNenhum then
    Exit;
  if Icone = siMarca then
    SacDesenharSuperficie(Tela, R, R.Width div 4, SacCorPrincipal, SacCorPrincipal);
  G := TGPGraphics.Create(Tela.Handle);
  Pena := TGPPen.Create(CorGDI(Cor), 1.65);
  try
    G.SetSmoothingMode(SmoothingModeAntiAlias);
    G.SetPixelOffsetMode(PixelOffsetModeHalf);
    G.TranslateTransform(R.Left, R.Top);
    G.ScaleTransform(R.Width / 24, R.Height / 24);
    Pena.SetLineJoin(LineJoinRound);
    Pena.SetStartCap(LineCapRound);
    Pena.SetEndCap(LineCapRound);
    case Icone of
      siMarca:
        begin
          Marca([7,5.5, 21,5.5, 18.5,11.5, 4.5,11.5], clWhite);
          Marca([5.5,12.5, 19.5,12.5, 17,18.5, 3,18.5], TColor($00DED9A5));
        end;
      siInicio:
        begin
          Traco([3,10, 12,3, 21,10]);
          Traco([5,9, 5,20, 10,20, 10,14, 14,14, 14,20, 19,20, 19,9]);
        end;
      siAdministrativo:
        begin
          Caixa(3,7,18,13); Traco([8,7, 8,4, 16,4, 16,7]);
          Traco([3,12, 21,12]); Traco([10,12, 10,14, 14,14, 14,12]);
        end;
      siRelatorios:
        begin
          Traco([4,4, 4,20, 21,20]);
          Traco([8,16, 8,12]); Traco([13,16, 13,8]); Traco([18,16, 18,5]);
        end;
      siBanco:
        begin
          Traco([3,11, 3,9, 12,4, 21,9, 21,11, 3,11]);
          Traco([5,11, 5,18]); Traco([10,11, 10,18]); Traco([14,11, 14,18]); Traco([19,11, 19,18]);
          Traco([4,18, 20,18]); Traco([2,21, 22,21]);
        end;
      siPessoas:
        begin
          Circulo(6,3.5,7);
          Traco([3,20, 3,17, 6,14, 13,14, 16,17, 16,20]);
          G.DrawArc(Pena, 14.0, 4.0, 6.0, 7.0, -65, 130);
          Traco([19,15, 21,18, 21,20]);
        end;
      siOutros:
        begin
          Traco([5,12, 5.2,12]); Traco([12,12, 12.2,12]); Traco([19,12, 19.2,12]);
        end;
      siSair:
        begin
          Traco([11,4, 4,4, 4,20, 11,20]); Traco([10,12, 21,12]); Traco([17,8, 21,12, 17,16]);
        end;
      siCalendario:
        begin
          Caixa(4,6,16,14); Traco([4,10, 20,10]); Traco([8,3, 8,8]); Traco([16,3, 16,8]);
          Traco([8,14, 9,14]); Traco([12,14, 13,14]); Traco([16,14, 17,14]);
          Traco([8,17, 9,17]); Traco([12,17, 13,17]);
        end;
      siGrade:
        begin
          Caixa(4,4,6,6); Caixa(14,4,6,6); Caixa(4,14,6,6); Caixa(14,14,6,6);
        end;
      siBusca:
        begin
          Circulo(3.5,3.5,13); Traco([15,15, 20,20]);
        end;
      siEditar:
        begin
          Traco([4,20, 9,19, 21,7, 17,3, 5,15, 4,20]); Traco([14,6, 18,10]);
        end;
      siRelogio:
        begin
          Circulo(3,3,18); Traco([12,7, 12,12, 15,14]);
        end;
      siCartao:
        begin
          Caixa(3,5,18,14); Traco([3,10, 21,10]); Traco([7,15, 11,15]);
        end;
      siNota:
        begin
          Traco([6,3, 18,3, 18,21, 15,19, 12,21, 9,19, 6,21, 6,3]);
          Traco([9,8, 15,8]); Traco([9,12, 15,12]); Traco([9,15, 12,15]);
        end;
      siArquivo:
        begin
          Traco([6,3, 14,3, 18,7, 18,21, 6,21, 6,3]);
          Traco([14,3, 14,8, 18,8]); Traco([9,12, 15,12]); Traco([9,16, 15,16]);
        end;
      siConferido:
        begin
          Circulo(3,3,18); Traco([8,12, 11,15, 16,9]);
        end;
      siPino:
        begin
          Traco([8,4, 16,4, 14,7, 14,11, 17,14, 7,14, 10,11, 10,7, 8,4]);
          Traco([12,14, 12,20]);
        end;
      siSeta:
        begin
          Traco([4,12, 19,12]); Traco([13,6, 19,12, 13,18]);
        end;
      siChevron: Traco([9,6, 15,12, 9,18]);
      siJanelas:
        begin
          Caixa(3,7,14,13); Traco([7,4, 21,4, 21,17]);
        end;
      siMinimizar: Traco([5,12, 19,12]);
      siMaximizar: Caixa(6,6,12,12);
      siRestaurar:
        begin
          Caixa(5,9,10,10); Traco([9,8, 9,5, 19,5, 19,15, 16,15]);
        end;
      siFechar:
        begin
          Traco([6,6, 18,18]); Traco([18,6, 6,18]);
        end;
      siSalvar:
        begin
          Traco([5,3, 17,3, 21,7, 21,20, 3,20, 3,3, 5,3]);
          Caixa(7,3,9,6); Caixa(7,13,10,7);
        end;
      siExcluir:
        begin
          Traco([3,6, 21,6]); Traco([8,6, 8,3, 16,3, 16,6]);
          Traco([5,6, 6,21, 18,21, 19,6]);
          Traco([10,10, 10,17]); Traco([14,10, 14,17]);
        end;
      siImprimir:
        begin
          Traco([6,8, 6,3, 18,3, 18,8]);
          Traco([6,17, 3,17, 3,8, 21,8, 21,17, 18,17]);
          Caixa(6,14,12,7); Traco([17,11, 18,11]);
        end;
      siPasta:
        Traco([3,20, 3,5, 10,5, 12,8, 21,8, 21,20, 3,20]);
      siCopiar:
        begin
          Caixa(8,8,12,13); Traco([5,17, 4,17, 4,3, 16,3, 16,5]);
        end;
      siEnviar:
        begin
          Traco([3,10, 21,3, 14,21, 11,13, 3,10]); Traco([11,13, 21,3]);
        end;
      siLink:
        begin
          Traco([10,14, 14,10]);
          Traco([9,16, 6,19, 3,16, 7,12, 10,12]);
          Traco([15,8, 18,5, 21,8, 17,12, 14,12]);
        end;
      siChave:
        begin
          Circulo(3,3,10); Traco([12,12, 21,21]); Traco([16,16, 18,14]); Traco([19,19, 21,17]);
        end;
      siLimpar:
        begin
          Traco([3,15, 13,5, 21,13, 14,20, 8,20, 3,15]);
          Traco([8,10, 18,20]); Traco([14,20, 22,20]);
        end;
    end;
  finally
    Pena.Free;
    G.Free;
  end;
end;

constructor TSacIcone.Create(AOwner: TComponent);
begin
  inherited;
  Width := 18;
  Height := 18;
  FCor := SacCorPrincipal;
end;

procedure TSacIcone.SetIcone(Value: TIconeSac);
begin
  if FIcone = Value then Exit;
  FIcone := Value;
  Invalidate;
end;

procedure TSacIcone.SetCor(Value: TColor);
begin
  if FCor = Value then Exit;
  FCor := Value;
  Invalidate;
end;

procedure TSacIcone.Paint;
begin
  SacDesenharIcone(Canvas, Icone, ClientRect, Cor);
end;

initialization
  System.Classes.RegisterClass(TSacIcone);

end.
