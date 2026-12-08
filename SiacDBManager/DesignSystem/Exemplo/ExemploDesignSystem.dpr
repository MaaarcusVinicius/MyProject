program ExemploDesignSystem;

{$R *.res}

uses
  Vcl.Forms,
  Siac.DesignSystem.Tema in '..\Siac.DesignSystem.Tema.pas',
  Siac.DesignSystem.Icones in '..\Siac.DesignSystem.Icones.pas',
  Siac.DesignSystem.Janelas in '..\Siac.DesignSystem.Janelas.pas',
  Siac.DesignSystem.Layout in '..\Siac.DesignSystem.Layout.pas',
  Siac.DesignSystem.Controles in '..\Siac.DesignSystem.Controles.pas',
  ExemploDesignSystem.Formulario in 'ExemploDesignSystem.Formulario.pas';

var
  Formulario: TFrmExemploDesignSystem;

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TFrmExemploDesignSystem, Formulario);
  Application.Run;
end.
