program ExportXML;

uses
  Vcl.Forms,
  classExporXML in 'classExporXML.pas' {frmExportXML},
  uDataModule in '..\SiacDBManager\Fontes\uDataModule.pas' {DmModule: TDataModule},
  classe.BancoDados in '..\SiacDBManager\Fontes\classe.BancoDados.pas',
  Classe.funcoes in '..\SiacDBManager\Fontes\Classe.funcoes.pas',
  uViewMensagens in '..\SiacDBManager\Fontes\uViewMensagens.pas' {ViewMensagens},
  uExportadorXML in 'uExportadorXML.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TfrmExportXML, frmExportXML);
  Application.CreateForm(TDmModule, DmModule);
  Application.CreateForm(TViewMensagens, ViewMensagens);
  Application.Run;
end.
