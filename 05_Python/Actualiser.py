# Aissatou Diallo / SaarTE
"""Reconstruire les tables du classeur à partir des vues SQLite et de scores.csv.
Usage : python Actualiser.py [nouvelle_copie.xlsx]
Le modèle livré couvre les douze mois de 2025. Les changements de prix et
facteurs doivent être effectués dans la table hypotheses de la base de travail.
Le fichier original reste intact. Excel recalcule la synthèse à l’ouverture.
"""
from pathlib import Path
import csv, sqlite3
import openpyxl
import sys
from openpyxl.utils import get_column_letter
from openpyxl.utils.cell import range_boundaries

racine=Path(__file__).resolve().parents[1]
out=racine/'07_Data'
source=racine/'03_Excel'/'SaarTE.xlsx'
scores=Path(__file__).resolve().parent/'resultats'/'scores.csv'
if not scores.is_file():
    scores=out/'scores.csv'
cible=Path(sys.argv[1]) if len(sys.argv)>1 else source.with_name('SaarTE_Actualise.xlsx')
if cible.exists():
    raise FileExistsError("Choisissez un autre nom de sortie pour préserver le fichier existant.")
if not (out/'SaarTE.sqlite').is_file():
    raise FileNotFoundError("SaarTE.sqlite")
conn=sqlite3.connect((out/'SaarTE.sqlite').as_uri()+'?mode=ro', uri=True)
conn.row_factory=sqlite3.Row
def q(sql):
    return [dict(r) for r in conn.execute(sql)]
def hhmm(t):
    return f'{t//60:02d}:{t%60:02d}'
s={}
s['Sites']=q('SELECT DISTINCT base FROM vehicules ORDER BY base')
s['Mois']=[dict(mois=f'2025-{i:02}',libelle=lab,ordre=i,trimestre='T'+str((i+2)//3)) for i,lab in enumerate('Jan Fév Mar Avr Mai Juin Juil Août Sep Oct Nov Déc'.split(),1)]
s['Parc']=q('SELECT * FROM vehicules ORDER BY vehicule')
s['Activite']=q('SELECT vehicule,mois,ouverts,immobilises,actifs,km,km_elec,litres,kwh,energie,kg,reparations,pannes FROM v_mensuel ORDER BY 1,2')
s['Partages']=q("""SELECT jour,substr(jour,1,7) mois,base AS origine,destination,conserve,libere,depart_hote,depart_evite,
retour_hote,retour_evite,passagers,places,km,litres,kwh,round(euros,4) AS euros,round(kg,5) kg,trajet_hote,trajet_evite
FROM v_covoiturage ORDER BY jour,libere""")
for r in s['Partages']:
    for key in ['depart_hote','depart_evite','retour_hote','retour_evite']:r[key]=hhmm(r[key])
s['Demandes']=q("""SELECT id,jour,substr(jour,1,7) mois,base,demandeur,location,COALESCE(vehicule,'Externe') AS proposition,
CASE WHEN vehicule IS NOT NULL THEN 1 ELSE 0 END AS couvert FROM v_transferts ORDER BY id""")
s['Risque']=[]
for r in csv.DictReader(scores.open(encoding='utf-8-sig'),delimiter=';'):
    s['Risque'].append({k:(v if k=='vehicule' else float(v) if k in ['score','vibration','tension'] else int(v)) for k,v in r.items()})
s['Adoption']=[dict(taux=i/100,choix=str(i)+' %') for i in [25,50,75,100]]
s['Hypotheses']=q('SELECT * FROM hypotheses')

conn.close()
book=openpyxl.load_workbook(source)
for name, records in s.items():
    sheet=book[name]
    table=sheet.tables[name]
    first,header,last,old=range_boundaries(table.ref)
    columns=[sheet.cell(header,j).value for j in range(first,last+1)]
    if not records or list(records[0])!=columns:
        raise ValueError(f"Vérifiez le schéma et les données de {name}.")
    for i,row in enumerate(records,header+1):
        for j,key in enumerate(columns,first):
            cell=sheet.cell(i,j)
            if i>old:
                cell._style=sheet.cell(old,j)._style
            cell.value=row[key]
    new=header+len(records)
    if new<old:
        sheet.delete_rows(new+1,old-new)
    table.ref=f"A{header}:{get_column_letter(last)}{new}"
    if table.autoFilter:
        table.autoFilter.ref=table.ref
    for cells in book["Synthèse"].iter_rows():
        for cell in cells:
            if cell.data_type=='f' and name+'!' in cell.value:
                import re
                cell.value=re.sub(r"("+name+r"![A-Z]+6:[A-Z]+)"+str(old)+r"\b",
                                  lambda m:m.group(1)+str(new),cell.value)
    print(f"{name:15} {len(records):6} lignes")
book.calculation.fullCalcOnLoad=True
book.calculation.calcMode="auto"
book.save(cible)
print("Classeur à ouvrir dans Excel", cible)
