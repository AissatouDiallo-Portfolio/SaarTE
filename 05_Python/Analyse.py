# Aissatou Diallo / SaarTE
"""Audit de la flotte sur une copie SQLite en mémoire. Python standard 3.9+."""
import sqlite3
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / '07_Data'

def charger():
    db = sqlite3.connect(':memory:')
    origine = sqlite3.connect((DATA / 'SaarTE.sqlite').as_uri()+'?mode=ro',uri=True)
    origine.backup(db)
    origine.close()
    db.executescript((ROOT / '04_SQL' / 'SaarTE.sql').read_text(encoding='utf-8-sig'))
    assert db.execute('PRAGMA integrity_check').fetchone()==('ok',)
    assert not db.execute('PRAGMA foreign_key_check').fetchall()
    assert not db.execute('SELECT 1 FROM v_mensuel WHERE actifs>ouverts OR km_elec>km OR duos>actifs OR prets+actifs>ouverts').fetchall()
    pairs=db.execute('SELECT trajet_hote,trajet_evite,passagers,places FROM v_covoiturage').fetchall()
    assert len(pairs)==1246 and all(z[2]<=z[3] for z in pairs)
    assert len(set(t for p in pairs for t in p[:2]))==2*len(pairs)
    assert not db.execute('SELECT jour,vehicule FROM v_transferts WHERE vehicule IS NOT NULL GROUP BY 1,2 HAVING COUNT(*)>1').fetchall()
    return db

def bilan(db,base=None,participation=.50):
    if not 0<=participation<=1:raise ValueError('Participation hors limites')
    a=db.execute('''SELECT COUNT(DISTINCT vehicule),SUM(km),SUM(actifs),SUM(ouverts),SUM(km_elec),
            SUM(kg),SUM(pannes) FROM v_mensuel JOIN vehicules USING(vehicule)
            WHERE ? IS NULL OR base=?''',(base,base)).fetchone()
    v,km,act,dispo,elec,co2,pannes=a
    if not v:raise ValueError('Base absente')
    b=db.execute('SELECT COUNT(*),SUM(km),SUM(euros),SUM(kg) FROM v_covoiturage WHERE ? IS NULL OR base=?',(base,base)).fetchone()
    c=db.execute('SELECT COUNT(*),COUNT(vehicule),SUM(CASE WHEN vehicule IS NOT NULL THEN location ELSE 0 END) FROM v_transferts WHERE ? IS NULL OR base=?',(base,base)).fetchone()
    return dict(vehicules=v,km=km,utilisation_pct=round(100*act/dispo,3),electrique_pct=round(100*elec/km,3),
        tonnes=round(co2/1000,3),pannes=pannes,binomes=b[0],km_evitables=b[1]*participation,
        euros_energie=round(b[2]*participation,2),tonnes_evitables=round(b[3]*participation/1000,3),
        demandes=c[0],prets=c[1],loyers_bruts=c[2])

if __name__=='__main__':
    db=charger()
    for base in [None,'Dijon','Lille','Lyon','Nantes','Reims','Tours']:
        print(base or 'Toutes les bases',bilan(db,base))
    for taux in [.25,.5,.75,1]:
        print(taux,bilan(db,participation=taux)['km_evitables'])
    assert bilan(db)['km']==1871008 and bilan(db,'Lyon')['prets']==160
    db.close()
