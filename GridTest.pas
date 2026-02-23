unit GridTest;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Data.DB, Vcl.Grids, Vcl.DBGrids,
  Datasnap.DBClient,
  ClipBrd, FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Error,
  FireDAC.UI.Intf, FireDAC.Phys.Intf, FireDAC.Stan.Def, FireDAC.Stan.Pool,
  FireDAC.Stan.Async, FireDAC.Phys, FireDAC.Phys.FB, FireDAC.Phys.FBDef,
  FireDAC.VCLUI.Wait, FireDAC.Stan.Param, FireDAC.DatS, FireDAC.DApt.Intf,
  FireDAC.DApt, FireDAC.Comp.DataSet, FireDAC.Comp.Client, Vcl.Menus;

type
  TForm2 = class(TForm)
    DBGridVehicles: TDBGrid;
    ClientDataSet1: TClientDataSet;
    DataSource1: TDataSource;
    ConWB: TFDConnection;
    QryVehicles: TFDQuery;
    PopupMenuRC: TPopupMenu;
    miCopy: TMenuItem;
    miSaveCSV: TMenuItem;
    SaveDialogCSV: TSaveDialog;
    FDMemTable1: TFDMemTable;
    miPasteInPlace: TMenuItem;
    miInsertAsNewRows: TMenuItem;
    QryVehiclesINDEX: TLargeintField;
    QryVehiclesREPLICATIONINDEX: TWideStringField;
    QryVehiclesPIN: TWideStringField;
    QryVehiclesVEHID: TWideStringField;
    QryVehiclesVEHNUMBERPLATE: TWideStringField;
    QryVehiclesVEHNAME: TWideStringField;
    QryVehiclesREMOTECUSTID: TWideStringField;
    QryVehiclesTARE: TIntegerField;
    QryVehiclesLASTTAREDATE: TDateField;
    QryVehiclesLASTTARETIME: TTimeField;
    QryVehiclesTAREUPDATEDBY: TWideStringField;
    QryVehiclesTARESOURCE: TWideStringField;
    QryVehiclesTRAILER: TBooleanField;
    QryVehiclesLONGTRUCK: TBooleanField;
    QryVehiclesDEFTRAILERID: TWideStringField;
    QryVehiclesCARRIERID: TWideStringField;
    QryVehiclesLASTJOBID: TWideStringField;
    QryVehiclesLASTCUSTID: TWideStringField;
    QryVehiclesFORCECUSTID: TBooleanField;
    QryVehiclesLASTPRODID: TWideStringField;
    QryVehiclesFORCEPRODID: TBooleanField;
    QryVehiclesLASTFOREST: TWideStringField;
    QryVehiclesLASTGANG: TWideStringField;
    QryVehiclesLASTDESTINATION: TWideStringField;
    QryVehiclesLASTSOURCE: TWideStringField;
    QryVehiclesLASTPRODUCTGRADE: TWideStringField;
    QryVehiclesLASTCONTAINER: TWideStringField;
    QryVehiclesLASTECERT: TWideStringField;
    QryVehiclesLASTUNITQTY: TIntegerField;
    QryVehiclesLASTPRODUCTIN: TWideStringField;
    QryVehiclesLASTPRODUCTOUT: TWideStringField;
    QryVehiclesLASTCUSTOMFIELD1: TWideStringField;
    QryVehiclesLASTCUSTOMFIELD2: TWideStringField;
    QryVehiclesLASTCUSTOMFIELD3: TWideStringField;
    QryVehiclesLASTCUSTOMFIELD4: TWideStringField;
    QryVehiclesTRUCKNUMBER: TWideStringField;
    QryVehiclesENABLED: TBooleanField;
    QryVehiclesCASUAL: TBooleanField;
    QryVehiclesALLOWMANUALTARE: TBooleanField;
    QryVehiclesSTOREDTARE: TBooleanField;
    QryVehiclesVERMAS: TBooleanField;
    QryVehiclesFASTWEIGH: TWideStringField;
    QryVehiclesFASTWEIGHCUSTID: TWideStringField;
    QryVehiclesFASTWEIGHPRODID: TWideStringField;
    QryVehiclesFASTWEIGHDEST: TWideStringField;
    QryVehiclesASSIGNEDTOSHIP: TBooleanField;
    QryVehiclesMINWEIGHT: TIntegerField;
    QryVehiclesMAXWEIGHT: TIntegerField;
    QryVehiclesALWAYSOPENDOOR: TBooleanField;
    QryVehiclesCANUSEGANTRYUNTIL: TDateField;
    QryVehiclesGANTRYINDUCTION: TBooleanField;
    QryVehiclesGANTRYINDUCTIONDATE: TDateField;
    QryVehiclesMAXWEIGHTFORTARE: TIntegerField;
    QryVehiclesEXCLUDEFROMTAREUPDATESERVICE: TBooleanField;
    QryVehiclesPHONENUM: TWideStringField;
    QryVehiclesLASTGRADE: TWideStringField;
    QryVehiclesLASTOWNER: TWideStringField;
    QryVehiclesLASTLANDING: TWideStringField;
    QryVehiclesLASTDELPOINT: TWideStringField;
    QryVehiclesLASTDELPOINTPROD: TWideStringField;
    QryVehiclesOSKLAYOUT: TWideStringField;
    QryVehiclesOSKSEARCHRESETTIME: TFloatField;
    QryVehiclesWSXID: TWideStringField;
    QryVehiclesDRIVERID: TLargeintField;
    QryVehiclesALTVEHID: TWideStringField;
    QryVehiclesCUSTOMMSG: TWideStringField;
    QryVehiclesCUSTOMMSGCOUNT: TIntegerField;
    QryVehiclesCREATEDDATETIME: TSQLTimeStampField;
    QryVehiclesALWAYSCHECKTRAILER: TBooleanField;
    QryVehiclesLASTORDERNUM: TWideStringField;
    QryVehiclesDRIVEREMAIL: TWideStringField;
    QryVehiclesTRUCKTYPE: TWideStringField;
    QryVehiclesFORCECOMBINEDWEIGH: TBooleanField;
    QryVehiclesGANTRYCHAINCERT: TBooleanField;
    QryVehiclesGANTRYCHAINCERTEXPIRYDATE: TDateField;
    QryVehiclesNOTRIGGER: TBooleanField;
    QryVehiclesSUPPRESSTAREUPDATEPROMPT: TBooleanField;
    procedure FormCreate(Sender: TObject);
    procedure DBGridVehiclesKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure miCopyClick(Sender: TObject);
    procedure miSaveCSVClick(Sender: TObject);
    procedure miPasteInPlaceClick(Sender: TObject);
    procedure miInsertAsNewRowsClick(Sender: TObject);
    //procedure ApplyPasteInPlaceFromPreview;
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form2: TForm2;

implementation

{$R *.dfm}

uses
  DBGridHelper,
  PastePreviewForm;

//Display Data from Vehicles table
procedure TForm2.FormCreate(Sender: TObject);
begin
  QryVehicles.Open('select * from Vehicles');
end;

procedure TForm2.miCopyClick(Sender: TObject);
begin
  DBGridVehicles.CopyGridSelection;
end;

procedure TForm2.miSaveCSVClick(Sender: TObject);
begin
  DBGridVehicles.SaveSelectedRowsToCSV;
end;

procedure TForm2.DBGridVehiclesKeyDown(
  Sender: TObject;
  var Key: Word;
  Shift: TShiftState
);
begin
  DBGridVehicles.HandleClipboardShortcuts(Key, Shift);
end;

procedure TForm2.miPasteInPlaceClick(Sender: TObject);
begin
  DBGridVehicles.ExecutePasteInPlace(
    FDMemTable1,
    ConWB,
    ['INDEX', 'REPLICATIONINDEX']
  );
end;

procedure TForm2.miInsertAsNewRowsClick(Sender: TObject);
begin
  DBGridVehicles.ExecuteInsertAsNewRows(
    FDMemTable1,
    ConWB,
    ['INDEX', 'REPLICATIONINDEX']
  );
end;

end.

  //FDMemTable
  //Add FieldDefs to it
  //CreateDataSet
  //copy rows affected by paste into FDMemTable
  //show FDMemTable contents in a DBGrid in a preview form
  //on this form the user has the option of confirming or cancelling
  //if user clicks confirm then the new data is used to update the database

  //options for pasting are "Paste in place" and "Insert as new rows"
  //INDEX and ReplicationIndex fields cannot be pasted into as they are generated automatically

  //need to allow for all possible data types (string, date, time, datetime, integer, double, boolean)
