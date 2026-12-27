// Aissatou Diallo / SaarTE
let
    Binaire = Binary.FromText(Text.Combine({"H4sIAAAAAAACA8Xaz27TQBAG8HfxOUg7+397RBXiABwg4oI4uGHVLkrj1omRKsQD8Fy8GM7NKMXqZNZfjrEU/fRNZmdHkb/8bH7ku7IZtrm5aj6tXylFzaq5affHz+/Kdny+avLjUB6OD963ZXfIu3a3OT6+7w556MfH1yXv83Z88rBtN3nfXJlVs2kP+bbry/Frb7qhv+12za/VKaexnMFyls/9+b3Nm0NfHod8nukuYHpsWQOfe/t005dv03juX+9zVw5Dn5/1YoV4DC5h45Ga8da570eymkU8S1BG0jjK8KjnzxvDs7hoDhzN46IFYN9HcBnnZsjr8UvtUJPTCssRltNYzmA5i+WmA+Wp2y27KmgP1QJbk65eOkIDJqRmFLychtik5FowWl5PhmYq1ZNB2v+TdW9z42CSZ0mi/giwUBEXKrEoaQtahaqhJVgNrYaFmhkap9uBKJPlSOK2cFDNczTJzxVQUITWbzIzPrTjTbVfdvVwCuzRGZ502XEaHNKAPQv2XA3v5YfC+WpNw0DDJdA4h1a+W11iYtJ0XjFBQc94AloaaBlgh3iLxBwS80hsdpTUXS595FniM52wXlBgj3C/XdDgbJNZcl2+Q/54CpZvClaV4C4Q0WMjBiwXsVzic5IzGBXYowrlZHB6hqu7qUTDo0RVtDxLOjmjA2bzQCuA6xiB2RI2W1Jgb26S1F8ekmZxkl8uGWwyi+UcrpAeR00myXq83hf+SypFLJeQHCmF5QjLaSxn+JzwjNP0BdmzIzI4d4GIfsasf92RCjxPUs7IowRzk1TCWaRgJSTCdgdpXDSDoyywOeZmSNVdgcizKHFvBFyyiE2WoJxWWG4yQz7mcr/wnjB9GxbBGSxnsZzDch7LBT4nPg2Rb0pG2fSV2LNL+nJu+k7sCVf5qjMEtDTQMkDL8ixp+xsHzObB2QIwW+RZkiM9N0HqrwtWYTnCchrLGRYn6UhrF0z29S/DdXd7Cj4AAA=="}), BinaryEncoding.Base64),
    Copie = Table.FromRecords(Json.Document(Binary.Decompress(Binaire, Compression.GZip))),
    Donnees = if CheminExcel = null or Text.Trim(CheminExcel) = "" then Copie
        else Excel.Workbook(File.Contents(CheminExcel), null, true){[Item="Parc", Kind="Table"]}[Data],
    Resultat = Table.TransformColumnTypes(Donnees, {{"vehicule", type text}, {"base", type text}, {"equipe", type text}, {"moteur", type text}, {"places", Int64.Type}, {"categorie", type text}}, "fr-FR"),
    Net = Table.TransformColumns(Resultat, {{"vehicule", each Text.Trim(Text.Clean(_)), type text}}),
    Valide = if Table.RowCount(Net) <> Table.RowCount(Table.Distinct(Net,{"vehicule"})) or List.Contains(Net[vehicule],null) or List.Contains(Net[vehicule],"") then error "Clé absente ou en double." else Net
in
    Valide
