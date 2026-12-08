unit Siac.DesignSystem.Layout;

interface

uses
  Vcl.Controls, Vcl.ExtCtrls;

procedure SacPosicionarLinhaAbaixo(Painel: TPanel; Referencia: TControl;
  const Controles: array of TControl; Compacto: Boolean);

implementation

uses
  System.Math, Siac.DesignSystem.Tema;

procedure SacPosicionarLinhaAbaixo(Painel: TPanel; Referencia: TControl;
  const Controles: array of TControl; Compacto: Boolean);
var
  Controle: TControl;
  Altura, Espaco, Margem, PPI, Topo: Integer;
begin
  PPI := Painel.CurrentPPI;
  Espaco := 12;
  Margem := 6;
  if Compacto then
  begin
    Espaco := SacEspacoCurto;
    Margem := 4;
  end;

  Altura := 0;
  for Controle in Controles do
    if Controle.Visible then
      Altura := Max(Altura, Controle.Height);

  Topo := Referencia.Top + Referencia.Height;
  if Altura > 0 then
    Inc(Topo, SacPx(Espaco, PPI));

  for Controle in Controles do
    if Controle.Visible then
      Controle.Top := Topo + (Altura - Controle.Height) div 2;

  Painel.ClientHeight := Topo + Altura + SacPx(Margem, PPI);
end;

end.
