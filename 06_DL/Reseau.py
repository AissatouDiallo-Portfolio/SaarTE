# Aissatou Diallo / SaarTE
"""Reproduire le test du réseau neuronal sur la validation, avant le test 2025."""
from pathlib import Path
import sqlite3
import numpy as np
from sklearn.preprocessing import StandardScaler
from sklearn.pipeline import make_pipeline
from sklearn.neural_network import MLPClassifier
from sklearn.metrics import average_precision_score
from threadpoolctl import threadpool_limits

source = Path(__file__).resolve().parents[1]/'07_Data'/'SaarTE.sqlite'
with sqlite3.connect(source.as_uri()+'?mode=ro',uri=True) as db:
    rows=db.execute('''SELECT mois,compteur,revision,alertes,vibration,tension,panne_suivante
        FROM capteurs WHERE mois<'2024-12' ORDER BY mois,vehicule''').fetchall()
train=np.array([r[0]<'2023-12' for r in rows])
X=np.array([r[1:-1] for r in rows],dtype=float)
y=np.array([r[-1] for r in rows])
net=make_pipeline(StandardScaler(), MLPClassifier(hidden_layer_sizes=(24,12,6),
        alpha=.02,random_state=13,max_iter=600,tol=.0005))
with threadpool_limits(limits=1):
    net.fit(X[train],y[train])
    score=net.predict_proba(X[~train])[:,1]
print('Précision moyenne du réseau sur les pannes de 2024',average_precision_score(y[~train],score))
print('Référence logistique sur la même période : 0,176712. Voir Maintenance.py pour la sélection.')
