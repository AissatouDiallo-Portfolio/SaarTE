<p><a href="https://aissatoudiallo-portfolio.github.io/Horizon-Group/"><img src="visuels/projets.png" width="129" alt="Mes projets"></a> &nbsp; <a href="https://aissatoudiallo-portfolio.github.io/Horizon-Group/#ST/video"><img src="visuels/lecture.png" width="154" alt="Vidéo Power BI"></a> <a href="09_Note/Synthese.pdf"><img src="visuels/fiche.png" width="147" alt="Synthèse PDF"></a> <a href="#fichiers-et-code"><img src="visuels/sources.png" width="162" alt="Fichiers et code"></a></p>

<img src="visuels/entete.jpg" width="100%" alt="SaarTE · Peut-on limiter les locations de véhicules ?">

<table><tr><td width="43%"><a href="https://aissatoudiallo-portfolio.github.io/Horizon-Group/#ST/video"><img src="visuels/demo.jpg" width="100%" alt="Voir la vidéo Power BI · SaarTE"></a></td><td valign="middle"><strong>En 2025, les véhicules de bureau disponibles à Lyon auraient pu couvrir 160 des 167 demandes de location, soit 9 556 € de loyers bruts.</strong><br><br>Je testerais le prêt entre équipes pendant quatre semaines à Lyon. Je suivrais les retards, les frais de transfert et la disponibilité des véhicules pour les urgences.</td></tr></table>

| Véhicules | Kilomètres parcourus | Kilomètres électriques |
| :--- | :--- | :--- |
| **144** | **1 871 008** | **722 005** |

Aissatou Diallo · Données simulées · [Télécharger la vidéo MP4](https://github.com/AissatouDiallo-Portfolio/SaarTE/raw/refs/heads/main/14_Videos/ST_PowerBI_Aissatou_Diallo.mp4) · [Rapport détaillé](08_Analyse/Analyse.pdf)

## Ma démarche

Je croise les missions, les jours de disponibilité et les demandes sur une même base. Je traite à part le covoiturage en vérifiant les destinations, les horaires, le chargement et les places disponibles. Un test distinct mesure combien de pannes les alertes permettraient de repérer.

**Point de vigilance**

Les prêts supposent que les véhicules libres conviennent aux missions. Il faut mesurer les frais réels avant de réduire le parc.

## Fichiers et code

<a href="https://github.com/AissatouDiallo-Portfolio/SaarTE/archive/refs/heads/main.zip"><img src="visuels/zip.png" width="152" alt="Télécharger le projet complet en ZIP"></a>

Pour consulter les résultats sans logiciel supplémentaire, ouvrez la synthèse ou la vidéo. Pour explorer les mesures dans Power BI Desktop, décompressez le ZIP Power BI dans un dossier court et ouvrez **Aissatou_Diallo_ST.pbip** en conservant les dossiers associés. La vidéo illustre le fonctionnement attendu du rapport. Les contrôles locaux sont détaillés dans la [fiche de validation](17_Tests/Validation.pdf).

| Ressource | Contenu | Accès |
| --- | --- | --- |
| Synthèse | Décision proposée et principaux chiffres | [PDF](09_Note/Synthese.pdf) |
| Analyse détaillée | Hypothèses, résultats et limites | [PDF](08_Analyse/Analyse.pdf) |
| Power BI | Projet PBIP, modèle et fichiers associés | [ZIP](https://github.com/AissatouDiallo-Portfolio/SaarTE/raw/refs/heads/main/01_BI/ST_BI_Aissatou_Diallo.zip) |
| Guide Power BI | Ouverture du rapport et navigation | [PDF](01_BI/Guide/Guide.pdf) |
| Excel | Classeur de pilotage | [XLSX](https://github.com/AissatouDiallo-Portfolio/SaarTE/raw/refs/heads/main/03_Excel/SaarTE.xlsx) |
| SQL | SaarTE.sql | [SQL](04_SQL/SaarTE.sql) |
| Base SQLite | Données et vues à interroger | [SQLite](https://github.com/AissatouDiallo-Portfolio/SaarTE/raw/refs/heads/main/07_Data/SaarTE.sqlite) |
| Mesures DAX | Définition et calcul des indicateurs | [DAX](01_BI/DAX/Mesures.dax) |
| Python | Préparation et analyse | [PY](05_Python/Analyse.py) |
| Notebook | Étapes de calcul et interprétation | [IPYNB](05_Python/Diagnostic.ipynb) |
| Modélisation | Comparaison de modèles et réseau de neurones | [PY](06_DL/Reseau.py) |
| Données | Activite.csv | [CSV](https://github.com/AissatouDiallo-Portfolio/SaarTE/raw/refs/heads/main/07_Data/Activite.csv) |
| Présentation | Support de restitution | [PPTX](https://github.com/AissatouDiallo-Portfolio/SaarTE/raw/refs/heads/main/10_Slides/Comite.pptx) |
| Contrôles | Vérifications effectuées et limites | [PDF](17_Tests/Validation.pdf) |
| Vidéo | Aperçu simulé du rapport Power BI | [MP4](https://github.com/AissatouDiallo-Portfolio/SaarTE/raw/refs/heads/main/14_Videos/ST_PowerBI_Aissatou_Diallo.mp4) |

## Vérifier le résultat

Dans SaarTE.sqlite, exécuter la requête de SaarTE.sql qui regroupe la vue v_transferts par base. À Lyon, 167 demandes se répartissent entre 160 prêts possibles et 7 demandes sans véhicule disponible.

[Requêtes SQL](04_SQL) · [Scripts Python](05_Python) · [Données](07_Data) · [Documentation Power BI](01_BI) · [Tests](17_Tests)

---

© Aissatou Diallo · [Conditions de réutilisation](NOTICE.md) · [Mes projets](https://aissatoudiallo-portfolio.github.io/Horizon-Group/)
