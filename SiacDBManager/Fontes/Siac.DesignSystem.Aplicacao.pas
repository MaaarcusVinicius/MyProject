unit Siac.DesignSystem.Aplicacao;

{ Rotinas de apoio para aplicar o Design System SIAC em telas VCL existentes.
  Centraliza tipografia, superficies e papeis de acao para que todas as telas
  mantenham a mesma aparencia sem repetir codigo. }

interface

uses
  System.UITypes, Vcl.Forms, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Graphics, Vcl.Controls,
  Siac.DesignSystem.Tema, Siac.DesignSystem.Controles, Siac.DesignSystem.Icones;

procedure SacAplicarTemaFormulario(Form: TForm);
procedure SacCabecalho(Painel: TPanel);
procedure SacCartao(Painel: TPanel);
procedure SacRodape(Painel: TPanel);

procedure SacTituloTela(R: TLabel);
procedure SacTituloSecao(R: TLabel);
procedure SacRotulo(R: TLabel);
procedure SacTextoAuxiliar(R: TLabel);
procedure SacTextoErro(R: TLabel);
procedure SacTextoClaro(R: TLabel);
procedure SacTextoClaroSuave(R: TLabel);

procedure SacConsole(Memo: TMemo; Fundo: TColor = SacCorSuperficieAlternada);
procedure SacBotaoPrincipal(Botao: TSacBotao; Icone: TIconeSac = siNenhum);
procedure SacBotaoSecundario(Botao: TSacBotao; Icone: TIconeSac = siNenhum);
procedure SacBotaoPerigo(Botao: TSacBotao; Icone: TIconeSac = siNenhum);
procedure SacBotaoIcone(Botao: TSacBotao; Icone: TIconeSac);

implementation

procedure SacAplicarTemaFormulario(Form: TForm);
begin
  Form.DoubleBuffered := True;
  SacAplicarFonte(Form.Font);
  Form.Color := SacCorFundo;
end;

procedure SacCabecalho(Painel: TPanel);
begin
  SacAplicarSuperficie(Painel, SacCorCabecalho);
end;

procedure SacCartao(Painel: TPanel);
begin
  Painel.BevelOuter := bvNone;
  SacAplicarSuperficie(Painel);
end;

procedure SacRodape(Painel: TPanel);
begin
  SacAplicarSuperficie(Painel, SacCorFundo);
end;

procedure SacTituloTela(R: TLabel);
begin
  R.ParentFont := False;
  R.Font.Name := SacFonte;
  R.Font.Size := SacFonteTitulo;
  R.Font.Style := [fsBold];
  R.Font.Color := clWhite;
end;

procedure SacTituloSecao(R: TLabel);
begin
  R.ParentFont := False;
  R.Font.Name := SacFonte;
  R.Font.Size := SacFonteCorpo + 2;
  R.Font.Style := [fsBold];
  R.Font.Color := SacCorPrincipal;
end;

procedure SacRotulo(R: TLabel);
begin
  R.ParentFont := False;
  R.Font.Name := SacFonte;
  R.Font.Size := SacFonteCorpo;
  R.Font.Style := [];
  R.Font.Color := SacCorTexto;
end;

procedure SacTextoAuxiliar(R: TLabel);
begin
  R.ParentFont := False;
  R.Font.Name := SacFonte;
  R.Font.Size := SacFonteCorpo;
  R.Font.Style := [];
  R.Font.Color := SacCorTextoSecundario;
end;

procedure SacTextoErro(R: TLabel);
begin
  R.ParentFont := False;
  R.Font.Name := SacFonte;
  R.Font.Size := SacFonteCorpo;
  R.Font.Style := [];
  R.Font.Color := SacCorErro;
end;

procedure SacTextoClaro(R: TLabel);
begin
  R.ParentFont := False;
  R.Font.Name := SacFonte;
  R.Font.Size := SacFonteCorpo;
  R.Font.Style := [fsBold];
  R.Font.Color := clWhite;
end;

procedure SacTextoClaroSuave(R: TLabel);
begin
  R.ParentFont := False;
  R.Font.Name := SacFonte;
  R.Font.Size := SacFonteCorpo;
  R.Font.Style := [];
  R.Font.Color := SacCorSuperficiePressionada;
end;

procedure SacConsole(Memo: TMemo; Fundo: TColor);
begin
  Memo.ParentFont := False;
  Memo.Font.Name := 'Consolas';
  Memo.Font.Size := SacFonteCorpo;
  Memo.Font.Color := SacCorTexto;
  Memo.Color := Fundo;
end;

procedure SacBotaoPrincipal(Botao: TSacBotao; Icone: TIconeSac);
begin
  Botao.Papel := sbPrincipal;
  Botao.Icone := Icone;
end;

procedure SacBotaoSecundario(Botao: TSacBotao; Icone: TIconeSac);
begin
  Botao.Papel := sbSecundario;
  Botao.Icone := Icone;
end;

procedure SacBotaoPerigo(Botao: TSacBotao; Icone: TIconeSac);
begin
  Botao.Papel := sbPerigo;
  Botao.Icone := Icone;
end;

procedure SacBotaoIcone(Botao: TSacBotao; Icone: TIconeSac);
begin
  Botao.Papel := sbSecundario;
  Botao.Icone := Icone;
  Botao.SomenteIcone := True;
  Botao.ShowHint := True;
end;

end.
