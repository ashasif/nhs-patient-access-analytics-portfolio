Attribute VB_Name = "modApp"
Option Explicit

Public Const APP_NAME As String = "NHS Patient Operations Manager"

Public Function ApplicationSmokeTest() As Boolean
    On Error GoTo Failed

    Dim requiredSheets As Variant
    Dim item As Variant
    Dim ws As Worksheet

    requiredSheets = Array( _
        "Home", "Appointments", "Complaints", _
        "Feedback", "AuditLog", "Config" _
    )

    For Each item In requiredSheets
        Set ws = ThisWorkbook.Worksheets(CStr(item))
        If ws Is Nothing Then GoTo Failed
    Next item

    Debug.Print "APPLICATION_SMOKE_TEST=PASS"
    ApplicationSmokeTest = True
    Exit Function

Failed:
    Debug.Print "APPLICATION_SMOKE_TEST=FAIL"
    ApplicationSmokeTest = False
End Function

Public Sub NHS_ShowWelcome()
    MsgBox APP_NAME & vbCrLf & _
           "Phase 2A workbook is ready.", _
           vbInformation, APP_NAME
End Sub
