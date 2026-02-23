object frmPastePreview: TfrmPastePreview
  Left = 0
  Top = 0
  ClientHeight = 832
  ClientWidth = 1052
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnCreate = FormCreate
  TextHeight = 15
  object lblCurrent: TLabel
    AlignWithMargins = True
    Left = 3
    Top = 3
    Width = 1046
    Height = 15
    Margins.Bottom = 4
    Align = alTop
    Caption = 'Current Data:'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    ExplicitLeft = 0
    ExplicitTop = 0
    ExplicitWidth = 75
  end
  object lblPreview: TLabel
    AlignWithMargins = True
    Left = 3
    Top = 322
    Width = 1046
    Height = 15
    Margins.Bottom = 8
    Align = alTop
    Caption = 'Preview Data:'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    ExplicitLeft = 0
    ExplicitTop = 312
    ExplicitWidth = 78
  end
  object DBGridPreview: TDBGrid
    Left = 0
    Top = 345
    Width = 1052
    Height = 297
    Align = alClient
    TabOrder = 0
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -12
    TitleFont.Name = 'Segoe UI'
    TitleFont.Style = []
  end
  object pnlButtons: TPanel
    Left = 0
    Top = 642
    Width = 1052
    Height = 190
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 1
    ExplicitTop = 625
    ExplicitWidth = 1046
    DesignSize = (
      1052
      190)
    object btnCancel: TButton
      Left = 582
      Top = 61
      Width = 177
      Height = 41
      Anchors = [akTop]
      Caption = 'Cancel'
      ModalResult = 2
      TabOrder = 0
      ExplicitLeft = 578
    end
    object btnConfirm: TButton
      Left = 294
      Top = 61
      Width = 177
      Height = 41
      Anchors = [akTop]
      Caption = 'Confirm'
      ModalResult = 1
      TabOrder = 1
      ExplicitLeft = 292
    end
  end
  object DBGridCurrent: TDBGrid
    Left = 0
    Top = 22
    Width = 1052
    Height = 297
    Margins.Bottom = 8
    Align = alTop
    TabOrder = 2
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -12
    TitleFont.Name = 'Segoe UI'
    TitleFont.Style = []
  end
  object dsPreview: TDataSource
    Left = 88
    Top = 432
  end
  object dsCurrent: TDataSource
    Left = 96
    Top = 72
  end
end
