program TDBGridTest;

uses
  Vcl.Forms,
  GridTest in 'GridTest.pas' {Form2},
  DBGridHelper in 'DBGridHelper.pas',
  PastePreviewForm in 'PastePreviewForm.pas' {frmPastePreview};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm2, Form2);
  Application.CreateForm(TfrmPastePreview, frmPastePreview);
  Application.Run;
end.
