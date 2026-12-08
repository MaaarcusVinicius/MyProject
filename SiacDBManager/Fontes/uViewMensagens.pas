unit uViewMensagens;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Buttons,
  Vcl.Imaging.pngimage, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Error, FireDAC.UI.Intf, FireDAC.Phys.Intf, FireDAC.Stan.Def,
  FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys, FireDAC.Phys.MySQL,
  FireDAC.Phys.MySQLDef, FireDAC.VCLUI.Wait, Data.DB, FireDAC.Comp.Client,
  Siac.DesignSystem.Tema, Siac.DesignSystem.Controles, Siac.DesignSystem.Icones,
  Siac.DesignSystem.Aplicacao;

type
  TViewMensagens = class(TForm)
    pnl_fundo: TPanel;
    shp_fundo: TShape;
    pnl_linhaCabecario: TPanel;
    lbl_titulo_janela: TLabel;
    img_icone: TImage;
    lbl_titulo_menssagem: TLabel;
    lbl_msg: TLabel;
    btn_sim: TSacBotao;
    btn_nao: TSacBotao;
    procedure btn_naoClick(Sender: TObject);
    procedure btn_simClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    procedure AplicarTema;
  public
    sTituloJanela, sTituloMSG, sMSG, sCaminhoIcone, STipo : String;
    bRespostaMSG : Boolean;
  end;

var
  ViewMensagens: TViewMensagens;

implementation

{$R *.dfm}

procedure TViewMensagens.AplicarTema;
begin
  SacAplicarTemaFormulario(Self);
  Color := SacCorSuperficie;

  SacAplicarSuperficie(pnl_fundo);
  shp_fundo.Brush.Style := bsSolid;
  shp_fundo.Brush.Color := SacCorSuperficie;
  shp_fundo.Pen.Style := psSolid;
  shp_fundo.Pen.Mode := pmCopy;
  shp_fundo.Pen.Width := 1;
  shp_fundo.Pen.Color := SacCorBorda;

  pnl_linhaCabecario.Color := SacCorBorda;

  SacTextoAuxiliar(lbl_titulo_janela);

  lbl_titulo_menssagem.ParentFont := False;
  lbl_titulo_menssagem.Font.Name := SacFonte;
  lbl_titulo_menssagem.Font.Size := SacFonteCorpo + 4;
  lbl_titulo_menssagem.Font.Style := [fsBold];
  lbl_titulo_menssagem.Font.Color := SacCorTexto;

  SacRotulo(lbl_msg);

  SacBotaoPrincipal(btn_sim, siConferido);
  SacBotaoSecundario(btn_nao, siFechar);

  btn_sim.Height := SacAlturaBotao;
  btn_nao.Height := SacAlturaBotao;
end;

procedure TViewMensagens.btn_naoClick(Sender: TObject);
begin
  bRespostaMSG := False;
  close;
  Exit;
end;

procedure TViewMensagens.btn_simClick(Sender: TObject);
begin
  bRespostaMSG := True;
  close;
end;

procedure TViewMensagens.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TViewMensagens.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin

  if key = VK_RETURN then
    btn_simClick( Self )
  else
  if key = VK_ESCAPE then
    btn_naoClick( Self );

end;

procedure TViewMensagens.FormShow(Sender: TObject);
begin
  bRespostaMSG := False;

  AplicarTema;

  lbl_titulo_janela.Caption    := UpperCase(sTituloJanela);
  lbl_titulo_menssagem.Caption := sTituloMSG;
  lbl_msg.Caption              := sMSG;

  try
    if (sCaminhoIcone <> '') and FileExists(sCaminhoIcone) then
    begin
      img_icone.Picture.LoadFromFile(sCaminhoIcone);
      img_icone.Visible := True;
    end
    else
      img_icone.Visible := False;
  except
    img_icone.Visible := False;
  end;

  if not img_icone.Visible then
  begin
    lbl_titulo_menssagem.Left := 24;
    lbl_titulo_menssagem.Width := 632;
    lbl_msg.Left := 24;
    lbl_msg.Width := 632;
  end;

  if Stipo = 'OK' then
  begin
    btn_nao.Visible := False;
    btn_sim.Caption := 'OK (Enter)' ;
    btn_sim.Left := btn_nao.Left;
  end;
end;

end.
