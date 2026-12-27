// Aissatou Diallo / SaarTE
let
    Binaire = Binary.FromText(Text.Combine({"H4sIAAAAAAACA4uuVipJLK1QsjLQMzLVUUrOyM8EcpSMTBVUlWp1EJJIcqYGaHLmSJLmqBoN9QwQcoYGYJ2xAFv9AiB0AAAA"}), BinaryEncoding.Base64),
    Copie = Table.FromRecords(Json.Document(Binary.Decompress(Binaire, Compression.GZip))),
    Donnees = if CheminExcel = null or Text.Trim(CheminExcel) = "" then Copie
        else Excel.Workbook(File.Contents(CheminExcel), null, true){[Item="Adoption", Kind="Table"]}[Data],
    Resultat = Table.TransformColumnTypes(Donnees, {{"taux", type number}, {"choix", type text}}, "fr-FR")
in
    Resultat
