unit DBGridHelper;

interface

uses
  System.SysUtils,
  System.Math,
  System.UITypes,
  System.Classes,
  Data.DB,
  Vcl.DBGrids,
  Vcl.Dialogs,
  ClipBrd,
  Winapi.Windows,
  FireDAC.Comp.Client,
  FireDAC.Stan.Error,
  System.Variants;

type
  TDBGridClipboardHelper = class helper for TDBGrid
  private
    //COPY
    function BuildRowText(AGrid: TDBGrid): string;

    //SAVE CSV
    function BuildCSVRow(AGrid: TDBGrid): string;
    function BuildCSVHeader(AGrid: TDBGrid): string;
    function EscapeCSV(const S: string): string;
    procedure SaveSelectedRowsToCSVInternal(const AFileName: string);

    //PASTE IN PLACE
    function BuildPasteInPlacePreview(MemTable: TFDMemTable): Boolean;
    procedure ApplyPasteInPlaceFromPreview(
      const SrcPreview: TDataSet;
      const SkipFields: array of string
    );

    //INSERT AS NEW ROWS
    function BuildInsertPreview(MemTable: TFDMemTable): Boolean;
    procedure ApplyInsertFromPreview(
      const SrcPreview: TDataSet;
      const SkipFields: array of string
    );

    //VALIDATION
    function IsSkippedField(
      const FieldName: string;
      const SkipFields: array of string
    ): Boolean;

    //function GetClipboardMatrix: TArray<TArray<string>>;
    function GetValidatedClipboardText: string;
    procedure ValidatePasteDimensions(
      const Lines: TArray<string>;
      StartCol: Integer;
      IsInsertMode: Boolean
    );
    procedure ValidateRestrictedColumns(
      StartCol: Integer;
      const Lines: TArray<string>
    );
    procedure AssignFieldValue(Field: TField; const Value: string);
  public
    //COPY
    procedure CopyCurrentRow;
    procedure CopySelectedRows;
    procedure CopyGridSelection;
    procedure HandleClipboardShortcuts(var Key: Word; Shift: TShiftState);

    //SAVE CSV
    procedure SaveSelectedRowsToCSV;

    //PASTE IN PLACE
    procedure ExecutePasteInPlace(
      MemTable: TFDMemTable;
      Connection: TFDConnection;
      const SkipFields: array of string
    );

    //INSERT AS NEW ROWS
    procedure ExecuteInsertAsNewRows(
      MemTable: TFDMemTable;
      Connection: TFDConnection;
      const SkipFields: array of string
    );

    //VALIDATION
    function IsPreviewCellChanged(
      PreviewDataSet: TDataSet;
      SourceDataSet: TDataSet;
      FieldName: string
    ): Boolean;
    const PREVIEW_BOOKMARK_FIELD = '__SRC_BMK__';
  end;

implementation

uses
  System.StrUtils, PastePreviewForm;

//Builds TAB-separated string representing the current grid row
function TDBGridClipboardHelper.BuildRowText(AGrid: TDBGrid): string;
var
  I: Integer;
begin
  Result := '';
  for I := 0 to AGrid.Columns.Count - 1 do
  begin
    Result := Result + AGrid.Columns[I].Field.DisplayText;
    if I < AGrid.Columns.Count - 1 then
      Result := Result + #9; // TAB
  end;
end;

//Copies the currently focused row to clipboard as TAB-separated text
procedure TDBGridClipboardHelper.CopyCurrentRow;
var
  DS: TDataSet;
begin
  if not Assigned(DataSource) then
    Exit;

  DS := DataSource.DataSet;
  if not Assigned(DS) or not DS.Active then
    Exit;

  Clipboard.AsText := BuildRowText(Self);
end;

//Copies selected rows to clipboard or falls back to current row
procedure TDBGridClipboardHelper.CopySelectedRows;
var
  I: Integer;
  BM: TBookmark;
  Text: string;
  DS: TDataSet;
begin
  if not Assigned(DataSource) then Exit;

  DS := DataSource.DataSet;
  if not Assigned(DS) or not DS.Active then Exit;

  if SelectedRows.Count = 0 then
  begin
    CopyCurrentRow;
    Exit;
  end;

  Text := '';
  DS.DisableControls;
  BM := DS.GetBookmark;
  try
    for I := 0 to SelectedRows.Count - 1 do
    begin
      DS.GotoBookmark(SelectedRows[I]);
      Text := Text + BuildRowText(Self) + sLineBreak;
    end;
  finally
    DS.GotoBookmark(BM);
    DS.FreeBookmark(BM);
    DS.EnableControls;
  end;

  Clipboard.AsText := Text;
end;

//Determines whether to copy selected rows or only current row
procedure TDBGridClipboardHelper.CopyGridSelection;
begin
  if SelectedRows.Count > 0 then
    CopySelectedRows
  else
    CopyCurrentRow;
end;

// Handles Ctrl+C and Ctrl+V keyboard shortcuts for the grid
procedure TDBGridClipboardHelper.HandleClipboardShortcuts(
  var Key: Word;
  Shift: TShiftState
);
begin
  if (Key = Ord('C')) and (ssCtrl in Shift) then
  begin
    if SelectedRows.Count > 0 then
      CopySelectedRows
    else
      CopyCurrentRow;

    Key := 0;
    Exit;
  end;

  if (Key = Ord('V')) and (ssCtrl in Shift) then
  begin
    // Optional: call ExecutePasteInPlace automatically
    // Or leave it disabled if you want menu-only paste
    Key := 0;
  end;
end;

//Builds a single CSV-formatted row from the current grid row
function TDBGridClipboardHelper.BuildCSVRow(AGrid: TDBGrid): string;
var
  I: Integer;
begin
  Result := '';
  for I := 0 to AGrid.Columns.Count - 1 do
  begin
    Result := Result + EscapeCSV(AGrid.Columns[I].Field.DisplayText);
    if I < AGrid.Columns.Count - 1 then
      Result := Result + ',';
  end;
end;

//Builds CSV header row using grid column captions
function TDBGridClipboardHelper.BuildCSVHeader(AGrid: TDBGrid): string;
var
  I: Integer;
  Parts: TStringList;
begin
  Parts := TStringList.Create;
  try
    Parts.Delimiter := ',';
    Parts.StrictDelimiter := True;

    for I := 0 to AGrid.Columns.Count - 1 do
      Parts.Add(EscapeCSV(AGrid.Columns[I].Title.Caption));

    Result := Parts.DelimitedText;
  finally
    Parts.Free;
  end;
end;

//Escapes special CSV characters and applies proper quoting
function TDBGridClipboardHelper.EscapeCSV(const S: string): string;
begin
  Result := StringReplace(S, '"', '""', [rfReplaceAll]);
  if (Pos(',', Result) > 0) or (Pos('"', Result) > 0) or
     (Pos(#10, Result) > 0) or (Pos(#13, Result) > 0) then
    Result := '"' + Result + '"';
end;

//Opens SaveDialog and exports selected rows to a CSV file
procedure TDBGridClipboardHelper.SaveSelectedRowsToCSV;
var
  SD: TSaveDialog;
begin
  SD := TSaveDialog.Create(nil);
  try
    SD.Filter := 'CSV Files (*.csv)|*.csv';
    SD.DefaultExt := 'csv';

    if SD.Execute and (SD.FileName <> '') then
      SaveSelectedRowsToCSVInternal(SD.FileName);
  finally
    SD.Free;
  end;
end;

//Writes selected rows and headers to CSV file internally
procedure TDBGridClipboardHelper.SaveSelectedRowsToCSVInternal(const AFileName: string);
var
  SL: TStringList;
  I: Integer;
  BM: TBookmark;
  DS: TDataSet;
begin
  if not Assigned(DataSource) then Exit;

  DS := DataSource.DataSet;
  if not Assigned(DS) or not DS.Active then Exit;

  SL := TStringList.Create;
  DS.DisableControls;
  try
    SL.Add(BuildCSVHeader(Self));

    BM := DS.GetBookmark;
    try
      if SelectedRows.Count > 0 then
        for I := 0 to SelectedRows.Count - 1 do
        begin
          DS.GotoBookmark(SelectedRows[I]);
          SL.Add(BuildCSVRow(Self));
        end
      else
        SL.Add(BuildCSVRow(Self));
    finally
      DS.GotoBookmark(BM);
      DS.FreeBookmark(BM);
    end;

    SL.SaveToFile(AFileName);
  finally
    DS.EnableControls;
    SL.Free;
  end;
end;

//Builds preview dataset for Paste In Place using original row values and bookmarks
function TDBGridClipboardHelper.BuildPasteInPlacePreview(
  MemTable: TFDMemTable
): Boolean;
var
  ClipText: string;
  Lines: TArray<string>;
  Cells: TArray<string>;
  RowOffset, ColOffset: Integer;
  StartCol: Integer;
  SrcDS: TDataSet;
  AnchorBookmark: TBookmark;
  TargetBookmark: TBookmark;
begin
  Result := False;

  ClipText := GetValidatedClipboardText;

  if not Assigned(DataSource) or not Assigned(DataSource.DataSet) then Exit;

  SrcDS := DataSource.DataSet;
  if not SrcDS.Active then Exit;

  Lines := ClipText.Split([sLineBreak], TStringSplitOptions.ExcludeEmpty);
  if Length(Lines) = 0 then Exit;

  StartCol := Self.Col - Self.FixedCols;

  ValidateRestrictedColumns(StartCol, Lines);
  ValidatePasteDimensions(Lines, StartCol, False);

  MemTable.DisableControls;
  MemTable.Close;
  MemTable.FieldDefs.Clear;

  MemTable.FieldDefs.Assign(SrcDS.FieldDefs);
  MemTable.FieldDefs.Add(PREVIEW_BOOKMARK_FIELD, ftBlob);
  MemTable.CreateDataSet;

  AnchorBookmark := SrcDS.GetBookmark;

  try
    for RowOffset := 0 to High(Lines) do
    begin
      // Move to correct target row based on offset
      SrcDS.GotoBookmark(AnchorBookmark);

      if RowOffset > 0 then
        SrcDS.MoveBy(RowOffset);

      if SrcDS.Eof then Break;

      Cells := Lines[RowOffset].Split([#9]);

      MemTable.Append;

      // Copy entire original row
      for ColOffset := 0 to SrcDS.FieldCount - 1 do
        MemTable.Fields[ColOffset].Value :=
          SrcDS.Fields[ColOffset].Value;

      // Store bookmark of this exact row
      TargetBookmark := SrcDS.GetBookmark;
      try
        MemTable.FieldByName(PREVIEW_BOOKMARK_FIELD).AsBytes := TargetBookmark;
      finally
        SrcDS.FreeBookmark(TargetBookmark);
      end;

      // Overwrite pasted cells
      for ColOffset := 0 to High(Cells) do
      begin
        if (StartCol + ColOffset) >= Columns.Count then Break;
        if Columns[StartCol + ColOffset].Field = nil then Continue;

//        MemTable.FieldByName(
//          Columns[StartCol + ColOffset].Field.FieldName
//        ).AsString := Cells[ColOffset];

        AssignFieldValue(
          MemTable.FieldByName(
            Columns[StartCol + ColOffset].Field.FieldName
          ),
          Cells[ColOffset]
        );
      end;

      MemTable.Post;
    end;

    Result := not MemTable.IsEmpty;
  finally
    if SrcDS.BookmarkValid(AnchorBookmark) then
    SrcDS.GotoBookmark(AnchorBookmark);

    SrcDS.FreeBookmark(AnchorBookmark);
    MemTable.EnableControls;
  end;
end;

//Builds preview dataset for Insert As New Rows excluding key and auto fields
function TDBGridClipboardHelper.BuildInsertPreview(
  MemTable: TFDMemTable
): Boolean;
var
  ClipText: string;
  FirstRowCells: TArray<string>;
  Lines, Cells: TArray<string>;
  RowIdx, ColIdx: Integer;
  DstDS: TDataSet;
  I: Integer;
begin
  Result := False;

  ClipText := GetValidatedClipboardText;

  if not Assigned(DataSource) then Exit;

  DstDS := DataSource.DataSet;
  if not DstDS.Active then Exit;

  Lines := ClipText.Split([sLineBreak], TStringSplitOptions.ExcludeEmpty);
  if Length(Lines) = 0 then Exit;

  if Length(Lines) > 1000 then
  raise Exception.Create(
    'Insert limit exceeded. Maximum 1000 rows allowed per insert.'
  );

  FirstRowCells := Lines[0].Split([#9]);

  //ValidatePasteDimensions(Lines, 0, True);

  MemTable.DisableControls;
  try
    MemTable.Close;
    MemTable.FieldDefs.Clear;

    for I := 0 to DstDS.FieldCount - 1 do
    begin
    // Explicit skip for system fields
      if SameText(DstDS.Fields[I].FieldName, 'INDEX') or
         SameText(DstDS.Fields[I].FieldName, 'REPLICATIONINDEX') then
        Continue;

      if pfInKey in DstDS.Fields[I].ProviderFlags then
        Continue;

      if DstDS.Fields[I].AutoGenerateValue <> arNone then
        Continue;

      MemTable.FieldDefs.Add(
        DstDS.Fields[I].FieldName,
        DstDS.Fields[I].DataType,
        DstDS.Fields[I].Size,
        DstDS.Fields[I].Required
      );

    end;

    //ShowMessage(IntToStr(MemTable.FieldDefs.Count));

    MemTable.CreateDataSet;

    if Length(FirstRowCells) > MemTable.FieldCount then
      raise Exception.Create(
        'Pasted data contains more columns than allowed for insert.'
      );

    for RowIdx := 0 to High(Lines) do
    begin
      Cells := Lines[RowIdx].Split([#9]);

      MemTable.Append;

      for ColIdx := 0 to High(Cells) do
      begin
        if ColIdx >= MemTable.FieldCount then
          Break;

        AssignFieldValue(
          MemTable.Fields[ColIdx],
          Cells[ColIdx]
        );
      end;

      MemTable.Post;
    end;

    Result := not MemTable.IsEmpty;
  finally
    MemTable.EnableControls;
  end;
end;

//Applies confirmed Paste In Place changes to existing records
procedure TDBGridClipboardHelper.ApplyPasteInPlaceFromPreview(
  const SrcPreview: TDataSet;
  const SkipFields: array of string
);
var
  SrcDS, DstDS: TDataSet;
  SrcField, DstField: TField;
  Bmk: TBookmark;
  I: Integer;
begin
  if not Assigned(SrcPreview) then Exit;
  if not Assigned(DataSource) then Exit;

  SrcDS := SrcPreview;
  DstDS := DataSource.DataSet;

  if not SrcDS.Active or not DstDS.Active then Exit;

  SrcDS.First;
  DstDS.DisableControls;
  try
    while not SrcDS.Eof do
    begin
      Bmk := TBookmark(
        SrcDS.FieldByName(PREVIEW_BOOKMARK_FIELD).AsBytes
      );

      if DstDS.BookmarkValid(Bmk) then
      begin
        DstDS.GotoBookmark(Bmk);
        DstDS.Edit;

        for I := 0 to DstDS.FieldCount - 1 do
        begin
          DstField := DstDS.Fields[I];

          if pfInKey in DstField.ProviderFlags then
            Continue;

          if IsSkippedField(DstField.FieldName, SkipFields) then
            Continue;

          SrcField := SrcDS.FindField(DstField.FieldName);
          if not Assigned(SrcField) then
            Continue;

          if VarSameValue(DstField.Value, SrcField.Value) then
            Continue;

          DstField.Value := SrcField.Value;
        end;

        DstDS.Post;
      end;

      SrcDS.Next;
    end;
  finally
    DstDS.EnableControls;
  end;
end;

//Applies confirmed Insert As New Rows operation to dataset
procedure TDBGridClipboardHelper.ApplyInsertFromPreview(
  const SrcPreview: TDataSet;
  const SkipFields: array of string
);
var
  SrcDS, DstDS: TDataSet;
  I: Integer;
  DstField, SrcField: TField;
begin
  if not Assigned(SrcPreview) then Exit;
  if not Assigned(DataSource) then Exit;

  SrcDS := SrcPreview;
  DstDS := DataSource.DataSet;

  if not SrcDS.Active or not DstDS.Active then Exit;

  SrcDS.First;
  DstDS.DisableControls;
  try
    while not SrcDS.Eof do
    begin
      DstDS.Append;

//      for I := 0 to DstDS.FieldCount - 1 do
//      begin
//        DstField := DstDS.Fields[I];
//
//        if pfInKey in DstField.ProviderFlags then
//          Continue;
//
//        if IsSkippedField(DstField.FieldName, SkipFields) then
//          Continue;
//
//        SrcField := SrcDS.FindField(DstField.FieldName);
//        if Assigned(SrcField) then
//          DstField.Value := SrcField.Value;
//      end;
      for I := 0 to SrcDS.FieldCount - 1 do
      begin
        SrcField := SrcDS.Fields[I];

        if IsSkippedField(SrcField.FieldName, SkipFields) then
          Continue;

        DstField := DstDS.FindField(SrcField.FieldName);
        if Assigned(DstField) then
          DstField.Value := SrcField.Value;
      end;

      DstDS.Post;
      SrcDS.Next;
    end;
  finally
    DstDS.EnableControls;
  end;
end;

//Executes full Paste In Place workflow with preview and transaction handling
procedure TDBGridClipboardHelper.ExecutePasteInPlace(
  MemTable: TFDMemTable;
  Connection: TFDConnection;
  const SkipFields: array of string
);
var
  PreviewForm: TfrmPastePreview;
begin
  if not BuildPasteInPlacePreview(MemTable) then
    raise Exception.Create('No valid data to paste.');

  PreviewForm := TfrmPastePreview.Create(nil);
  try
    PreviewForm.SourceDataSet := DataSource.DataSet;

    if PreviewForm.Execute(MemTable) then
    begin
      Connection.StartTransaction;
      try
        ApplyPasteInPlaceFromPreview(
          MemTable,
          SkipFields
        );
        Connection.Commit;
        DataSource.DataSet.Refresh;
      except
        on E: EFDDBEngineException do
        begin
          Connection.Rollback;

          if Assigned(DataSource) and
             Assigned(DataSource.DataSet) and
             DataSource.DataSet.Active and
             (DataSource.DataSet.State in dsEditModes) then
            DataSource.DataSet.Cancel;

          if E.Kind = ekUKViolated then
            MessageDlg(
              'Duplicate value detected. Unique key constraint violated.',
              mtError,
              [mbOK],
              0
            )
          else
            MessageDlg(
              'Database error: ' + E.Message,
              mtError,
              [mbOK],
              0
            );
        end;

        on E: Exception do
        begin
          Connection.Rollback;

          if Assigned(DataSource) and
             Assigned(DataSource.DataSet) and
             DataSource.DataSet.Active and
             (DataSource.DataSet.State in dsEditModes) then
            DataSource.DataSet.Cancel;

          MessageDlg(E.Message, mtError, [mbOK], 0);
        end;
      end;
    end;
  finally
    PreviewForm.Free;
  end;
end;

//Executes full Insert As New Rows workflow with preview and transaction handling
procedure TDBGridClipboardHelper.ExecuteInsertAsNewRows(
  MemTable: TFDMemTable;
  Connection: TFDConnection;
  const SkipFields: array of string
);
var
  PreviewForm: TfrmPastePreview;
begin
  if not BuildInsertPreview(MemTable) then
    raise Exception.Create('No valid data to insert.');

  if MemTable.RecordCount > 1000 then
    raise Exception.Create('Cannot insert more than 1000 rows at once.');

  PreviewForm := TfrmPastePreview.Create(nil);
  try
    PreviewForm.SourceDataSet := DataSource.DataSet;
    if PreviewForm.Execute(MemTable) then
    begin
      Connection.StartTransaction;
      try
        ApplyInsertFromPreview(
          MemTable,
          SkipFields
        );
        Connection.Commit;
        DataSource.DataSet.Refresh;
      except
        on E: EFDDBEngineException do
        begin
          Connection.Rollback;

          if Assigned(DataSource) and
             Assigned(DataSource.DataSet) and
             DataSource.DataSet.Active and
             (DataSource.DataSet.State in dsEditModes) then
            DataSource.DataSet.Cancel;

          if E.Kind = ekUKViolated then
            MessageDlg(
              'Duplicate value detected. Unique key constraint violated.',
              mtError,
              [mbOK],
              0
            )
          else
            MessageDlg(
              'Database error: ' + E.Message,
              mtError,
              [mbOK],
              0
            );
        end;

        on E: Exception do
        begin
          Connection.Rollback;

          if Assigned(DataSource) and
             Assigned(DataSource.DataSet) and
             DataSource.DataSet.Active and
             (DataSource.DataSet.State in dsEditModes) then
            DataSource.DataSet.Cancel;

          MessageDlg(E.Message, mtError, [mbOK], 0);
        end;
      end;
    end
  finally
    PreviewForm.Free;
  end;
end;

//Assigns string value to field with automatic data type conversion
procedure TDBGridClipboardHelper.AssignFieldValue(Field: TField; const Value: string);
begin
  if Value = '' then
  begin
    Field.Clear;
    Exit;
  end;

  case Field.DataType of
    ftString, ftWideString, ftMemo, ftWideMemo:
      Field.AsString := Value;

    ftInteger, ftSmallint, ftLargeint:
      Field.AsInteger := StrToInt(Value);

    ftFloat, ftCurrency, ftBCD, ftFMTBcd:
      Field.AsFloat := StrToFloat(Value);

    ftBoolean:
    begin
      if MatchText(LowerCase(Trim(Value)), ['1', 't', 'true', 'y', 'yes']) then
        Field.AsBoolean := True
      else if MatchText(LowerCase(Trim(Value)), ['0', 'f', 'false', 'n', 'no']) then
        Field.AsBoolean := False
      else
        raise Exception.CreateFmt(
          'Invalid boolean value "%s" for field %s',
          [Value, Field.FieldName]
        );
    end;

    ftDate:
      Field.AsDateTime := StrToDate(Value);

    ftTime:
      Field.AsDateTime := StrToTime(Value);

    ftDateTime, ftTimeStamp:
      Field.AsDateTime := StrToDateTime(Value);
  else
    Field.AsString := Value; // fallback
  end;
end;

//Compares preview cell value with original dataset value
function TDBGridClipboardHelper.IsPreviewCellChanged(
  PreviewDataSet: TDataSet;
  SourceDataSet: TDataSet;
  FieldName: string
): Boolean;
var
  SrcField, PreviewField, SrcBmkField: TField;
  Bmk: TBookmark;
begin
  Result := False;

  if not Assigned(PreviewDataSet) or
     not Assigned(SourceDataSet) then
    Exit;

  // Skip technical fields
  if SameText(FieldName, 'INDEX') or
     SameText(FieldName, 'REPLICATIONINDEX') or
     SameText(FieldName, '__SRC_BMK__') then
    Exit;

  PreviewField := PreviewDataSet.FindField(FieldName);
  if not Assigned(PreviewField) then
    Exit;

  SrcBmkField := PreviewDataSet.FindField('__SRC_BMK__');
  if not Assigned(SrcBmkField) or SrcBmkField.IsNull then
    Exit;

  Bmk := TBookmark(SrcBmkField.AsBytes);

  if not SourceDataSet.BookmarkValid(Bmk) then
    Exit;

  SourceDataSet.GotoBookmark(Bmk);

  SrcField := SourceDataSet.FindField(FieldName);
  if not Assigned(SrcField) then
    Exit;

  Result := not VarSameValue(
    SrcField.Value,
    PreviewField.Value
  );
end;

//Checks whether a field name exists in the skip list
function TDBGridClipboardHelper.IsSkippedField(
  const FieldName: string;
  const SkipFields: array of string
): Boolean;
var
  S: string;
begin
  Result := False;

  for S in SkipFields do
    if SameText(S, FieldName) then
      Exit(True);
end;

//Validates clipboard text and ensures it contains non-empty data
function TDBGridClipboardHelper.GetValidatedClipboardText: string;
begin
  if not Clipboard.HasFormat(CF_UNICODETEXT) then
    raise Exception.Create('Clipboard does not contain valid copied data.');

  Result := Trim(Clipboard.AsText);

  if Result = '' then
    raise Exception.Create('Clipboard is empty. Please copy data first.');
end;

//Validates pasted row/column size against grid structure
procedure TDBGridClipboardHelper.ValidatePasteDimensions(
  const Lines: TArray<string>;
  StartCol: Integer;
  IsInsertMode: Boolean
);
var
  FirstRowCells: TArray<string>;
  ColumnCount: Integer;
begin
  if Length(Lines) = 0 then
    Exit;

  FirstRowCells := Lines[0].Split([#9]);
  ColumnCount := Length(FirstRowCells);

  // Column overflow check
  if (StartCol + ColumnCount) > Columns.Count then
    raise Exception.Create(
      'Pasted data contains more columns than available grid columns.'
    );

  // Row overflow check (only for Paste In Place)
  if not IsInsertMode then
  begin
    if SelectedRows.Count > 1 then
    begin
      if Length(Lines) > SelectedRows.Count then
        raise Exception.Create(
          'Pasted data contains more rows than selected rows.'
        );
    end;
  end;
end;

//Prevents pasting into restricted columns like INDEX or REPLICATIONINDEX
procedure TDBGridClipboardHelper.ValidateRestrictedColumns(
  StartCol: Integer;
  const Lines: TArray<string>
);
var
  Cells: TArray<string>;
  ColOffset: Integer;
  FieldName: string;
begin
  if Length(Lines) = 0 then Exit;

  Cells := Lines[0].Split([#9]);

  for ColOffset := 0 to High(Cells) do
  begin
    if (StartCol + ColOffset) >= Columns.Count then Break;
    if Columns[StartCol + ColOffset].Field = nil then Continue;

    FieldName := UpperCase(
      Columns[StartCol + ColOffset].Field.FieldName
    );

    if (FieldName = 'INDEX') or
       (FieldName = 'REPLICATIONINDEX') then
    begin
      MessageDlg(
        'Pasting into "' + FieldName +
        '" is not allowed.',
        mtError,
        [mbOK],
        0
      );
      Abort; // stops entire paste
    end;
  end;
end;

//function TDBGridClipboardHelper.GetClipboardMatrix: TArray<TArray<string>>;
//var
//  Lines: TArray<string>;
//  I, RowCount: Integer;
//begin
//  Result := nil;
//
//  if not Clipboard.HasFormat(CF_UNICODETEXT) then
//    Exit;
//
//  Lines := Clipboard.AsText.Split([sLineBreak]);
//
//  // Remove trailing empty lines
//  RowCount := Length(Lines);
//  while (RowCount > 0) and (Trim(Lines[RowCount - 1]) = '') do
//    Dec(RowCount);
//
//  if RowCount = 0 then
//    Exit;
//
//  SetLength(Result, RowCount);
//
//  for I := 0 to RowCount - 1 do
//    Result[I] := Lines[I].Split([#9]);
//end;

end.

