unit Unit2;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids;

type
  Tmain = class(TForm)
  private
    edNome, edTurma, edNota: TEdit;
    grade: TStringGrid;
    function NovoEdit(const ADica: string; AEsq, ALarg: Integer): TEdit;
    procedure NovoBotao(const ATexto: string; AEsq: Integer; AClique: TNotifyEvent);
    procedure Carregar;
    procedure SalvarClick(Sender: TObject);
    procedure ExcluirClick(Sender: TObject);
  public
    constructor Create(TheOwner: TComponent); override;
  protected
    procedure DoShow; override;
  end;

var
  main: Tmain;

implementation

uses
  Unit1; // usa a conexão do login

{$R *.lfm}

constructor Tmain.Create(TheOwner: TComponent);
var
  titulo: TLabel;
begin
  inherited Create(TheOwner);
  Caption := 'Sistema Escolar';
  SetBounds(Left, Top, 640, 420);
  Position := poScreenCenter;

  titulo := TLabel.Create(Self);
  titulo.Parent := Self;
  titulo.Caption := 'Cadastro de Alunos';
  titulo.Font.Size := 18;
  titulo.SetBounds(20, 12, 300, 36);

  edNome := NovoEdit('Nome do aluno', 20, 320);
  edTurma := NovoEdit('Turma', 350, 130);
  edNota := NovoEdit('Nota (0 a 10)', 490, 130);

  NovoBotao('Salvar', 20, @SalvarClick);
  NovoBotao('Excluir', 130, @ExcluirClick);

  grade := TStringGrid.Create(Self);
  grade.Parent := Self;
  grade.SetBounds(20, 140, 600, 260);
  grade.Anchors := [akTop, akLeft, akRight, akBottom];
  grade.ColCount := 4;
  grade.RowCount := 1;
  grade.FixedCols := 0;
  grade.Options := grade.Options + [goRowSelect];
  grade.Cells[0, 0] := 'ID';
  grade.Cells[1, 0] := 'Nome';
  grade.Cells[2, 0] := 'Turma';
  grade.Cells[3, 0] := 'Nota';
  grade.ColWidths[0] := 50;
  grade.ColWidths[1] := 320;
  grade.ColWidths[2] := 130;
  grade.ColWidths[3] := 80;
end;

function Tmain.NovoEdit(const ADica: string; AEsq, ALarg: Integer): TEdit;
begin
  Result := TEdit.Create(Self);
  Result.Parent := Self;
  Result.TextHint := ADica;
  Result.SetBounds(AEsq, 60, ALarg, 26);
end;

procedure Tmain.NovoBotao(const ATexto: string; AEsq: Integer; AClique: TNotifyEvent);
var
  b: TButton;
begin
  b := TButton.Create(Self);
  b.Parent := Self;
  b.Caption := ATexto;
  b.OnClick := AClique;
  b.SetBounds(AEsq, 98, 100, 30);
end;

procedure Tmain.DoShow;
begin
  inherited DoShow;
  Carregar; // lista os alunos ao abrir a tela
end;

// carrega a lista toda vez que a tela salva ou exclui
procedure Tmain.Carregar;
var
  linha: Integer;
begin
  grade.RowCount := 1;
  with Form1.SQLQuery1 do
  begin
    Close;
    SQL.Text := 'SELECT id, nome, turma, nota FROM alunos ORDER BY nome';
    Open;
    while not EOF do
    begin
      linha := grade.RowCount;
      grade.RowCount := linha + 1;
      grade.Cells[0, linha] := FieldByName('id').AsString;
      grade.Cells[1, linha] := FieldByName('nome').AsString;
      grade.Cells[2, linha] := FieldByName('turma').AsString;
      grade.Cells[3, linha] := FieldByName('nota').AsString;
      Next;
    end;
    Close;
  end;
end;

procedure Tmain.SalvarClick(Sender: TObject);
var
  nota: Double;
  texto: string;
begin
  texto := StringReplace(edNota.Text, ',', DefaultFormatSettings.DecimalSeparator, []);
  texto := StringReplace(texto, '.', DefaultFormatSettings.DecimalSeparator, []);

  if (Trim(edNome.Text) = '') or (Trim(edTurma.Text) = '') or
     not TryStrToFloat(texto, nota) or (nota < 0) or (nota > 10) then
  begin
    ShowMessage('Preencha nome, turma e uma nota de 0 a 10.');
    Exit;
  end;

  try
    with Form1.SQLQuery1 do
    begin
      Close;
      SQL.Text := 'INSERT INTO alunos (nome, turma, nota) VALUES (:nome, :turma, :nota)';
      ParamByName('nome').AsString := Trim(edNome.Text);
      ParamByName('turma').AsString := Trim(edTurma.Text);
      ParamByName('nota').AsFloat := nota;
      ExecSQL;
    end;
    Form1.SQLTransaction1.Commit;
    edNome.Clear;
    edTurma.Clear;
    edNota.Clear;
    Carregar;
    edNome.SetFocus;
  except
    on E: Exception do
    begin
      Form1.SQLTransaction1.Rollback;
      ShowMessage('Erro ao salvar: ' + E.Message);
    end;
  end;
end;

procedure Tmain.ExcluirClick(Sender: TObject);
begin
  if grade.Row < 1 then Exit;
  if MessageDlg('Excluir ' + grade.Cells[1, grade.Row] + '?',
     mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;

  try
    with Form1.SQLQuery1 do
    begin
      Close;
      SQL.Text := 'DELETE FROM alunos WHERE id = :id';
      ParamByName('id').AsInteger := StrToInt(grade.Cells[0, grade.Row]);
      ExecSQL;
    end;
    Form1.SQLTransaction1.Commit;
    Carregar;
  except
    on E: Exception do
    begin
      Form1.SQLTransaction1.Rollback;
      ShowMessage('Erro ao excluir: ' + E.Message);
    end;
  end;
end;

end.
