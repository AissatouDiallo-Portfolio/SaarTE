# Aissatou Diallo / SaarTE
"""SaarTE : classement de contrôle en fin de mois, données simulées.
Exécution : python Maintenance.py [SaarTE.sqlite]
Dépendances : Python 3.11+, numpy, scikit-learn 1.8.0, threadpoolctl.
Écrit les estimations dans resultats/ à côté du script.
"""
import csv
import json
import sqlite3
import sys
from pathlib import Path
import numpy as np
from sklearn.ensemble import RandomForestClassifier
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import average_precision_score, roc_auc_score
from sklearn.neural_network import MLPClassifier
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from threadpoolctl import threadpool_limits


def main(path, sortie=None):
    sortie = sortie or Path(__file__).resolve().parent/'resultats'
    sortie.mkdir(exist_ok=True, parents=True)
    with sqlite3.connect(path.as_uri() + "?mode=ro", uri=True) as db:
        rows = db.execute("""
            SELECT mois, vehicule, compteur, revision, alertes, vibration, tension,
                   panne_suivante
            FROM capteurs ORDER BY mois, vehicule
        """).fetchall()
    periods = np.array([r[0] for r in rows])
    features = np.array([r[2:-1] for r in rows], dtype=float)
    target = np.array([r[-1] if r[-1] is not None else -1 for r in rows])
    train = periods < '2023-12'
    valid = (periods >= '2023-12') & (periods < '2024-12')
    test = (periods >= '2024-12') & (periods < '2025-12')
    future = periods == '2025-12'
    assert np.all(target[future] == -1) and np.all(target[~future] >= 0)
    models = {
        'Régression logistique': make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000)),
        'Forêt aléatoire': RandomForestClassifier(n_estimators=280, min_samples_leaf=14, random_state=28),
        'Réseau neuronal': make_pipeline(StandardScaler(), MLPClassifier(
            hidden_layer_sizes=(24, 12, 6), alpha=0.02, random_state=13, max_iter=600, tol=0.0005))
    }
    val = {}
    for name, model in models.items():
        model.fit(features[train], target[train])
        val[name] = float(average_precision_score(target[valid], model.predict_proba(features[valid])[:, 1]))
    # Sélection sur les seules pannes 2024, puis gel du modèle avant le test 2025.
    best = max(val, key=val.get)
    model = models[best].fit(features[train | valid], target[train | valid])
    pred = model.predict_proba(features)[:, 1]
    hits = 0
    controls = 0
    for period in sorted(set(periods[test])):
        ids = np.flatnonzero(periods == period)
        selected = ids[np.argsort(-pred[ids], kind='stable')[:15]]
        hits += int(target[selected].sum())
        controls += len(selected)
    summary = dict(validation_ap=val, selection=best, test_ap=float(average_precision_score(
        target[test], pred[test])), roc_auc=float(roc_auc_score(target[test], pred[test])),
        n=int(test.sum()), positives=int(target[test].sum()), controles=controls, reperes=hits,
        precision=hits/controls, rappel=hits/int(target[test].sum()), reference=float(target[test].mean()))
    ids = np.flatnonzero(future)
    with (sortie/'scores.csv').open('w', encoding='utf-8-sig', newline='') as f:
        writer = csv.writer(f, delimiter=';')
        writer.writerow(['vehicule','rang','score','alertes','vibration','tension','revision','compteur','priorite'])
        for rank, idx in enumerate(ids[np.argsort(-pred[ids], kind='stable')], 1):
            _, vehicle, odometer, since, warnings, vib, voltage, _ = rows[idx]
            writer.writerow([vehicle, rank, round(pred[idx], 6), warnings, vib, voltage,
                             since, odometer, int(rank <= 15)])
    encoded = json.dumps(summary, ensure_ascii=False, indent=2)
    (sortie/'evaluation.json').write_text(encoded, encoding='utf-8')
    print(encoded)


if __name__ == '__main__':
    source = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1]/'07_Data'/'SaarTE.sqlite'
    with threadpool_limits(limits=1):
        main(source.resolve())
