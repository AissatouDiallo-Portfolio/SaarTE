# SaarTE | Chemins de filtre

Aissatou Diallo / SaarTE

Les flèches suivent la propagation depuis les tables de référence vers le détail. Une flèche pointillée indique une relation inactive. Les paramètres de scénario peuvent rester sans relation physique.

```mermaid
flowchart LR
  T0["Sites"] --> T2["Parc"]
  T2["Parc"] --> T3["Activite"]
  T1["Mois"] --> T3["Activite"]
  T2["Parc"] --> T6["Risque"]
  T2["Parc"] --> T4["Partages"]
  T1["Mois"] --> T4["Partages"]
  T1["Mois"] --> T5["Demandes"]
  T0["Sites"] --> T5["Demandes"]
```

## Lecture du modèle

Comparer le kilométrage, les jours utilisés et les jours disponibles. Un taux d’utilisation global se calcule sur la somme des jours.

Un prêt correspond à la mise à disposition temporaire d’un véhicule entre équipes. Sur 664 demandes, 614 sont couvertes dans la simulation.

Les trajets communs correspondent à des possibilités de partage. Les économies théoriques dépendent de l’adoption et des contraintes des équipes.

## Habilitations

Les rôles restreignent des périmètres de lecture. Pour tester, ouvrir Modélisation, choisir Afficher comme et activer un seul rôle. Vérifier les totaux, le détail, les exclusions et le comportement après effacement. Les comptes et groupes se gèrent dans le service Power BI si le rapport est publié. Les droits de modification du modèle et les appartenances multiples demandent une vérification distincte.

Le fichier transmis peut être inspecté ou modifié par son destinataire. Les données intégrées à cet exercice sont simulées. Un rôle ne protège pas les copies locales des sources.

## Traçabilité

[Indicateurs et formules](Indicateurs.csv) · [Champs](Champs.csv) · [Relations et clés](Relations.csv) · [Permissions de lecture](Habilitations.csv)

La source de référence est le modèle sémantique du projet PBIP. Les exports Power Query et DAX séparés sont des copies pour lecture. Toute mise à jour impose de versionner les entrées, de rapprocher les agrégats et de rejouer la recette.
