# Recette métier | SaarTE

Aissatou Diallo / SaarTE

## Résultats indépendants avec Python et SQLite

Le script Analyse.py a reconstruit les vues dans une base en mémoire. L’intégrité, les correspondances, la capacité et l’unicité des affectations ont été contrôlées. Les cellules de Diagnostic.ipynb ont été exécutées dans leur ordre de lecture. Les relevés du classeur ont été rapprochés de huit tables sources embarquées, avant transformation du calendrier en dates journalières.

| Base | Distance en km | Pannes | Demandes | Prêts possibles | Loyers bruts en € |
|---|---:|---:|---:|---:|---:|
| Dijon | 299 276 | 8 | 43 | 39 | 2 265 |
| Lille | 353 579 | 13 | 130 | 119 | 7 022 |
| Lyon | 255 242 | 14 | 167 | 160 | 9 556 |
| Nantes | 273 404 | 10 | 110 | 104 | 6 087 |
| Reims | 317 935 | 8 | 92 | 84 | 4 857 |
| Tours | 371 572 | 4 | 122 | 110 | 6 537 |
| Ensemble | 1 871 008 | 57 | 664 | 614 | 36 324 |

Le comptage porte sur 24 véhicules par base et 144 au total. Au national, 722 005 km sont électriques. Les 1 246 binômes couvrent 93 814 km à 100 %, 46 907 km à 50 % et 23 453,5 km à 25 %.

## Contrôles de maintenance

La reproduction de Maintenance.py a retrouvé le classement livré. Le réseau neuronal relancé isolément retrouve une précision moyenne de 0,137914 sur les événements de 2024. La régression logistique retenue obtient 0,176712 sur cette validation. Pendant le test de 2025, 27 des 57 pannes figurent parmi les 180 contrôles. Le classement de janvier 2026 contient 15 priorités nationales. Les résultats réels de ce mois restent inconnus.

## Résultats des tests techniques

- 132 structures confrontées aux schémas Microsoft, 195 références de champs des visuels rapprochées du modèle, 9 requêtes M analysées. Le passage BIM vers TMDL et retour par TOM conserve 8 tables et 61 mesures.
- Les cinq vues de la démonstration hors ligne ont été parcourues dans Chromium. Le scénario d’adoption et la sélection de Reims ont été testés.
- Le diaporama comporte dix pages de notes et neuf transitions Morph dans le fichier. La vidéo a été décodée en entier.

## Contrôles manuels à terminer

Dans Desktop, utiliser successivement Base_Dijon, Base_Lille, Base_Lyon, Base_Nantes, Base_Reims et Base_Tours. Vérifier les totaux de chaque ligne, puis qu’aucune autre base n’apparaît dans les demandes ou les priorités. Tester le détail depuis un véhicule. Le filtre véhicule porte sur le véhicule libéré pour les partages. Les demandes sont rattachées à la base. La photo de risque de janvier 2026 est volontairement indépendante du calendrier de mobilité 2025.

Pour chaque exécution, essayer les données intégrées puis la source Excel et comparer les résultats de Verification.dax aux valeurs attendues. Vérifier les interactions, le retour, les infobulles et la réinitialisation.

Ces essais locaux incluent l’analyse lexicale du DAX et le contrôle des dépendances. Le moteur DAX, l’actualisation Power Query dans Desktop, les habilitations en session et l’exécution des applications Microsoft Office restent à vérifier. Le rendu LibreOffice et la présence des transitions dans le XML ne valident pas l’animation sous PowerPoint.
