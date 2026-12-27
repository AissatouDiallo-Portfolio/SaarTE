// Aissatou Diallo / SaarTE
let
    Binaire = Binary.FromText(Text.Combine({"H4sIAAAAAAACA4XSvwrCMBAG8He5uUIu/e8miIOgDrqJQ9UMgdRIWruID9RncOyLWafkkiHjd/DjuOM7v6HVsoMlcMbzBUNIQMmrUErMs23zmLM2dzMnTKA3shVd/09wQvgknuZEb6ZxsJzHeUr4rjFWp3GdEb0aHJ15moc693ZLq/O4LujbXtL5WxHnpc+V5aXH05BX9HI9fXvrq7iviT+Kp9V1VCMj+nBzdiPzeBZy2ri9diqDGOe0cutpvDmeh/7yA3m9PofyAgAA"}), BinaryEncoding.Base64),
    Copie = Table.FromRecords(Json.Document(Binary.Decompress(Binaire, Compression.GZip))),
    Donnees = if CheminExcel = null or Text.Trim(CheminExcel) = "" then Copie
        else Excel.Workbook(File.Contents(CheminExcel), null, true){[Item="Mois", Kind="Table"]}[Data],
    Resultat = Table.TransformColumnTypes(Donnees, {{"mois", type text}, {"libelle", type text}, {"ordre", Int64.Type}, {"trimestre", type text}}, "fr-FR"),
    Controle = if Table.RowCount(Table.Distinct(Resultat,{"mois"})) <> 12 or Table.RowCount(Resultat) <> 12 then error "Douze mois distincts requis." else Resultat,
    Periodes = Table.AddColumn(Controle,"Date", each let debut = Date.FromText([mois] & "-01",[Format="yyyy-MM-dd",Culture="fr-FR"]) in List.Dates(debut,Date.DaysInMonth(debut),#duration(1,0,0,0))),
    Etendu = Table.ExpandListColumn(Periodes,"Date"),
    TypeDate = Table.TransformColumnTypes(Etendu, {{"Date", type date}}),
    Annee = Table.AddColumn(TypeDate,"Année",each Date.Year([Date]),Int64.Type)
in
    Annee
