-- URBANWATT - requêtes d'exploitation
-- Paramètres explicites (modifiables) : lancer avec psql, ou changer les valeurs ci-dessous.
\set station_lil 'ST-LIL'
\set station_tou 'ST-TOU'
\set station_lyo 'ST-LYO'
\set vehicule_1  'ESSAI-0001'

-- Q1. Clients ayant fait au moins une session dans ST-LIL, sans doublon, avec nom et prénom.
SELECT DISTINCT c.id_client, c.nom, c.prenom
FROM clients c
JOIN vehicules v          ON v.id_client = c.id_client
JOIN sessions_recharge r  ON r.id_vehicule = v.id_vehicule
JOIN bornes b             ON b.id_borne = r.id_borne
JOIN stations s           ON s.id_station = b.id_station
WHERE s.code_station = :'station_lil'
ORDER BY c.nom, c.prenom;

-- Q2. Bornes de ST-TOU (code, puissance, connecteur, état), triées par puissance décroissante.
SELECT b.code_borne, b.puissance_kw, b.connecteur, b.etat
FROM bornes b
JOIN stations s ON s.id_station = b.id_station
WHERE s.code_station = :'station_tou'
ORDER BY b.puissance_kw DESC, b.code_borne;

-- Q3. Historique des sessions du véhicule ESSAI-0001, de la plus récente à la plus ancienne.
SELECT r.debut_session, r.fin_session, b.code_borne, r.energie_kwh, r.cout_eur, r.statut
FROM sessions_recharge r
JOIN vehicules v ON v.id_vehicule = r.id_vehicule
JOIN bornes b    ON b.id_borne = r.id_borne
WHERE v.immatriculation = :'vehicule_1'
ORDER BY r.debut_session DESC;

-- Q4. Clients n'ayant jamais eu de session annulée ou interrompue (y compris sans aucune recharge).
SELECT c.id_client, c.nom, c.prenom
FROM clients c
WHERE NOT EXISTS (
    SELECT 1
    FROM vehicules v
    JOIN sessions_recharge r ON r.id_vehicule = v.id_vehicule
    WHERE v.id_client = c.id_client
      AND r.statut IN ('annulee', 'interrompue')
)
ORDER BY c.id_client;

-- Q5. Sessions terminées dans ST-LYO, triées par énergie délivrée décroissante.
SELECT r.id_session, b.code_borne, r.debut_session, r.energie_kwh, r.cout_eur
FROM sessions_recharge r
JOIN bornes b   ON b.id_borne = r.id_borne
JOIN stations s ON s.id_station = b.id_station
WHERE s.code_station = :'station_lyo'
  AND r.statut = 'terminee'
ORDER BY r.energie_kwh DESC;
