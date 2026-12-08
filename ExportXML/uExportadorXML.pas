
unit uExportadorXML;

interface

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  System.DateUtils,
  Data.DB,
  Ora,
  DBAccess;

type
  TExportadorXML = class
  private
    FDiretorioBase: string;
    FAno: Word;

    function CriarPastaDestino(
      ADataEmissao: TDateTime
    ): string;

    function ObterNomeArquivo(
      const AChave: string
    ): string;

  public
    constructor Create(
      const ADiretorioBase: string;
      AAno: Word
    );

    function Executar: Integer;
  end;

implementation

uses
  uDataModule;

constructor TExportadorXML.Create(
  const ADiretorioBase: string;
  AAno: Word);
begin
  inherited Create;

  if not Assigned(DmModule) then
    raise Exception.Create(
      'O DataModule não foi inicializado.'
    );

  if not DmModule.StatusConectado then
    raise Exception.Create(
      'Conecte ao banco Oracle antes de exportar.'
    );

  if (AAno < 1900) or (AAno > 9998) then
    raise Exception.Create(
      'O ano informado deve estar entre 1900 e 9998.'
    );

  if Trim(ADiretorioBase) = '' then
    raise Exception.Create(
      'O diretório de destino não foi informado.'
    );

  FDiretorioBase := ExcludeTrailingPathDelimiter(
    Trim(ADiretorioBase)
  );

  FAno := AAno;
end;

function TExportadorXML.CriarPastaDestino(
  ADataEmissao: TDateTime): string;
const
  Meses: array[1..12] of string = (
    '01-Janeiro',
    '02-Fevereiro',
    '03-Marco',
    '04-Abril',
    '05-Maio',
    '06-Junho',
    '07-Julho',
    '08-Agosto',
    '09-Setembro',
    '10-Outubro',
    '11-Novembro',
    '12-Dezembro'
  );
var
  Ano: Word;
  Mes: Word;
  Dia: Word;
  PastaAno: string;
begin
  DecodeDate(ADataEmissao, Ano, Mes, Dia);

  if Ano <> FAno then
    raise Exception.Create(
      'A data de emissão não pertence ao ano selecionado.'
    );

  PastaAno := TPath.Combine(
    FDiretorioBase,
    IntToStr(FAno)
  );

  Result := TPath.Combine(
    PastaAno,
    Meses[Mes]
  );

  TDirectory.CreateDirectory(Result);
end;

function TExportadorXML.ObterNomeArquivo(
  const AChave: string): string;
begin
  if Trim(AChave) = '' then
    raise Exception.Create(
      'A chave do documento não foi informada.'
    );

  Result := AChave + '.xml';
end;

function TExportadorXML.Executar: Integer;
var
  Q: TOraQuery;
  DataInicial: TDateTime;
  DataFinal: TDateTime;
  DataEmissao: TDateTime;
  Chave: string;
  Pasta: string;
  Arquivo: string;
  ConteudoXML: string;
  CampoXML: TField;
begin
  Result := 0;

  if not DmModule.StatusConectado then
    raise Exception.Create(
      'A conexão com o Oracle foi encerrada.'
    );

  DataInicial := EncodeDate(FAno, 1, 1);
  DataFinal := EncodeDate(FAno + 1, 1, 1);

  TDirectory.CreateDirectory(
    TPath.Combine(FDiretorioBase, IntToStr(FAno))
  );

  Q := TOraQuery.Create(nil);
  try
    Q.Session := DmModule.orsConexao;

    Q.SQL.Text :=
      'SELECT CHAVE, DT_EMISSAO, XML ' +
      'FROM MONITORA_XML ' +
      'WHERE DT_EMISSAO >= :P_INICIAL ' +
      '  AND DT_EMISSAO < :P_FINAL ' +
      '  AND XML IS NOT NULL ' +
      'ORDER BY DT_EMISSAO, CHAVE';

    Q.ParamByName('P_INICIAL').AsDateTime :=
      DataInicial;

    Q.ParamByName('P_FINAL').AsDateTime :=
      DataFinal;

    Q.Open;

    CampoXML := Q.FieldByName('XML');

    while not Q.Eof do
    begin
      if not Q.FieldByName('DT_EMISSAO').IsNull and
         not CampoXML.IsNull then
      begin
        Chave := Trim(
          Q.FieldByName('CHAVE').AsString
        );

        DataEmissao :=
          Q.FieldByName('DT_EMISSAO').AsDateTime;

        ConteudoXML := CampoXML.AsString;

        if (Chave <> '') and
           (Trim(ConteudoXML) <> '') then
        begin
          Pasta := CriarPastaDestino(DataEmissao);

          Arquivo := TPath.Combine(
            Pasta,
            ObterNomeArquivo(Chave)
          );

          if not TFile.Exists(Arquivo) then
          begin
            TFile.WriteAllText(
              Arquivo,
              ConteudoXML,
              TEncoding.UTF8
            );

            Inc(Result);
          end;
        end;
      end;

      Q.Next;
    end;

  finally
    Q.Free;
  end;
end;

end.

