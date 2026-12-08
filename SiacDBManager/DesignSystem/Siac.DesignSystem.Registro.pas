unit Siac.DesignSystem.Registro;

interface

procedure Register;

implementation

uses
  System.Classes, Siac.DesignSystem.Controles, Siac.DesignSystem.Icones;

procedure Register;
begin
  RegisterComponents('SIAC', [TSacBotao, TSacCampoTexto, TSacCombo, TSacGrade,
    TSacBarraStatus, TSacIcone]);
end;

end.
