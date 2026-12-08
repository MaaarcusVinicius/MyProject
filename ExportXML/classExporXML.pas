unit classExporXML;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Variants,
  System.Classes,
  System.Notification,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.Buttons,
  FileCtrl,
  uDataModule;

type
  TfrmExportXML = class(TForm)
    pnl_fundo: TPanel;
    pnl_rodape: TPanel;
    pnl_1: TPanel;
    pnl_2: TPanel;
    pnl_3: TPanel;
    btn_alerta: TSpeedButton;

    NotificationCenter1: TNotificationCenter;
    Shape1: TShape;
    eUsuario: TEdit;
    eSenha: TEdit;
    eServidor: TEdit;
    BtConectar: TBitBtn;
    BtDesconectar: TBitBtn;
    lbl_LbServidor: TLabel;
    lbl_LbSenha: TLabel;
    lbl_LbAlias: TLabel;

    procedure btn_alertaClick(Sender: TObject);
    procedure BtConectarClick(Sender: TObject);
    procedure CtrlBotoes(Modo: Boolean);
    procedure BtDesconectarClick(Sender: TObject);

  private
  public
  end;

var
  frmExportXML: TfrmExportXML;

implementation

uses
  Classe.funcoes, classe.BancoDados, uViewMensagens, uExportadorXML;

{$R *.dfm}

procedure TfrmExportXML.BtConectarClick(Sender: TObject);
begin

  if (eUsuario.Text = '') then
  begin
      fnc_criar_menssagem('CONFIGURAÇÃO AO BANCO DE DADOS ORACLE',
               'Parâmetros de acesso inválidos...',
               'Informe o USUÁRIO para conectar ao banco de dados.',
                ExtractFilePath(Application.ExeName) + 'Arquivos\icones\database_error.png', 'OK');
                eUsuario.SetFocus;
                abort;
  end;

  if (eServidor.Text = '')then
  begin
      fnc_criar_menssagem('CONFIGURAÇÃO AO BANCO DE DADOS ORACLE',
               'Parâmetros de acesso inválidos...',
               'Informe o SERVIDOR para conectar ao banco de dados.',
                ExtractFilePath(Application.ExeName) + 'Arquivos\icones\database_error.png', 'OK');
                eServidor.SetFocus;
                abort;
  end;

  if ( eSenha.Text = '' ) then
  begin
      fnc_criar_menssagem('CONFIGURAÇÃO AO BANCO DE DADOS ORACLE',
        'Parâmetros de acesso inválidos...',
        'Informe a SENHA para conectar ao banco de dados.',
        ExtractFilePath(Application.ExeName) + 'Arquivos\icones\database_error.png',
        'OK');
  end;


  if uDataModule.DmModule.ConectarBd(eUsuario.Text, eSenha.Text, eServidor.Text) then
  begin
    CtrlBotoes(True);

        fnc_criar_menssagem('CONFIGURAÇÃO AO BANCO DE DADOS ORACLE',
               'Configuração de banco de dados',
               'Conexão com o banco de dados estabelecida com sucesso!',
                ExtractFilePath(Application.ExeName) + 'Arquivos\icones\database_connection.png', 'OK');

    //Ativando a qry do DBGridEmpresas | Alimenta ComboBox Deleta Empresa
    try


    except
      on E: Exception do
      begin
        fnc_criar_menssagem(
          'ALERTA',
          'Falha ao carregar empresas',
          'Não foi possível abrir a consulta "Empresas".' + sLineBreak +
          'Verifique se as tabelas existem no banco de dados logado.' + sLineBreak +
          'Detalhes técnicos: ' + E.Message,
          ExtractFilePath(Application.ExeName) + 'Arquivos\icones\icon_aviso.png',
          'OK'  );
      end;
    end;


  end
  else
  begin
    CtrlBotoes(False);
   fnc_criar_menssagem('CONFIGURAÇÃO AO BANCO DE DADOS ORACLE',
                   'Falha na configuração de banco de dados!',
                   'Verifique as configurações de conexão.',
                    ExtractFilePath(Application.ExeName) + 'Arquivos\icones\database_error.png',
                   'OK');
  end;

end;


procedure TfrmExportXML.btn_alertaClick(Sender: TObject);
var
  AnoTexto: string;
  Diretorio: string;
  Ano: Integer;
  Exportador: TExportadorXML;
  Quantidade: Integer;
begin
  if not uDataModule.DmModule.StatusConectado then
  begin
    ShowMessage(
      'Conecte ao banco Oracle antes de exportar.'
    );
    Exit;
  end;

  AnoTexto := FormatDateTime('yyyy', Date);

  if not InputQuery(
    'Exportação de XML',
    'Informe o ano que deseja exportar:',
    AnoTexto
  ) then
    Exit;

  if not TryStrToInt(AnoTexto, Ano) then
  begin
    ShowMessage('Informe um ano válido.');
    Exit;
  end;

  if (Ano < 1900) or (Ano > 9998) then
  begin
    ShowMessage('O ano informado é inválido.');
    Exit;
  end;

  Diretorio := '';

  if not SelectDirectory(
    'Selecione o diretório de destino',
    '',
    Diretorio
  ) then
    Exit;

  Exportador := nil;
  Screen.Cursor := crHourGlass;
  btn_alerta.Enabled := False;

  try
    try
      Exportador := TExportadorXML.Create(
        Diretorio,
        Ano
      );

      Quantidade := Exportador.Executar;

      ShowMessage(
        Format(
          'Exportação concluída!' + sLineBreak +
          'Ano: %d' + sLineBreak +
          'Arquivos exportados: %d' + sLineBreak +
          'Diretório: %s',
          [Ano, Quantidade, Diretorio]
        )
      );
    except
      on E: Exception do
        ShowMessage(
          'Erro na exportação:' +
          sLineBreak + E.Message
        );
    end;
  finally
    Exportador.Free;
    btn_alerta.Enabled := True;
    Screen.Cursor := crDefault;
  end;
end;



procedure TfrmExportXML.CtrlBotoes(Modo: Boolean);
begin
  BtConectar.Enabled := not (Modo);
  BtDesconectar.Enabled := not (BtConectar.Enabled);
  eUsuario.Enabled := not (Modo);
  eSenha.Enabled := not (Modo);
  eServidor.Enabled := not (Modo);

  if Modo then
    Shape1.Brush.Color := clTeal
  else
    Shape1.Brush.Color := clSilver;

end;

procedure TfrmExportXML.BtDesconectarClick(Sender: TObject);
begin
  if uDataModule.DmModule.DesconectarBd then
  begin
    CtrlBotoes(False);
  end;
end;

end.
