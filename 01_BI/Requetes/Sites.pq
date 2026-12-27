// Aissatou Diallo / SaarTE
let
    Binaire = Binary.FromText(Text.Combine({"H4sIAAAAAAACA4uuVkpKLE5VslJyyczKz1Oq1YEL+GTm5KSiCFSiKvBLzCtJLUYWCUrNzEURCMkvLQIKxAIAUj8xzmcAAAA="}), BinaryEncoding.Base64),
    Copie = Table.FromRecords(Json.Document(Binary.Decompress(Binaire, Compression.GZip))),
    Donnees = if CheminExcel = null or Text.Trim(CheminExcel) = "" then Copie
        else Excel.Workbook(File.Contents(CheminExcel), null, true){[Item="Sites", Kind="Table"]}[Data],
    Resultat = Table.TransformColumnTypes(Donnees, {{"base", type text}}, "fr-FR"),
    Net = Table.TransformColumns(Resultat, {{"base", each Text.Trim(Text.Clean(_)), type text}}),
    Valide = if Table.RowCount(Net) <> Table.RowCount(Table.Distinct(Net,{"base"})) or List.Contains(Net[base],null) or List.Contains(Net[base],"") then error "Clé absente ou en double." else Net
in
    Valide
