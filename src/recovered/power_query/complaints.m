let
    Source = Csv.Document(File.Contents(Phase3Root & "\phase3_workspace\approved\complaints.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    Typed = Table.TransformColumnTypes(Headers, {{"id", type text},{"month", type text},{"department", type text},{"status", type text},{"days", Int64.Type}}, "en-GB")
in
    Typed
