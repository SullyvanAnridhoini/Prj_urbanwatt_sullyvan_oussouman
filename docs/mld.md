# MLD (modèle logique de données)

Dérivé du MCD (`docs/mcd.png`). Les noms de tables et de colonnes sont ceux des CSV.
Notation : **clé primaire** en gras, #clé étrangère.

stations (**id_station**, code_station, nom_station, ville, adresse, date_ouverture)

bornes (**id_borne**, #id_station, code_borne, puissance_kw, connecteur, etat)

clients (**id_client**, prenom, nom, email, ville, date_inscription)

vehicules (**id_vehicule**, #id_client, immatriculation, marque, modele, capacite_batterie_kwh)

sessions_recharge (**id_session**, #id_borne, #id_vehicule, debut_session, fin_session, energie_kwh, cout_eur, statut)

paiements (**id_paiement**, #id_session, date_paiement, montant_eur, mode_paiement, statut)

incidents (**id_incident**, #id_borne, date_signalement, date_resolution, categorie, gravite, statut, description)

techniciens (**id_technicien**, prenom, nom, email)

interventions (**id_intervention**, #id_incident, #id_technicien, date_debut, date_fin, statut, compte_rendu)

## Passage du MCD au MLD

Toutes les associations du MCD sont de type 1,N (ou 1,0..1). Dans ce cas, on met la clé étrangère du côté "N", donc aucune table d'association n'est nécessaire.

| Association | Cardinalités | Traduction en MLD | Justification |
|---|---|---|---|
| stations regroupe bornes | 1,1 – 1,N | bornes.id_station | une borne appartient à une seule station, une station a plusieurs bornes |
| clients possède véhicules | 1,1 – 0,N | vehicules.id_client | un véhicule a un seul propriétaire, un client peut n'avoir aucun véhicule |
| véhicules effectue sessions | 1,1 – 0,N | sessions_recharge.id_vehicule | une session concerne un seul véhicule |
| bornes accueille sessions | 1,1 – 0,N | sessions_recharge.id_borne | une session se fait sur une seule borne |
| sessions est réglée par paiements | 1,1 – 0,1 | paiements.id_session + UNIQUE | un paiement concerne une session, et une session a au plus un paiement (les annulées et interrompues n'en ont pas) |
| bornes subit incidents | 1,1 – 0,N | incidents.id_borne | un incident concerne une seule borne |
| incidents donne lieu à interventions | 1,1 – 0,N | interventions.id_incident | un incident a 0 à N interventions |
| techniciens réalise interventions | 1,1 – 0,N | interventions.id_technicien | une intervention est faite par un technicien |

`interventions` est une entité à part entière (identifiant propre, dates, statut, compte rendu) et pas une simple table d'association, c'est pour ça qu'elle garde sa propre clé primaire.

## Contraintes d'intégrité

**Clés étrangères** : les 8 colonnes # ci-dessus, pour qu'on ne puisse pas avoir une session sans borne, un paiement sans session, etc.

**UNIQUE** : code_station, code_borne, immatriculation, clients.email, techniciens.email (les trois premiers sont demandés par le sujet ; les e-mails sont uniques dans les données, vérifié : 0 doublon), et paiements.id_session (un seul paiement par session).

**NOT NULL** : toutes les clés étrangères et les champs d'identification. Sont autorisés à être NULL : sessions_recharge.fin_session, energie_kwh, cout_eur (une session annulée n'a ni fin, ni énergie, ni coût), incidents.date_resolution (incident ouvert) et interventions.date_fin (intervention en cours).

**CHECK** :
- bornes : puissance_kw > 0 ; etat dans (disponible, maintenance, hors_service) ; connecteur dans (Type2, CCS)
- vehicules : capacite_batterie_kwh > 0
- sessions_recharge : statut dans (terminee, interrompue, annulee) ; energie_kwh >= 0 ; cout_eur >= 0 ; fin_session >= debut_session
- paiements : montant_eur >= 0 ; statut dans (accepte, refuse, en_attente) ; mode_paiement dans (carte, application, abonnement)
- incidents : gravite dans (faible, moyenne, haute) ; statut dans (ouvert, resolu) ; categorie dans (defaut_reseau, surchauffe, erreur_paiement, panne_connecteur) ; date_resolution >= date_signalement ; statut = ouvert si et seulement si date_resolution est NULL
- interventions : statut dans (terminee, en_cours) ; date_fin >= date_debut ; statut = en_cours si et seulement si date_fin est NULL

## Normalisation

- 1FN : toutes les colonnes sont atomiques (pas de liste dans une cellule).
- 2FN : toutes les clés primaires sont simples (un seul identifiant), donc aucun attribut ne peut dépendre d'une partie de la clé.
- 3FN : dans chaque table, chaque attribut dépend uniquement de la clé primaire. Par exemple le nom et la ville d'une station sont dans `stations` et pas recopiés dans `bornes` ou `sessions_recharge`, on les retrouve par jointure.

Un point à signaler : `sessions_recharge.cout_eur` et `paiements.montant_eur` ont les mêmes valeurs dans le jeu de données. On garde les deux, parce que ce sont deux choses différentes : le coût d'une recharge, et l'argent réellement encaissé (un paiement peut être refusé ou en attente). C'est le piège "ne pas confondre recharge, énergie et paiement" du sujet.