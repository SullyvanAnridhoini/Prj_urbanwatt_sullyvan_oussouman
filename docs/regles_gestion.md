# Règles de gestion

Reprises du sujet (besoin fonctionnel) et vérifiées sur le jeu de données.

| # | Règle | Appliquée par |
|---|---|---|
| RG1 | Une station a un code unique, une ville et une adresse, et regroupe plusieurs bornes | UNIQUE code_station, FK bornes.id_station |
| RG2 | Une borne appartient à une seule station, a une puissance et un état | FK + NOT NULL bornes.id_station, CHECK puissance_kw et etat |
| RG3 | Un incident est ouvert ou résolu | CHECK incidents.statut + cohérence avec date_resolution |
| RG4 | Un incident peut avoir 0 à N interventions de techniciens | FK interventions.id_incident (sans UNIQUE) |
| RG5 | Un client peut posséder plusieurs véhicules | FK vehicules.id_client |
| RG6 | Un véhicule appartient à un seul client | vehicules.id_client NOT NULL |
| RG7 | Un véhicule peut faire plusieurs sessions sur différentes bornes | FK sessions_recharge.id_vehicule et id_borne |
| RG8 | Une session concerne un seul véhicule et une seule borne | FK NOT NULL sur les deux |
| RG9 | Une session est terminée, interrompue ou annulée | CHECK sessions_recharge.statut |
| RG10 | Une session annulée peut n'avoir ni fin, ni énergie, ni coût | fin_session, energie_kwh, cout_eur NULL possibles |
| RG11 | Un paiement concerne une seule session | paiements.id_session UNIQUE |
| RG12 | Un paiement accepté est un encaissement ; les refusés et en attente sont exclus du chiffre d'affaires | CHECK paiements.statut ; filtre statut = 'accepte' dans les requêtes de CA |
| RG13 | Les identifiants (stations, bornes, immatriculations) sont uniques | UNIQUE code_station, code_borne, immatriculation |
| RG14 | Les liens entre tables sont contrôlés par clés étrangères | les 8 FK du MLD |