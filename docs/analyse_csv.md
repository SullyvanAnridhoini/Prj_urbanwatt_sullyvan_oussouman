# Analyse des CSV

Les 9 fichiers sont dans data/. Format : séparateur ";", UTF-8, fins de ligne CRLF, décimaux avec un point, dates ISO, cellule vide = valeur manquante.

## Fichiers et en-têtes

| Fichier | Lignes | Colonnes |
|---|---|---|
| stations.csv | 120 | id_station ; code_station ; nom_station ; ville ; adresse ; date_ouverture |
| bornes.csv | 600 | id_borne ; id_station ; code_borne ; puissance_kw ; connecteur ; etat |
| clients.csv | 15 000 | id_client ; prenom ; nom ; email ; ville ; date_inscription |
| vehicules.csv | 18 000 | id_vehicule ; id_client ; immatriculation ; marque ; modele ; capacite_batterie_kwh |
| sessions_recharge.csv | 250 000 | id_session ; id_borne ; id_vehicule ; debut_session ; fin_session ; energie_kwh ; cout_eur ; statut |
| paiements.csv | 217 300 | id_paiement ; id_session ; date_paiement ; montant_eur ; mode_paiement ; statut |
| incidents.csv | 5 000 | id_incident ; id_borne ; date_signalement ; date_resolution ; categorie ; gravite ; statut ; description |
| techniciens.csv | 120 | id_technicien ; prenom ; nom ; email |
| interventions.csv | 4 162 | id_intervention ; id_incident ; id_technicien ; date_debut ; date_fin ; statut ; compte_rendu |

Les volumes correspondent à ceux du sujet.

## Liens potentiels (clés étrangères)

| Colonne | Référence | Remarque |
|---|---|---|
| bornes.id_station | stations.id_station | une borne, une seule station |
| vehicules.id_client | clients.id_client | un client peut avoir plusieurs véhicules |
| sessions_recharge.id_borne | bornes.id_borne | |
| sessions_recharge.id_vehicule | vehicules.id_vehicule | |
| paiements.id_session | sessions_recharge.id_session | un paiement par session, aucun doublon |
| incidents.id_borne | bornes.id_borne | |
| interventions.id_incident | incidents.id_incident | |
| interventions.id_technicien | techniciens.id_technicien | |

Ordre d'import compatible avec les clés : stations, clients, techniciens, bornes, vehicules, sessions_recharge, paiements, incidents, interventions.

Contrôle fait sur les fichiers : aucune valeur orpheline sur ces 8 liens, aucun doublon de clé primaire.

## Valeurs uniques (candidats UNIQUE)

code_station, code_borne, immatriculation, email des clients, email des techniciens : aucun doublon.

## Valeurs possibles repérées

- bornes.etat : disponible, maintenance, hors_service
- bornes.connecteur : Type2, CCS
- sessions_recharge.statut : terminee, interrompue, annulee
- paiements.statut : accepte, refuse, en_attente
- paiements.mode_paiement : carte, application, abonnement
- incidents.statut : ouvert, resolu
- incidents.gravite : faible, moyenne, haute
- incidents.categorie : defaut_reseau, surchauffe, erreur_paiement, panne_connecteur
- interventions.statut : terminee, en_cours

## Valeurs manquantes

- sessions_recharge : fin_session, energie_kwh et cout_eur vides pour les 12 459 sessions annulées (et seulement celles-là)
- incidents.date_resolution : vide pour les 1 036 incidents ouverts
- interventions.date_fin : vide pour les 428 interventions en cours

## À retenir pour la suite

- Il y a 217 300 paiements et 217 300 sessions terminées : les sessions interrompues (20 241) et annulées (12 459) n'ont pas de paiement.
- Seuls les paiements acceptés comptent dans le chiffre d'affaires (200 956 sur 217 300).
- 4 479 clients n'ont aucun véhicule, 1 véhicule n'a aucune session, 838 incidents n'ont aucune intervention (jointures externes à prévoir).
- Chaque incident a au plus une intervention dans ces données, mais le sujet parle de 0 à N : le modèle doit permettre plusieurs.