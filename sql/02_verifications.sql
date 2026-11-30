-- URBANWATT - vérifications après import

-- V1. Nombre de lignes par table (attendu : 120, 600, 15000, 18000, 120, 250000, 217300, 5000, 4162)
SELECT 'stations' AS table_name, count(*) AS nb FROM stations UNION ALL
SELECT 'bornes', count(*) FROM bornes UNION ALL
SELECT 'clients', count(*) FROM clients UNION ALL
SELECT 'vehicules', count(*) FROM vehicules UNION ALL
SELECT 'techniciens', count(*) FROM techniciens UNION ALL
SELECT 'sessions_recharge', count(*) FROM sessions_recharge UNION ALL
SELECT 'paiements', count(*) FROM paiements UNION ALL
SELECT 'incidents', count(*) FROM incidents UNION ALL
SELECT 'interventions', count(*) FROM interventions;

-- V2. Références orphelines (attendu : 0 partout)
SELECT 'bornes sans station' AS controle, count(*) AS nb
FROM bornes b LEFT JOIN stations s ON s.id_station = b.id_station WHERE s.id_station IS NULL
UNION ALL
SELECT 'vehicules sans client', count(*)
FROM vehicules v LEFT JOIN clients c ON c.id_client = v.id_client WHERE c.id_client IS NULL
UNION ALL
SELECT 'sessions sans borne', count(*)
FROM sessions_recharge r LEFT JOIN bornes b ON b.id_borne = r.id_borne WHERE b.id_borne IS NULL
UNION ALL
SELECT 'sessions sans vehicule', count(*)
FROM sessions_recharge r LEFT JOIN vehicules v ON v.id_vehicule = r.id_vehicule WHERE v.id_vehicule IS NULL
UNION ALL
SELECT 'paiements sans session', count(*)
FROM paiements p LEFT JOIN sessions_recharge r ON r.id_session = p.id_session WHERE r.id_session IS NULL
UNION ALL
SELECT 'incidents sans borne', count(*)
FROM incidents i LEFT JOIN bornes b ON b.id_borne = i.id_borne WHERE b.id_borne IS NULL
UNION ALL
SELECT 'interventions sans incident', count(*)
FROM interventions n LEFT JOIN incidents i ON i.id_incident = n.id_incident WHERE i.id_incident IS NULL
UNION ALL
SELECT 'interventions sans technicien', count(*)
FROM interventions n LEFT JOIN techniciens t ON t.id_technicien = n.id_technicien WHERE t.id_technicien IS NULL;

-- V3. Présence des trois statuts de session (attendu : annulee, interrompue, terminee)
SELECT statut, count(*) AS nb
FROM sessions_recharge
GROUP BY statut
ORDER BY statut;
