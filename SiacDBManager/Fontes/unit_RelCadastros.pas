unit unit_RelCadastros;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.StdCtrls, Data.DB,
  DBAccess, Ora, MemDS, Vcl.Buttons, frxExportXLSX, frxClass, frxDesgn,
  frxExportBaseDialog, frxExportPDF, frxDBSet, uDataModule, Classe.funcoes,
  Siac.DesignSystem.Tema, Siac.DesignSystem.Controles,
  Siac.DesignSystem.Icones, Siac.DesignSystem.Janelas,
  Siac.DesignSystem.Aplicacao;

type
  TuViewRelCadastros = class(TForm)
    pnl_fundoRelCadastros: TPanel;
    pnl_barraCadastros: TPanel;
    ico_relCadastros: TSacIcone;
    lbl_nomeTela: TLabel;
    lbl_descricao: TLabel;
    pnl_nomeTela: TPanel;
    qry_relCadastros: TOraQuery;
    ds_relCadastros: TOraDataSource;
    pnl_botoes: TPanel;
    btn_confirma: TSacBotao;
    btn_cancelar: TSacBotao;
    relatorioCadastro: TfrxReport;
    Frx_cadastro: TfrxDBDataset;
    frxPDFExport1: TfrxPDFExport;
    frxXLSXExport1: TfrxXLSXExport;
    pnl_containerEdtRel: TPanel;
    edt_editRelCadastro: TSacBotao;
    procedure btn_cancelarClick(Sender: TObject);
    procedure btn_confirmaClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure edt_editRelCadastroClick(Sender: TObject);
  private
  public
    procedure AplicarTema;
    { Public declarations }
  end;

var
  uViewRelCadastros: TuViewRelCadastros;

implementation

uses
  uViewMain;

{$R *.dfm}

procedure TuViewRelCadastros.AplicarTema;
begin
  SacAplicarTemaFormulario(Self);
  Color := SacCorSuperficie;

  SacAplicarSuperficie(pnl_fundoRelCadastros);
  SacCabecalho(pnl_barraCadastros);
  SacRodape(pnl_nomeTela);
  SacAplicarSuperficie(pnl_containerEdtRel, SacCorFundo);
  SacAplicarSuperficie(pnl_botoes, SacCorFundo);

  ico_relCadastros.Cor := clWhite;
  lbl_nomeTela.ParentFont := False;
  lbl_nomeTela.Font.Name := SacFonte;
  lbl_nomeTela.Font.Size := SacFonteCorpo + 4;
  lbl_nomeTela.Font.Style := [fsBold];
  lbl_nomeTela.Font.Color := clWhite;

  SacTextoAuxiliar(lbl_descricao);

  SacBotaoSecundario(edt_editRelCadastro, siEditar);
  SacBotaoPrincipal(btn_confirma, siImprimir);
  SacBotaoSecundario(btn_cancelar, siFechar);

  // Moldura sem cabeçalho nativo, arraste e fechamento pelo cabeçalho interno
  lbl_nomeTela.Anchors := [akLeft, akTop, akRight];
  lbl_nomeTela.Width := pnl_barraCadastros.ClientWidth - 56 - 42;
  SacAplicarMolduraSemTitulo(Self);
  TSacBotoesJanela.Create(Self, pnl_barraCadastros, SacEspacoCurto, nil, True);
  SacVincularCabecalho(Self, pnl_barraCadastros);
  SacVincularCabecalho(Self, lbl_nomeTela);
end;

procedure TuViewRelCadastros.btn_cancelarClick(Sender: TObject);
begin
  Close;
end;

procedure TuViewRelCadastros.btn_confirmaClick(Sender: TObject);
begin
  relatorioCadastro.ShowReport();
end;

procedure TuViewRelCadastros.edt_editRelCadastroClick(Sender: TObject);
begin

  if not FileExists(ExtractFilePath(Application.ExeName) + 'Relatorios\RelatorioFichaCadastro.fr3') then
  begin
    relatorioCadastro.SaveToFile(ExtractFilePath(Application.ExeName) + 'Relatorios\RelatorioFichaCadastro.fr3');
  end;
  if FileExists(ExtractFilePath(Application.ExeName) + 'Relatorios\RelatorioFichaCadastro.fr3') then
  begin
    relatorioCadastro.LoadFromFile(ExtractFilePath(Application.ExeName) + 'Relatorios\RelatorioFichaCadastro.fr3');
  end;
  relatorioCadastro.DesignReport;
end;

procedure TuViewRelCadastros.FormCreate(Sender: TObject);
begin
 AplicarTema;

 qry_relCadastros.Session := DmModule.orsConexao;
 qry_relCadastros.close;
 qry_relCadastros.Open;

   if FileExists(ExtractFilePath(Application.ExeName) + 'Relatorios\RelatorioFichaCadastro.fr3') then
  begin
    relatorioCadastro.LoadFromFile(ExtractFilePath(Application.ExeName) + 'Relatorios\RelatorioFichaCadastro.fr3');
  end;

end;

end.
