object Form2: TForm2
  Left = 0
  Top = 0
  Caption = 'Form2'
  ClientHeight = 441
  ClientWidth = 624
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnCreate = FormCreate
  TextHeight = 15
  object DBGridVehicles: TDBGrid
    Left = 0
    Top = 0
    Width = 624
    Height = 441
    Align = alClient
    DataSource = DataSource1
    Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgConfirmDelete, dgCancelOnExit, dgMultiSelect, dgTitleClick, dgTitleHotTrack]
    PopupMenu = PopupMenuRC
    TabOrder = 0
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -12
    TitleFont.Name = 'Segoe UI'
    TitleFont.Style = []
    OnKeyDown = DBGridVehiclesKeyDown
  end
  object ClientDataSet1: TClientDataSet
    Aggregates = <>
    Params = <>
    Left = 488
    Top = 344
  end
  object DataSource1: TDataSource
    DataSet = QryVehicles
    Left = 368
    Top = 360
  end
  object ConWB: TFDConnection
    Params.Strings = (
      
        'Database=C:\Users\Jason\AppData\Local\Tawhai Technology\Weighbri' +
        'dgeWIS\Data\WBData.fdb'
      'User_Name=SYSDBA'
      'Password=masterkey'
      'DriverID=FB')
    Connected = True
    Left = 40
    Top = 368
  end
  object QryVehicles: TFDQuery
    Connection = ConWB
    SQL.Strings = (
      'SELECT * FROM Vehicles')
    Left = 144
    Top = 376
    object QryVehiclesINDEX: TLargeintField
      FieldName = 'INDEX'
      Origin = '"INDEX"'
      ProviderFlags = [pfInUpdate, pfInWhere, pfInKey]
    end
    object QryVehiclesREPLICATIONINDEX: TWideStringField
      FieldName = 'REPLICATIONINDEX'
      Origin = 'REPLICATIONINDEX'
      Size = 25
    end
    object QryVehiclesPIN: TWideStringField
      FieldName = 'PIN'
      Origin = 'PIN'
      Required = True
      Size = 15
    end
    object QryVehiclesVEHID: TWideStringField
      FieldName = 'VEHID'
      Origin = 'VEHID'
      Required = True
      Size = 15
    end
    object QryVehiclesVEHNUMBERPLATE: TWideStringField
      FieldName = 'VEHNUMBERPLATE'
      Origin = 'VEHNUMBERPLATE'
      Size = 15
    end
    object QryVehiclesVEHNAME: TWideStringField
      FieldName = 'VEHNAME'
      Origin = 'VEHNAME'
      Size = 50
    end
    object QryVehiclesREMOTECUSTID: TWideStringField
      FieldName = 'REMOTECUSTID'
      Origin = 'REMOTECUSTID'
      Size = 50
    end
    object QryVehiclesTARE: TIntegerField
      FieldName = 'TARE'
      Origin = 'TARE'
    end
    object QryVehiclesLASTTAREDATE: TDateField
      FieldName = 'LASTTAREDATE'
      Origin = 'LASTTAREDATE'
    end
    object QryVehiclesLASTTARETIME: TTimeField
      FieldName = 'LASTTARETIME'
      Origin = 'LASTTARETIME'
    end
    object QryVehiclesTAREUPDATEDBY: TWideStringField
      FieldName = 'TAREUPDATEDBY'
      Origin = 'TAREUPDATEDBY'
    end
    object QryVehiclesTARESOURCE: TWideStringField
      FieldName = 'TARESOURCE'
      Origin = 'TARESOURCE'
    end
    object QryVehiclesTRAILER: TBooleanField
      FieldName = 'TRAILER'
      Origin = 'TRAILER'
    end
    object QryVehiclesLONGTRUCK: TBooleanField
      FieldName = 'LONGTRUCK'
      Origin = 'LONGTRUCK'
    end
    object QryVehiclesDEFTRAILERID: TWideStringField
      FieldName = 'DEFTRAILERID'
      Origin = 'DEFTRAILERID'
      Size = 15
    end
    object QryVehiclesCARRIERID: TWideStringField
      FieldName = 'CARRIERID'
      Origin = 'CARRIERID'
      Size = 50
    end
    object QryVehiclesLASTJOBID: TWideStringField
      FieldName = 'LASTJOBID'
      Origin = 'LASTJOBID'
      Size = 15
    end
    object QryVehiclesLASTCUSTID: TWideStringField
      FieldName = 'LASTCUSTID'
      Origin = 'LASTCUSTID'
      Size = 50
    end
    object QryVehiclesFORCECUSTID: TBooleanField
      FieldName = 'FORCECUSTID'
      Origin = 'FORCECUSTID'
    end
    object QryVehiclesLASTPRODID: TWideStringField
      FieldName = 'LASTPRODID'
      Origin = 'LASTPRODID'
      Size = 50
    end
    object QryVehiclesFORCEPRODID: TBooleanField
      FieldName = 'FORCEPRODID'
      Origin = 'FORCEPRODID'
    end
    object QryVehiclesLASTFOREST: TWideStringField
      FieldName = 'LASTFOREST'
      Origin = 'LASTFOREST'
      Size = 50
    end
    object QryVehiclesLASTGANG: TWideStringField
      FieldName = 'LASTGANG'
      Origin = 'LASTGANG'
      Size = 15
    end
    object QryVehiclesLASTDESTINATION: TWideStringField
      FieldName = 'LASTDESTINATION'
      Origin = 'LASTDESTINATION'
      Size = 50
    end
    object QryVehiclesLASTSOURCE: TWideStringField
      FieldName = 'LASTSOURCE'
      Origin = 'LASTSOURCE'
      Size = 50
    end
    object QryVehiclesLASTPRODUCTGRADE: TWideStringField
      FieldName = 'LASTPRODUCTGRADE'
      Origin = 'LASTPRODUCTGRADE'
      Size = 15
    end
    object QryVehiclesLASTCONTAINER: TWideStringField
      FieldName = 'LASTCONTAINER'
      Origin = 'LASTCONTAINER'
      Size = 15
    end
    object QryVehiclesLASTECERT: TWideStringField
      FieldName = 'LASTECERT'
      Origin = 'LASTECERT'
      Size = 15
    end
    object QryVehiclesLASTUNITQTY: TIntegerField
      FieldName = 'LASTUNITQTY'
      Origin = 'LASTUNITQTY'
    end
    object QryVehiclesLASTPRODUCTIN: TWideStringField
      FieldName = 'LASTPRODUCTIN'
      Origin = 'LASTPRODUCTIN'
      Size = 15
    end
    object QryVehiclesLASTPRODUCTOUT: TWideStringField
      FieldName = 'LASTPRODUCTOUT'
      Origin = 'LASTPRODUCTOUT'
      Size = 15
    end
    object QryVehiclesLASTCUSTOMFIELD1: TWideStringField
      FieldName = 'LASTCUSTOMFIELD1'
      Origin = 'LASTCUSTOMFIELD1'
      Size = 50
    end
    object QryVehiclesLASTCUSTOMFIELD2: TWideStringField
      FieldName = 'LASTCUSTOMFIELD2'
      Origin = 'LASTCUSTOMFIELD2'
      Size = 50
    end
    object QryVehiclesLASTCUSTOMFIELD3: TWideStringField
      FieldName = 'LASTCUSTOMFIELD3'
      Origin = 'LASTCUSTOMFIELD3'
      Size = 50
    end
    object QryVehiclesLASTCUSTOMFIELD4: TWideStringField
      FieldName = 'LASTCUSTOMFIELD4'
      Origin = 'LASTCUSTOMFIELD4'
      Size = 50
    end
    object QryVehiclesTRUCKNUMBER: TWideStringField
      FieldName = 'TRUCKNUMBER'
      Origin = 'TRUCKNUMBER'
      Size = 15
    end
    object QryVehiclesENABLED: TBooleanField
      FieldName = 'ENABLED'
      Origin = 'ENABLED'
    end
    object QryVehiclesCASUAL: TBooleanField
      FieldName = 'CASUAL'
      Origin = 'CASUAL'
    end
    object QryVehiclesALLOWMANUALTARE: TBooleanField
      FieldName = 'ALLOWMANUALTARE'
      Origin = 'ALLOWMANUALTARE'
    end
    object QryVehiclesSTOREDTARE: TBooleanField
      FieldName = 'STOREDTARE'
      Origin = 'STOREDTARE'
    end
    object QryVehiclesVERMAS: TBooleanField
      FieldName = 'VERMAS'
      Origin = 'VERMAS'
    end
    object QryVehiclesFASTWEIGH: TWideStringField
      FieldName = 'FASTWEIGH'
      Origin = 'FASTWEIGH'
    end
    object QryVehiclesFASTWEIGHCUSTID: TWideStringField
      FieldName = 'FASTWEIGHCUSTID'
      Origin = 'FASTWEIGHCUSTID'
      Size = 50
    end
    object QryVehiclesFASTWEIGHPRODID: TWideStringField
      FieldName = 'FASTWEIGHPRODID'
      Origin = 'FASTWEIGHPRODID'
      Size = 50
    end
    object QryVehiclesFASTWEIGHDEST: TWideStringField
      FieldName = 'FASTWEIGHDEST'
      Origin = 'FASTWEIGHDEST'
      Size = 50
    end
    object QryVehiclesASSIGNEDTOSHIP: TBooleanField
      FieldName = 'ASSIGNEDTOSHIP'
      Origin = 'ASSIGNEDTOSHIP'
    end
    object QryVehiclesMINWEIGHT: TIntegerField
      FieldName = 'MINWEIGHT'
      Origin = 'MINWEIGHT'
    end
    object QryVehiclesMAXWEIGHT: TIntegerField
      FieldName = 'MAXWEIGHT'
      Origin = 'MAXWEIGHT'
    end
    object QryVehiclesALWAYSOPENDOOR: TBooleanField
      FieldName = 'ALWAYSOPENDOOR'
      Origin = 'ALWAYSOPENDOOR'
    end
    object QryVehiclesCANUSEGANTRYUNTIL: TDateField
      FieldName = 'CANUSEGANTRYUNTIL'
      Origin = 'CANUSEGANTRYUNTIL'
    end
    object QryVehiclesGANTRYINDUCTION: TBooleanField
      FieldName = 'GANTRYINDUCTION'
      Origin = 'GANTRYINDUCTION'
    end
    object QryVehiclesGANTRYINDUCTIONDATE: TDateField
      FieldName = 'GANTRYINDUCTIONDATE'
      Origin = 'GANTRYINDUCTIONDATE'
    end
    object QryVehiclesMAXWEIGHTFORTARE: TIntegerField
      FieldName = 'MAXWEIGHTFORTARE'
      Origin = 'MAXWEIGHTFORTARE'
    end
    object QryVehiclesEXCLUDEFROMTAREUPDATESERVICE: TBooleanField
      FieldName = 'EXCLUDEFROMTAREUPDATESERVICE'
      Origin = 'EXCLUDEFROMTAREUPDATESERVICE'
    end
    object QryVehiclesPHONENUM: TWideStringField
      FieldName = 'PHONENUM'
      Origin = 'PHONENUM'
    end
    object QryVehiclesLASTGRADE: TWideStringField
      FieldName = 'LASTGRADE'
      Origin = 'LASTGRADE'
      Size = 50
    end
    object QryVehiclesLASTOWNER: TWideStringField
      FieldName = 'LASTOWNER'
      Origin = 'LASTOWNER'
      Size = 50
    end
    object QryVehiclesLASTLANDING: TWideStringField
      FieldName = 'LASTLANDING'
      Origin = 'LASTLANDING'
      Size = 50
    end
    object QryVehiclesLASTDELPOINT: TWideStringField
      FieldName = 'LASTDELPOINT'
      Origin = 'LASTDELPOINT'
      Size = 50
    end
    object QryVehiclesLASTDELPOINTPROD: TWideStringField
      FieldName = 'LASTDELPOINTPROD'
      Origin = 'LASTDELPOINTPROD'
      Size = 50
    end
    object QryVehiclesOSKLAYOUT: TWideStringField
      FieldName = 'OSKLAYOUT'
      Origin = 'OSKLAYOUT'
      Size = 10
    end
    object QryVehiclesOSKSEARCHRESETTIME: TFloatField
      FieldName = 'OSKSEARCHRESETTIME'
      Origin = 'OSKSEARCHRESETTIME'
    end
    object QryVehiclesWSXID: TWideStringField
      FieldName = 'WSXID'
      Origin = 'WSXID'
      Size = 15
    end
    object QryVehiclesDRIVERID: TLargeintField
      FieldName = 'DRIVERID'
      Origin = 'DRIVERID'
    end
    object QryVehiclesALTVEHID: TWideStringField
      FieldName = 'ALTVEHID'
      Origin = 'ALTVEHID'
      Size = 15
    end
    object QryVehiclesCUSTOMMSG: TWideStringField
      FieldName = 'CUSTOMMSG'
      Origin = 'CUSTOMMSG'
      Size = 100
    end
    object QryVehiclesCUSTOMMSGCOUNT: TIntegerField
      FieldName = 'CUSTOMMSGCOUNT'
      Origin = 'CUSTOMMSGCOUNT'
    end
    object QryVehiclesCREATEDDATETIME: TSQLTimeStampField
      FieldName = 'CREATEDDATETIME'
      Origin = 'CREATEDDATETIME'
    end
    object QryVehiclesALWAYSCHECKTRAILER: TBooleanField
      FieldName = 'ALWAYSCHECKTRAILER'
      Origin = 'ALWAYSCHECKTRAILER'
    end
    object QryVehiclesLASTORDERNUM: TWideStringField
      FieldName = 'LASTORDERNUM'
      Origin = 'LASTORDERNUM'
      Size = 15
    end
    object QryVehiclesDRIVEREMAIL: TWideStringField
      FieldName = 'DRIVEREMAIL'
      Origin = 'DRIVEREMAIL'
      Size = 250
    end
    object QryVehiclesTRUCKTYPE: TWideStringField
      FieldName = 'TRUCKTYPE'
      Origin = 'TRUCKTYPE'
      Size = 15
    end
    object QryVehiclesFORCECOMBINEDWEIGH: TBooleanField
      FieldName = 'FORCECOMBINEDWEIGH'
      Origin = 'FORCECOMBINEDWEIGH'
    end
    object QryVehiclesGANTRYCHAINCERT: TBooleanField
      FieldName = 'GANTRYCHAINCERT'
      Origin = 'GANTRYCHAINCERT'
    end
    object QryVehiclesGANTRYCHAINCERTEXPIRYDATE: TDateField
      FieldName = 'GANTRYCHAINCERTEXPIRYDATE'
      Origin = 'GANTRYCHAINCERTEXPIRYDATE'
    end
    object QryVehiclesNOTRIGGER: TBooleanField
      FieldName = 'NOTRIGGER'
      Origin = 'NOTRIGGER'
    end
    object QryVehiclesSUPPRESSTAREUPDATEPROMPT: TBooleanField
      FieldName = 'SUPPRESSTAREUPDATEPROMPT'
      Origin = 'SUPPRESSTAREUPDATEPROMPT'
    end
  end
  object PopupMenuRC: TPopupMenu
    Left = 248
    Top = 376
    object miCopy: TMenuItem
      Caption = 'Copy'
      OnClick = miCopyClick
    end
    object miSaveCSV: TMenuItem
      Caption = 'Save to CSV'
      OnClick = miSaveCSVClick
    end
    object miPasteInPlace: TMenuItem
      Caption = 'Paste In Place'
      OnClick = miPasteInPlaceClick
    end
    object miInsertAsNewRows: TMenuItem
      Caption = 'Insert as New Rows'
      OnClick = miInsertAsNewRowsClick
    end
  end
  object SaveDialogCSV: TSaveDialog
    Left = 296
    Top = 352
  end
  object FDMemTable1: TFDMemTable
    FetchOptions.AssignedValues = [evMode]
    FetchOptions.Mode = fmAll
    ResourceOptions.AssignedValues = [rvSilentMode]
    ResourceOptions.SilentMode = True
    UpdateOptions.AssignedValues = [uvCheckRequired, uvAutoCommitUpdates]
    UpdateOptions.CheckRequired = False
    UpdateOptions.AutoCommitUpdates = True
    Left = 152
    Top = 56
  end
end
