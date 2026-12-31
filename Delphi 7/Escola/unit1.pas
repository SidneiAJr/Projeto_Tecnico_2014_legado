unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, mysql80conn, SQLDB, Forms, Controls, Graphics, Dialogs,
  StdCtrls, Menus,Unit2;

type

  { TForm1 }

  TForm1 = class(TForm)
    btn_logar: TButton;
    btn_limpar: TButton;
    ed_usuario: TEdit;
    ed_senha: TEdit;
    lb_titulo: TLabel;
    MySQL80Connection1: TMySQL80Connection;
    SQLQuery1: TSQLQuery;
    SQLTransaction1: TSQLTransaction;
    procedure btn_logarClick(Sender: TObject);
    procedure btn_limparClick(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure ed_usuarioChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure Label1Click(Sender: TObject);
  private

  public

  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

{ TForm1 }

procedure TForm1.btn_logarClick(Sender: TObject);
begin
  if (Trim(ed_usuario.Text) = '') or (ed_senha.Text = '') then
  begin
    ShowMessage('Preencha usuário e senha!');
    Exit;
  end;

  try
    SQLQuery1.Close;
    SQLQuery1.Database := MySQL80Connection1;
    SQLQuery1.SQL.Text :=
      'SELECT id FROM usuarios ' +
      'WHERE login = :login AND senha_hash = SHA2(:senha, 256)';
    SQLQuery1.ParamByName('login').AsString := Trim(ed_usuario.Text);
    SQLQuery1.ParamByName('senha').AsString := ed_senha.Text;
    SQLQuery1.Open;

    if SQLQuery1.EOF then
      ShowMessage('Usuário ou senha incorretos.')
    else
      begin
      SQLQuery1.Close;
      Hide;              // esconde o login
      main.ShowModal;    // abre a principal e espera
      Close;
    end;
  except
    on E: Exception do
      ShowMessage('Erro no banco: ' + E.Message);
  end;
end;

procedure TForm1.btn_limparClick(Sender: TObject);
begin

end;

procedure TForm1.Button1Click(Sender: TObject);
begin

end;

procedure TForm1.ed_usuarioChange(Sender: TObject);
begin

end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  try
    MySQL80Connection1.HostName := 'localhost';
    MySQL80Connection1.Port := 3306;
    MySQL80Connection1.DatabaseName := 'db';
    MySQL80Connection1.UserName := 'root';        // seu usuário
    MySQL80Connection1.Password := 'root';   // sua senha
    MySQL80Connection1.Transaction := SQLTransaction1;

    MySQL80Connection1.Open;
  except
    on E: Exception do
      ShowMessage('Erro ao conectar: ' + E.Message);
  end;
end;

procedure TForm1.Label1Click(Sender: TObject);
begin

end;

end.

