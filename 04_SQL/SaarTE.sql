-- Aissatou Diallo / SaarTE
-- SaarTE | SQLite 3.35 ou version ultérieure
-- Les tables sources sont fournies dans SaarTE.sqlite. Ce script
-- reconstruit les vues, sans modifier les données brutes.
PRAGMA foreign_keys = ON;
BEGIN TRANSACTION;
DROP VIEW IF EXISTS v_indicateurs;
DROP VIEW IF EXISTS v_mensuel;
DROP VIEW IF EXISTS v_covoiturage;
DROP VIEW IF EXISTS v_transferts;
DROP VIEW IF EXISTS v_mouvements;

CREATE VIEW v_mouvements AS
SELECT t.*, v.base, v.equipe, v.moteur, v.places,
       t.litres * CASE v.moteur WHEN 'Diesel' THEN p.prix_gazole ELSE p.prix_essence END
         + t.kwh * p.prix_kwh AS euros,
       t.litres * CASE v.moteur WHEN 'Diesel' THEN p.kg_gazole ELSE p.kg_essence END
         + t.kwh * p.kg_kwh AS kg
FROM trajets t
JOIN vehicules v USING (vehicule)
JOIN hypotheses p ON p.annee = CAST(substr(t.jour,1,4) AS INTEGER);

-- Un trajet est un aller-retour. Chaque véhicule effectue au plus une
-- mission par jour. Le binôme doit se choisir mutuellement. Cela évite
-- tout double comptage dans les groupes de trois ou plus.
CREATE VIEW v_covoiturage AS
WITH compatibles AS (
  SELECT a.id AS premier, b.id AS second,
         ABS(a.depart-b.depart) AS ecart_aller, ABS(a.retour-b.retour) AS ecart_retour,
         ROW_NUMBER() OVER (
           PARTITION BY a.id ORDER BY ABS(a.depart-b.depart)+ABS(a.retour-b.retour), b.id
         ) AS preference
  FROM v_mouvements a JOIN v_mouvements b
    ON a.jour=b.jour AND a.base=b.base AND a.destination=b.destination AND a.id<>b.id
  WHERE a.urgent+b.urgent+a.charge+b.charge=0
    AND ABS(a.depart-b.depart)<=15 AND ABS(a.retour-b.retour)<=30
    AND a.personnes+b.personnes<=MAX(a.places,b.places)
), duos AS (
  SELECT x.* FROM compatibles x JOIN compatibles y
    ON x.premier=y.second AND x.second=y.premier
  WHERE x.preference=1 AND y.preference=1 AND x.premier<x.second
), choix AS (
  SELECT d.*, CASE WHEN a.places>=a.personnes+b.personnes
         AND (b.places<a.personnes+b.personnes OR a.kg<=b.kg)
         THEN a.id ELSE b.id END AS hote
  FROM duos d JOIN v_mouvements a ON a.id=d.premier JOIN v_mouvements b ON b.id=d.second
)
SELECT a.jour,a.base,a.destination,a.vehicule AS conserve,b.vehicule AS libere,
       a.id AS trajet_hote,b.id AS trajet_evite, a.depart AS depart_hote,b.depart AS depart_evite,
       a.retour AS retour_hote,b.retour AS retour_evite,a.personnes+b.personnes AS passagers,
       a.places,b.equipe,b.km,b.litres,b.kwh,b.euros,b.kg
FROM choix c JOIN v_mouvements a ON a.id=c.hote
JOIN v_mouvements b ON b.id=CASE WHEN c.hote=c.premier THEN c.second ELSE c.premier END;

-- Demande externe d'une voiture légère. Appariement dans la même base
-- et le même jour, hors atelier, mission, réserve et utilitaire spécialisé.
CREATE VIEW v_transferts AS
WITH libres AS (
 SELECT j.jour,v.base,j.vehicule,
 ROW_NUMBER() OVER(PARTITION BY j.jour,v.base ORDER BY v.moteur='Électrique' DESC,j.vehicule) AS rang
 FROM calendrier j JOIN vehicules v USING(vehicule)
 LEFT JOIN trajets t USING(jour,vehicule)
 WHERE v.equipe='Bureau' AND j.disponible=1 AND j.reserve=0 AND t.id IS NULL
), besoins AS (
 SELECT *, ROW_NUMBER() OVER(PARTITION BY jour,base ORDER BY id) AS rang FROM demandes
)
SELECT b.id,b.jour,b.base,b.equipe AS demandeur,b.location,l.vehicule
FROM besoins b LEFT JOIN libres l USING(jour,base,rang);

-- Uniquement des agrégats au grain véhicule et mois avant les jointures.
CREATE VIEW v_mensuel AS
WITH capacite AS (
 SELECT vehicule,substr(jour,1,7) AS mois,SUM(disponible) AS ouverts,
        SUM(1-disponible) AS immobilises FROM calendrier GROUP BY 1,2
), activite AS (
 SELECT vehicule,substr(jour,1,7) AS mois,COUNT(*) AS actifs,SUM(km) AS km,
 SUM(km_elec) AS km_elec,SUM(litres) AS litres,SUM(kwh) AS kwh,
 SUM(euros) AS energie,SUM(kg) AS kg FROM v_mouvements GROUP BY 1,2
), partage AS (
 SELECT libere AS vehicule,substr(jour,1,7) AS mois,COUNT(*) AS duos,
 SUM(km) AS km_evites,SUM(euros) AS gain,SUM(kg) AS kg_evites,SUM(litres) AS l_evites
 FROM v_covoiturage GROUP BY 1,2
), prets AS (
 SELECT vehicule,substr(jour,1,7) AS mois,COUNT(*) AS prets,SUM(location) AS loyer
 FROM v_transferts WHERE vehicule IS NOT NULL GROUP BY 1,2
)
SELECT c.vehicule,c.mois,c.ouverts,c.immobilises,COALESCE(a.actifs,0) AS actifs,
 COALESCE(a.km,0) AS km,COALESCE(a.km_elec,0) AS km_elec,ROUND(COALESCE(a.litres,0),2) AS litres,
 ROUND(COALESCE(a.kwh,0),2) AS kwh,ROUND(COALESCE(a.energie,0),2) AS energie,
 ROUND(COALESCE(a.kg,0),2) AS kg,r.reparations,r.pannes,COALESCE(s.duos,0) AS duos,
 COALESCE(s.km_evites,0) AS km_evites,ROUND(COALESCE(s.gain,0),2) AS gain,
 ROUND(COALESCE(s.kg_evites,0),2) AS kg_evites,ROUND(COALESCE(s.l_evites,0),2) AS l_evites,
 COALESCE(p.prets,0) AS prets,COALESCE(p.loyer,0) AS loyer
FROM capacite c LEFT JOIN activite a USING(vehicule,mois)
JOIN atelier r USING(vehicule,mois) LEFT JOIN partage s USING(vehicule,mois)
LEFT JOIN prets p USING(vehicule,mois);

CREATE VIEW v_indicateurs AS
SELECT v.equipe,COUNT(DISTINCT m.vehicule) AS parc,SUM(m.km) AS km,
 ROUND(100.0*SUM(m.actifs)/NULLIF(SUM(m.ouverts),0),2) AS utilisation_pct,
 ROUND(100.0*SUM(m.km_elec)/NULLIF(SUM(m.km),0),2) AS electrique_pct,
 ROUND(SUM(m.kg)/1000,2) AS tonnes_co2e,
 ROUND(SUM(m.energie+m.reparations)/NULLIF(SUM(m.km),0),3) AS euros_km,
 SUM(m.duos) AS binomes,SUM(m.prets) AS prets
FROM v_mensuel m JOIN vehicules v USING(vehicule) GROUP BY v.equipe;
COMMIT;

SELECT * FROM v_indicateurs ORDER BY utilisation_pct DESC;
SELECT base, COUNT(*) AS demandes,COUNT(vehicule) AS prets_possibles,
       SUM(CASE WHEN vehicule IS NOT NULL THEN location ELSE 0 END) AS location_brute
FROM v_transferts GROUP BY base;
SELECT base,destination,COUNT(*) AS duos,SUM(km) AS km_evites,
       ROUND(SUM(kg)/1000,2) AS t_co2e FROM v_covoiturage
GROUP BY base,destination ORDER BY km_evites DESC LIMIT 10;
-- Contrôle attendu : zéro anomalie.
SELECT COUNT(*) AS anomalies FROM v_mensuel
WHERE actifs>ouverts OR km_elec>km OR duos>actifs OR prets+actifs>ouverts;
