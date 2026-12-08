unit classe.ManagerDeleteEmpresa;

interface

uses
  System.SysUtils, System.Classes, DAScript, OraScript,
  Data.DB, DBAccess, Ora, MemDS, Classe.BancoDados, uDataModule;

type
  TManagerDeleteEmpresa = class
  private
    qry_deletandoEmpresas: TOraQuery;
    OraScriptDeletandoEmpresa: TOraScript;

    FQueryTransferirCadastros: TClasseBancoDados;
    FQueryTransferirFuncionarios: TClasseBancoDados;
    FQueryEmpresaPadrao: TClasseBancoDados;

  public
    constructor Create(AConnection: TOraSession);
    destructor Destroy; override;

    procedure Gerar(const AEmpresaID: string);
    function GetScripts: string;
    procedure Executar;

    procedure ValidarEmpresaPadrao(const AEmpresaID: string);

    procedure TransferirCadastros(const SetEmpresaId, AEmpresaID: string;
                                  const DesativarCadastros: Boolean);

    procedure TransferirFuncionarios(const SetEmpresaId, AEmpresaID: string;
                                     const DesativarFuncionarios: Boolean);


  end;

implementation

{ TScriptGeneratorDeleteEmpresas }

constructor TManagerDeleteEmpresa.Create(AConnection: TOraSession);
begin

  FQueryTransferirCadastros := TClasseBancoDados.Create(DmModule.orsConexao);
  FQueryTransferirFuncionarios := TClasseBancoDados.Create(DmModule.orsConexao);
  FQueryEmpresaPadrao := TClasseBancoDados.Create(DmModule.orsConexao);

  qry_deletandoEmpresas := TOraQuery.Create(nil);
  qry_deletandoEmpresas.Session := AConnection;

  OraScriptDeletandoEmpresa := TOraScript.Create(nil);
  OraScriptDeletandoEmpresa.Session := AConnection;

  qry_deletandoEmpresas.SQL.Text :=
    'SELECT ''DELETE FROM '' || C.TABLE_NAME || '' WHERE '' || C.COLUMN_NAME ||'' = '' ||:pEMPRESA_ID|| '';'' AS SCRIPT '+
    '  FROM COLS C, USER_TABLES T '+
    ' WHERE C.TABLE_NAME = T.TABLE_NAME '+
    '   AND C.COLUMN_NAME IN (''EMPRESA_ID'', ''SIAC_EMPRESA_ID'') '+
    '   AND C.TABLE_NAME NOT IN (''CADASTROS'', ''EMPRESAS'',''PROMOCOES'',''FUNCIONARIOS'') '+
    '   AND C.TABLE_NAME NOT LIKE ''%PARAMETRO%''  '+
    '   UNION ALL '+
    'SELECT ''DELETE FROM '' || C.TABLE_NAME || '' WHERE '' || C.COLUMN_NAME || '' = '' ||:pEMPRESA_ID|| '';'' AS SCRIPT '+
    '  FROM COLS C, USER_TABLES T '+
    ' WHERE C.TABLE_NAME = T.TABLE_NAME '+
    '   AND C.COLUMN_NAME IN (''EMPRESA_ID'', ''SIAC_EMPRESA_ID'') '+
    '   AND C.TABLE_NAME LIKE ''%PARAMETRO%'' '+
    '   UNION ALL '+
    'SELECT ''DELETE FROM '' || C.TABLE_NAME || '' WHERE '' || C.COLUMN_NAME || '' = '' ||:pEMPRESA_ID|| '';'' AS SCRIPT '+
    '  FROM COLS C, USER_TABLES T '+
    ' WHERE C.TABLE_NAME = T.TABLE_NAME '+
    '   AND (C.COLUMN_NAME IN (''EMPRESA_ID'', ''SIAC_EMPRESA_ID'')) '+
    '   AND C.TABLE_NAME = ''EMPRESAS'' ';
end;

destructor TManagerDeleteEmpresa.Destroy;
begin
  qry_deletandoEmpresas.Free;
  OraScriptDeletandoEmpresa.Free;
  FQueryTransferirCadastros.Free;
  FQueryTransferirFuncionarios.Free;
  FQueryEmpresaPadrao.Free;
  inherited;
end;

procedure TManagerDeleteEmpresa.Gerar(const AEmpresaID: string);
begin
  OraScriptDeletandoEmpresa.SQL.Clear;

  qry_deletandoEmpresas.Close;
  if qry_deletandoEmpresas.Params.FindParam('pEMPRESA_ID') <> nil then
    qry_deletandoEmpresas.ParamByName('pEMPRESA_ID').AsString := AEmpresaID;

  qry_deletandoEmpresas.Open;

  qry_deletandoEmpresas.First;
  while not qry_deletandoEmpresas.Eof do
  begin
    OraScriptDeletandoEmpresa.SQL.Add(qry_deletandoEmpresas.FieldByName('SCRIPT').AsString);
    qry_deletandoEmpresas.Next;
  end;
end;

function TManagerDeleteEmpresa.GetScripts: string;
begin
  Result := OraScriptDeletandoEmpresa.SQL.Text;
end;

procedure TManagerDeleteEmpresa.TransferirCadastros(
  const SetEmpresaId, AEmpresaID: string;
  const DesativarCadastros: Boolean);
var
  SQL: string;
begin
  SQL :=
    'UPDATE CADASTROS C ' +
    '   SET C.EMPRESA_ID = :vSetEmpresaID';

  // Se marcado, adiciona a desativação
  if DesativarCadastros then
    SQL := SQL + ', C.SITUACAO = ''Inativo''';

  SQL := SQL +
    ' WHERE C.EMPRESA_ID = :vEMPRESA_ID';

  FQueryTransferirCadastros.SetSQL(SQL);

  FQueryTransferirCadastros.AddParam('vSetEmpresaID', SetEmpresaId);
  FQueryTransferirCadastros.AddParam('vEMPRESA_ID', AEmpresaID);

  FQueryTransferirCadastros.ExecutarComando;
end;

procedure TManagerDeleteEmpresa.TransferirFuncionarios(const SetEmpresaId,
  AEmpresaID: string; const DesativarFuncionarios: Boolean);
var
  SQL: string;
begin
  SQL :=
    'UPDATE FUNCIONARIOS C ' +
    '   SET C.EMPRESA_ID = :vSetEmpresaID';

  // Se marcado, adiciona a desativação
  if DesativarFuncionarios then
    SQL := SQL + ', C.ATIVO = ''N''';

  SQL := SQL +
    ' WHERE C.EMPRESA_ID = :vEMPRESA_ID AND C.EMPRESA_ID IS NULL ';

  FQueryTransferirFuncionarios.SetSQL(SQL);

  FQueryTransferirFuncionarios.AddParam('vSetEmpresaID', SetEmpresaId);
  FQueryTransferirFuncionarios.AddParam('vEMPRESA_ID', AEmpresaID);

  FQueryTransferirFuncionarios.ExecutarComando;

end;

procedure TManagerDeleteEmpresa.ValidarEmpresaPadrao(const AEmpresaID: string);
var
  EmpresaPadraoAtual: string;
begin
  // 1. Busca a empresa padrão atual
  FQueryEmpresaPadrao.SetSQL('SELECT EMPRESA_ID FROM EMPRESA_PADRAO');
  FQueryEmpresaPadrao.ExecutarConsulta;

  if FQueryEmpresaPadrao.GetQuery.IsEmpty then
    Exit;

  EmpresaPadraoAtual :=
    Trim(FQueryEmpresaPadrao.GetQuery.FieldByName('EMPRESA_ID').AsString);

  // 2. Verifica se a empresa que será deletada é a empresa padrão
  if SameText(EmpresaPadraoAtual, Trim(AEmpresaID)) then
  begin
    // 3. Atualiza a empresa padrão para outra empresa válida
    FQueryEmpresaPadrao.SetSQL(
      'UPDATE EMPRESA_PADRAO E ' +
      '   SET E.EMPRESA_ID = ( ' +
      '       SELECT EMP.EMPRESA_ID ' +
      '         FROM EMPRESAS EMP ' +
      '        WHERE EMP.EMPRESA_ID <> :pEMPRESA_ID ' +
      '          AND ROWNUM = 1 ' +
      '   )'
    );

    FQueryEmpresaPadrao.AddParam('pEMPRESA_ID', AEmpresaID);
    FQueryEmpresaPadrao.ExecutarComando;
  end;
end;


procedure TManagerDeleteEmpresa.Executar;
begin
  if OraScriptDeletandoEmpresa.SQL.Count = 0 then
    raise Exception.Create('Nenhum script gerado para executar.');

  OraScriptDeletandoEmpresa.Execute;
end;

end.

