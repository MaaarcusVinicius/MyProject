unit Siac.DesignSystem.Tema;

interface

uses
  System.UITypes, Vcl.ExtCtrls, Vcl.Graphics;

const
  SacFonte = 'Segoe UI';
  SacFonteCorpo = 10;
  SacFonteTitulo = 20;
  SacCorFundo = TColor($00F8F6F3);
  SacCorSuperficie = TColor(clWhite);
  SacCorCabecalho = TColor($003D3024);
  SacCorTexto = TColor($003D3024);
  SacCorTextoSecundario = TColor($00766A5F);
  SacCorPrincipal = TColor($00796700);
  SacCorPrincipalPressionada = TColor($00635200);
  SacCorErro = TColor($003333AD);
  SacCorMarcado = TColor($00E2F3D7);
  SacCorSelecao = TColor($00F3E9DE);
  SacCorBorda = TColor($00D9D2CA);
  SacCorSuperficieAlternada = TColor($00FAF9F7);
  SacCorSuperficiePressionada = TColor($00EEEAE5);

  // Medidas de referencia em 96 DPI.
  SacMargem = 24;
  SacEspaco = 16;
  SacEspacoCurto = 8;
  SacAlturaCampo = 29;
  SacAlturaItemCombo = 23;
  SacAlturaBotao = 34;
  SacAlturaLinha = 32;
  SacAlturaLinhaCompacta = 28;

function SacPx(Valor, PPI: Integer): Integer;
procedure SacAplicarFonte(Fonte: TFont);
procedure SacAplicarSuperficie(Painel: TPanel; Cor: TColor = SacCorSuperficie);

implementation

uses
  Winapi.Windows, Vcl.Controls;

function SacPx(Valor, PPI: Integer): Integer;
begin
  Result := MulDiv(Valor, PPI, 96);
end;

procedure SacAplicarFonte(Fonte: TFont);
begin
  Fonte.Name := SacFonte;
  Fonte.Size := SacFonteCorpo;
  Fonte.Color := SacCorTexto;
end;

procedure SacAplicarSuperficie(Painel: TPanel; Cor: TColor);
begin
  Painel.BevelOuter := bvNone;
  Painel.ParentBackground := False;
  Painel.Color := Cor;
end;

end.
