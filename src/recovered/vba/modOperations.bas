Attribute VB_Name = "modOperations"
Option Explicit

' NHS Patient Access Intelligence - Phase 2B recovery
' Use synthetic patient identifiers only. Import into the TEST workbook first.
' Public procedures return an identifier on success or False on failure.
' Failures raise descriptive VBA errors; no silent partial success.

Private Function GetTable(ByVal sheetName As String, ByVal tableName As String) As ListObject
    Set GetTable = ThisWorkbook.Worksheets(sheetName).ListObjects(tableName)
End Function

Private Function FieldIndex(ByVal t As ListObject, ByVal fieldName As String) As Long
    FieldIndex = t.ListColumns(fieldName).Index
End Function

Private Function GetRowForInsert(ByVal t As ListObject) As ListRow
    ' The downloaded Phase 2A workbook has a single completely blank placeholder row.
    If Not t.DataBodyRange Is Nothing Then
        If t.ListRows.Count = 1 Then
            If Application.WorksheetFunction.CountA(t.DataBodyRange.Rows(1)) = 0 Then
                Set GetRowForInsert = t.ListRows(1)
                Exit Function
            End If
        End If
    End If
    Set GetRowForInsert = t.ListRows.Add
End Function

Private Function FindRecord(ByVal t As ListObject, ByVal idField As String, ByVal idValue As String) As ListRow
    Dim r As ListRow
    For Each r In t.ListRows
        If StrComp(Trim$(CStr(r.Range.Cells(1, FieldIndex(t, idField)).Value)), _
                   Trim$(idValue), vbTextCompare) = 0 Then
            Set FindRecord = r
            Exit Function
        End If
    Next r
End Function

Private Function NextId(ByVal t As ListObject, ByVal idField As String, ByVal prefix As String) As String
    Dim r As ListRow, s As String, n As Long, highest As Long
    For Each r In t.ListRows
        s = Trim$(CStr(r.Range.Cells(1, FieldIndex(t, idField)).Value))
        If UCase$(Left$(s, Len(prefix))) = UCase$(prefix) Then
            s = Mid$(s, Len(prefix) + 1)
            If Len(s) > 0 And Len(s) <= 9 Then
                If s Like String$(Len(s), "#") Then
                    n = CLng(s)
                    If n > highest Then highest = n
                End If
            End If
        End If
    Next r
    NextId = prefix & Format$(highest + 1, "000000")
End Function

Private Sub RequireText(ByVal value As String, ByVal fieldName As String)
    If Len(Trim$(value)) = 0 Then
        Err.Raise vbObjectError + 2101, "modOperations", fieldName & " is required."
    End If
End Sub

Private Sub RequireSyntheticId(ByVal syntheticPatientID As String)
    RequireText syntheticPatientID, "SyntheticPatientID"
    If Len(syntheticPatientID) > 100 Then
        Err.Raise vbObjectError + 2102, "modOperations", "SyntheticPatientID is too long."
    End If
End Sub

Private Sub RequireDate(ByVal eventDate As Date, ByVal fieldName As String)
    If eventDate < DateSerial(2000, 1, 1) Or eventDate > DateSerial(2100, 12, 31) Then
        Err.Raise vbObjectError + 2103, "modOperations", fieldName & " is outside the permitted range."
    End If
End Sub

Private Sub RequireFound(ByVal r As ListRow, ByVal entityID As String)
    If r Is Nothing Then
        Err.Raise vbObjectError + 2104, "modOperations", "Record not found: " & entityID
    End If
End Sub

Private Sub SetField(ByVal r As ListRow, ByVal t As ListObject, _
                     ByVal fieldName As String, ByVal value As Variant)
    r.Range.Cells(1, FieldIndex(t, fieldName)).Value = value
End Sub

Private Function ReadField(ByVal r As ListRow, ByVal t As ListObject, _
                           ByVal fieldName As String) As String
    ReadField = Trim$(CStr(r.Range.Cells(1, FieldIndex(t, fieldName)).Value))
End Function

Public Function WriteAudit(ByVal actionName As String, ByVal entityType As String, _
                           ByVal entityID As String, ByVal eventOutcome As String, _
                           Optional ByVal details As String = "") As String
    Dim t As ListObject, r As ListRow, auditID As String
    RequireText actionName, "Action"
    RequireText entityType, "EntityType"
    RequireText entityID, "EntityID"
    RequireText eventOutcome, "EventOutcome"

    Set t = GetTable("AuditLog", "tblAuditLog")
    auditID = NextId(t, "AuditID", "AUD-")
    Set r = GetRowForInsert(t)
    SetField r, t, "AuditID", auditID
    SetField r, t, "EventTimestamp", Now
    SetField r, t, "Action", actionName
    SetField r, t, "EntityType", entityType
    SetField r, t, "EntityID", entityID
    SetField r, t, "EventOutcome", eventOutcome
    SetField r, t, "Details", details
    WriteAudit = auditID
End Function

Public Function CreateAppointment(ByVal syntheticPatientID As String, _
                                  ByVal department As String, _
                                  ByVal appointmentDate As Date) As String
    Dim t As ListObject, r As ListRow, newID As String
    RequireSyntheticId syntheticPatientID
    RequireText department, "Department"
    RequireDate appointmentDate, "AppointmentDate"
    Set t = GetTable("Appointments", "tblAppointments")
    newID = NextId(t, "AppointmentID", "APT-")
    Set r = GetRowForInsert(t)
    SetField r, t, "AppointmentID", newID
    SetField r, t, "SyntheticPatientID", Trim$(syntheticPatientID)
    SetField r, t, "Department", Trim$(department)
    SetField r, t, "AppointmentDate", appointmentDate
    SetField r, t, "AppointmentStatus", "Scheduled"
    SetField r, t, "CreatedAt", Now
    SetField r, t, "UpdatedAt", Now
    Call WriteAudit("CREATE", "Appointment", newID, "SUCCESS", "Appointment scheduled")
    CreateAppointment = newID
End Function

Public Function RescheduleAppointment(ByVal appointmentID As String, _
                                      ByVal newAppointmentDate As Date) As Boolean
    Dim t As ListObject, r As ListRow, status As String
    RequireText appointmentID, "AppointmentID"
    RequireDate newAppointmentDate, "AppointmentDate"
    Set t = GetTable("Appointments", "tblAppointments")
    Set r = FindRecord(t, "AppointmentID", appointmentID)
    RequireFound r, appointmentID
    status = UCase$(ReadField(r, t, "AppointmentStatus"))
    If status = "CANCELLED" Then
        Err.Raise vbObjectError + 2105, "modOperations", "Cannot reschedule a cancelled appointment."
    End If
    SetField r, t, "AppointmentDate", newAppointmentDate
    SetField r, t, "AppointmentStatus", "Rescheduled"
    SetField r, t, "UpdatedAt", Now
    Call WriteAudit("RESCHEDULE", "Appointment", appointmentID, "SUCCESS", "Appointment date changed")
    RescheduleAppointment = True
End Function

Public Function CancelAppointment(ByVal appointmentID As String) As Boolean
    Dim t As ListObject, r As ListRow
    RequireText appointmentID, "AppointmentID"
    Set t = GetTable("Appointments", "tblAppointments")
    Set r = FindRecord(t, "AppointmentID", appointmentID)
    RequireFound r, appointmentID
    If UCase$(ReadField(r, t, "AppointmentStatus")) = "CANCELLED" Then
        Err.Raise vbObjectError + 2106, "modOperations", "Appointment already cancelled."
    End If
    SetField r, t, "AppointmentStatus", "Cancelled"
    SetField r, t, "UpdatedAt", Now
    Call WriteAudit("CANCEL", "Appointment", appointmentID, "SUCCESS", "Appointment cancelled")
    CancelAppointment = True
End Function

Public Function CreateComplaint(ByVal syntheticPatientID As String, _
                                ByVal complaintCategory As String, _
                                ByVal complaintDate As Date) As String
    Dim t As ListObject, r As ListRow, newID As String
    RequireSyntheticId syntheticPatientID
    RequireText complaintCategory, "ComplaintCategory"
    RequireDate complaintDate, "ComplaintDate"
    Set t = GetTable("Complaints", "tblComplaints")
    newID = NextId(t, "ComplaintID", "CMP-")
    Set r = GetRowForInsert(t)
    SetField r, t, "ComplaintID", newID
    SetField r, t, "SyntheticPatientID", Trim$(syntheticPatientID)
    SetField r, t, "ComplaintDate", complaintDate
    SetField r, t, "ComplaintCategory", Trim$(complaintCategory)
    SetField r, t, "ComplaintStatus", "Open"
    SetField r, t, "ResolutionDate", Empty
    SetField r, t, "CreatedAt", Now
    SetField r, t, "UpdatedAt", Now
    Call WriteAudit("CREATE", "Complaint", newID, "SUCCESS", "Complaint opened")
    CreateComplaint = newID
End Function

Public Function ResolveComplaint(ByVal complaintID As String, _
                                 ByVal resolutionDate As Date) As Boolean
    Dim t As ListObject, r As ListRow
    RequireText complaintID, "ComplaintID"
    RequireDate resolutionDate, "ResolutionDate"
    Set t = GetTable("Complaints", "tblComplaints")
    Set r = FindRecord(t, "ComplaintID", complaintID)
    RequireFound r, complaintID
    If UCase$(ReadField(r, t, "ComplaintStatus")) = "RESOLVED" Then
        Err.Raise vbObjectError + 2107, "modOperations", "Complaint already resolved."
    End If
    If resolutionDate < CDate(r.Range.Cells(1, FieldIndex(t, "ComplaintDate")).Value) Then
        Err.Raise vbObjectError + 2108, "modOperations", "ResolutionDate precedes ComplaintDate."
    End If
    SetField r, t, "ComplaintStatus", "Resolved"
    SetField r, t, "ResolutionDate", resolutionDate
    SetField r, t, "UpdatedAt", Now
    Call WriteAudit("RESOLVE", "Complaint", complaintID, "SUCCESS", "Complaint resolved")
    ResolveComplaint = True
End Function

Public Function RecordFeedback(ByVal syntheticPatientID As String, _
                               ByVal department As String, _
                               ByVal feedbackRating As Long, _
                               ByVal feedbackComment As String, _
                               ByVal feedbackDate As Date) As String
    Dim t As ListObject, r As ListRow, newID As String
    RequireSyntheticId syntheticPatientID
    RequireText department, "Department"
    RequireDate feedbackDate, "FeedbackDate"
    ' Provisional rating scale for the reconstructed test implementation.
    If feedbackRating < 1 Or feedbackRating > 5 Then
        Err.Raise vbObjectError + 2109, "modOperations", "FeedbackRating must be 1 to 5."
    End If
    Set t = GetTable("Feedback", "tblFeedback")
    newID = NextId(t, "FeedbackID", "FDB-")
    Set r = GetRowForInsert(t)
    SetField r, t, "FeedbackID", newID
    SetField r, t, "SyntheticPatientID", Trim$(syntheticPatientID)
    SetField r, t, "FeedbackDate", feedbackDate
    SetField r, t, "Department", Trim$(department)
    SetField r, t, "FeedbackRating", feedbackRating
    SetField r, t, "FeedbackComment", feedbackComment
    SetField r, t, "CreatedAt", Now
    Call WriteAudit("CREATE", "Feedback", newID, "SUCCESS", "Feedback recorded")
    RecordFeedback = newID
End Function

Public Function PreventDuplicateBatch(ByVal batchID As String) As Boolean
    ' Returns True and registers the batch on first use; False on subsequent uses.
    ' The AuditLog persists batch markers across workbook reopenings.
    Dim t As ListObject, r As ListRow
    RequireText batchID, "BatchID"
    Set t = GetTable("AuditLog", "tblAuditLog")
    For Each r In t.ListRows
        If UCase$(ReadField(r, t, "Action")) = "BATCH_REGISTER" Then
            If StrComp(ReadField(r, t, "EntityID"), batchID, vbTextCompare) = 0 Then
                PreventDuplicateBatch = False
                Exit Function
            End If
        End If
    Next r
    Call WriteAudit("BATCH_REGISTER", "Batch", batchID, "SUCCESS", "Batch registered")
    PreventDuplicateBatch = True
End Function

Public Sub OperationsSmokeTest()
    ' Read-only smoke test; does not insert records.
    Dim tableNames As Variant, sheetNames As Variant, i As Long, t As ListObject
    sheetNames = Array("Appointments", "Complaints", "Feedback", "AuditLog")
    tableNames = Array("tblAppointments", "tblComplaints", "tblFeedback", "tblAuditLog")
    For i = LBound(tableNames) To UBound(tableNames)
        Set t = GetTable(CStr(sheetNames(i)), CStr(tableNames(i)))
        If t.ListColumns.Count = 0 Then Err.Raise vbObjectError + 2110, "modOperations", "Empty table schema."
    Next i
    Debug.Print "OPERATIONS_SMOKE_TEST=PASS"
End Sub
