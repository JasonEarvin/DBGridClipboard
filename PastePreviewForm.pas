unit PastePreviewForm;

interface

uses
  System.Classes, Vcl.Forms, Vcl.Controls, Vcl.DBGrids, Vcl.StdCtrls,Vcl.Graphics, Data.DB,
  FireDAC.Comp.Client, Vcl.Grids, Vcl.ExtCtrls, System.Types, System.SysUtils,
  System.Variants;

type
  TfrmPastePreview = class(TForm)
    DBGridPreview: TDBGrid;
    dsPreview: TDataSource;
    btnConfirm: TButton;
    btnCancel: TButton;
    pnlButtons: TPanel;
    DBGridCurrent: TDBGrid;
    dsCurrent: TDataSource;
    lblCurrent: TLabel;
    lblPreview: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure DBGridCurrentDrawColumnCell(
      Sender: TObject;
      const Rect: TRect;
      DataCol: Integer;
      Column: TColumn;
      State: TGridDrawState
    );
    procedure DBGridPreviewDrawColumnCell(
      Sender: TObject;
      const Rect: TRect;
      DataCol: Integer;
      Column: TColumn;
      State: TGridDrawState
    );
  private
    FSourceDataSet: TDataSet;
    { Private declarations }
  public
    property SourceDataSet: TDataSet read FSourceDataSet write FSourceDataSet;
    function Execute(AMemTable: TFDMemTable): Boolean;
    { Public declarations }
  end;

var
  frmPastePreview: TfrmPastePreview;

implementation

{$R *.dfm}

uses
  DBGridHelper;

// Displays the preview form with the provided memory dataset
// Returns True if user confirms (OK), False if cancelled
function TfrmPastePreview.Execute(AMemTable: TFDMemTable): Boolean;
var
  CurrentMem: TFDMemTable;
  BmkField: TField;
  Bmk: TBookmark;
begin
  Result := False;

  if not Assigned(AMemTable) then
    Exit;

  // Bottom Grid (New Values)
  dsPreview.DataSet := AMemTable;
  DBGridPreview.DataSource := dsPreview;

  // Only build top comparison grid if bookmark field exists
  if AMemTable.FindField('__SRC_BMK__') <> nil then
  begin
    if not Assigned(FSourceDataSet) then
      Exit;

    CurrentMem := TFDMemTable.Create(Self);
    CurrentMem.FieldDefs.Assign(FSourceDataSet.FieldDefs);
    CurrentMem.CreateDataSet;

    AMemTable.First;
    while not AMemTable.Eof do
    begin
      BmkField := AMemTable.FieldByName('__SRC_BMK__');
      if Length(BmkField.AsBytes) > 0 then
      begin
        SetLength(Bmk, Length(BmkField.AsBytes));
        Move(BmkField.AsBytes[0], Bmk[0], Length(BmkField.AsBytes));

        if FSourceDataSet.BookmarkValid(Bmk) then
        begin
          FSourceDataSet.GotoBookmark(Bmk);

          CurrentMem.Append;
          CurrentMem.CopyFields(FSourceDataSet);
          CurrentMem.Post;
        end;
      end;
      //Bmk := TBookmark(BmkField.AsBytes);

      AMemTable.Next;
    end;

    dsCurrent.DataSet := CurrentMem;
    DBGridCurrent.DataSource := dsCurrent;
  end
  else
  begin
    // Insert mode hide current grid
    DBGridCurrent.Visible := False;
  end;

  Result := (ShowModal = mrOk);
end;

procedure TfrmPastePreview.FormCreate(Sender: TObject);
begin
  DBGridCurrent.OnDrawColumnCell := DBGridCurrentDrawColumnCell;
  DBGridPreview.OnDrawColumnCell := DBGridPreviewDrawColumnCell;
end;

//CURRENT
procedure TfrmPastePreview.DBGridCurrentDrawColumnCell(
  Sender: TObject;
  const Rect: TRect;
  DataCol: Integer;
  Column: TColumn;
  State: TGridDrawState
);
var
  PreviewDS: TDataSet;
  CurrentDS: TDataSet;
  PreviewField: TField;
  IsChanged: Boolean;
begin
  if not Assigned(Column.Field) then
  begin
    DBGridCurrent.DefaultDrawColumnCell(Rect, DataCol, Column, State);
    Exit;
  end;

  PreviewDS := dsPreview.DataSet;
  CurrentDS := dsCurrent.DataSet;

  if not Assigned(PreviewDS) or not Assigned(CurrentDS) then
  begin
    DBGridCurrent.DefaultDrawColumnCell(Rect, DataCol, Column, State);
    Exit;
  end;

  // Move PreviewDS to same RecNo as CurrentDS
  if (CurrentDS.RecNo > 0) and (CurrentDS.RecNo <= PreviewDS.RecordCount) then
    PreviewDS.RecNo := CurrentDS.RecNo
  else
  begin
    DBGridCurrent.DefaultDrawColumnCell(Rect, DataCol, Column, State);
    Exit;
  end;

  PreviewField := PreviewDS.FindField(Column.Field.FieldName);
  if not Assigned(PreviewField) then
  begin
    DBGridCurrent.DefaultDrawColumnCell(Rect, DataCol, Column, State);
    Exit;
  end;

  IsChanged :=
    not VarSameValue(
      Column.Field.Value,
      PreviewField.Value
    );

  if IsChanged then
  begin
    DBGridCurrent.Canvas.Brush.Color := clBlue;
    DBGridCurrent.Canvas.Font.Color := clWhite;
    DBGridCurrent.Canvas.FillRect(Rect);
  end;

  DBGridCurrent.DefaultDrawColumnCell(Rect, DataCol, Column, State);
end;

// Custom cell drawing logic
// Highlights cells that differ from original dataset
procedure TfrmPastePreview.DBGridPreviewDrawColumnCell(
  Sender: TObject;
  const Rect: TRect;
  DataCol: Integer;
  Column: TColumn;
  State: TGridDrawState
);
var
  IsChanged: Boolean;
begin
  if not Assigned(Column.Field) then
  begin
    DBGridPreview.DefaultDrawColumnCell(Rect, DataCol, Column, State);
    Exit;
  end;

  IsChanged :=
    DBGridPreview.IsPreviewCellChanged(
      dsPreview.DataSet,
      FSourceDataSet,
      Column.Field.FieldName
    );

  if IsChanged then
  begin
    DBGridPreview.Canvas.Brush.Color := clRed;
    DBGridPreview.Canvas.Font.Color := clWhite;
    DBGridPreview.Canvas.FillRect(Rect);
  end;

  DBGridPreview.DefaultDrawColumnCell(Rect, DataCol, Column, State);
end;

end.
