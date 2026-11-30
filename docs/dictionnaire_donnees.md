# Dictionnaire de données

Types SQL réellement utilisés dans `sql/01_schema.sql` (PostgreSQL). PK = clé primaire, FK = clé étrangère.

## stations
| Champ | Type | Contraintes | Signification |
|---|---|---|---|
| id_station | INTEGER | PK | Identifiant technique de la station |
| code_station | VARCHAR(20) | UNIQUE, NOT NULL | Code métier unique (ex. ST-LIL) |
| nom_station | VARCHAR(100) | NOT NULL | Nom de la station |
| ville | VARCHAR(80) | NOT NULL | Ville où se trouve la station |
| adresse | VARCHAR(150) | NOT NULL | Adresse postale |
| date_ouverture | DATE | NULL possible | Date de mise en service |

## bornes
| Champ | Type | Contraintes | Signification |
|---|---|---|---|
| id_borne | INTEGER | PK | Identifiant technique de la borne |
| id_station | INTEGER | FK → stations, NOT NULL | Station qui regroupe la borne |
| code_borne | VARCHAR(20) | UNIQUE, NOT NULL | Code métier unique (ex. BR-LIL-01) |
| puissance_kw | NUMERIC(6,1) | NOT NULL, CHECK > 0 | Puissance de la borne en kW |
| connecteur | VARCHAR(20) | NOT NULL, CHECK (Type2, CCS) | Type de connecteur |
| etat | VARCHAR(20) | NOT NULL, CHECK (disponible, maintenance, hors_service) | État actuel de la borne |

## clients
| Champ | Type | Contraintes | Signification |
|---|---|---|---|
| id_client | INTEGER | PK | Identifiant du client |
| prenom | VARCHAR(80) | NOT NULL | Prénom |
| nom | VARCHAR(80) | NOT NULL | Nom |
| email | VARCHAR(150) | UNIQUE, NOT NULL | Adresse e-mail (fictive) |
| ville | VARCHAR(80) | NULL possible | Ville du client |
| date_inscription | DATE | NULL possible | Date d'inscription |

## vehicules
| Champ | Type | Contraintes | Signification |
|---|---|---|---|
| id_vehicule | INTEGER | PK | Identifiant du véhicule |
| id_client | INTEGER | FK → clients, NOT NULL | Propriétaire du véhicule |
| immatriculation | VARCHAR(20) | UNIQUE, NOT NULL | Immatriculation (ex. ESSAI-0001) |
| marque | VARCHAR(50) | NULL possible | Marque |
| modele | VARCHAR(50) | NULL possible | Modèle |
| capacite_batterie_kwh | NUMERIC(6,1) | NULL possible, CHECK > 0 | Capacité de la batterie en kWh |

## sessions_recharge
| Champ | Type | Contraintes | Signification |
|---|---|---|---|
| id_session | INTEGER | PK | Identifiant de la session |
| id_borne | INTEGER | FK → bornes, NOT NULL | Borne utilisée |
| id_vehicule | INTEGER | FK → vehicules, NOT NULL | Véhicule rechargé |
| debut_session | TIMESTAMP | NOT NULL | Date et heure de début |
| fin_session | TIMESTAMP | NULL possible, CHECK >= debut_session | Date et heure de fin (vide si annulée) |
| energie_kwh | NUMERIC(8,2) | NULL possible, CHECK >= 0 | Énergie délivrée en kWh (vide si annulée) |
| cout_eur | NUMERIC(8,2) | NULL possible, CHECK >= 0 | Coût de la recharge en euros (vide si annulée) |
| statut | VARCHAR(20) | NOT NULL, CHECK (terminee, interrompue, annulee) | Statut de la session |

## paiements
| Champ | Type | Contraintes | Signification |
|---|---|---|---|
| id_paiement | INTEGER | PK | Identifiant du paiement |
| id_session | INTEGER | FK → sessions_recharge, UNIQUE, NOT NULL | Session payée (un seul paiement par session) |
| date_paiement | TIMESTAMP | NOT NULL | Date et heure du paiement |
| montant_eur | NUMERIC(8,2) | NOT NULL, CHECK >= 0 | Montant en euros |
| mode_paiement | VARCHAR(20) | NOT NULL, CHECK (carte, application, abonnement) | Moyen de paiement |
| statut | VARCHAR(20) | NOT NULL, CHECK (accepte, refuse, en_attente) | Seuls les paiements acceptés comptent dans le chiffre d'affaires |

## incidents
| Champ | Type | Contraintes | Signification |
|---|---|---|---|
| id_incident | INTEGER | PK | Identifiant de l'incident |
| id_borne | INTEGER | FK → bornes, NOT NULL | Borne concernée |
| date_signalement | TIMESTAMP | NOT NULL | Date et heure du signalement |
| date_resolution | TIMESTAMP | NULL possible, CHECK >= date_signalement | Date de résolution (vide si ouvert) |
| categorie | VARCHAR(40) | NOT NULL, CHECK (defaut_reseau, surchauffe, erreur_paiement, panne_connecteur) | Type d'incident |
| gravite | VARCHAR(20) | NOT NULL, CHECK (faible, moyenne, haute) | Gravité |
| statut | VARCHAR(20) | NOT NULL, CHECK (ouvert, resolu) | État de l'incident |
| description | TEXT | NULL possible | Description libre |

## techniciens
| Champ | Type | Contraintes | Signification |
|---|---|---|---|
| id_technicien | INTEGER | PK | Identifiant du technicien |
| prenom | VARCHAR(80) | NOT NULL | Prénom |
| nom | VARCHAR(80) | NOT NULL | Nom |
| email | VARCHAR(150) | UNIQUE, NOT NULL | Adresse e-mail (fictive) |

## interventions
| Champ | Type | Contraintes | Signification |
|---|---|---|---|
| id_intervention | INTEGER | PK | Identifiant de l'intervention |
| id_incident | INTEGER | FK → incidents, NOT NULL | Incident traité |
| id_technicien | INTEGER | FK → techniciens, NOT NULL | Technicien qui intervient |
| date_debut | TIMESTAMP | NOT NULL | Début de l'intervention |
| date_fin | TIMESTAMP | NULL possible, CHECK >= date_debut | Fin de l'intervention (vide si en cours) |
| statut | VARCHAR(20) | NOT NULL, CHECK (terminee, en_cours) | État de l'intervention |
| compte_rendu | TEXT | NULL possible | Compte rendu de l'intervention |
## Contraintes de cohérence (tables incidents et interventions)
- incidents : `statut = 'ouvert'` si et seulement si `date_resolution` est NULL.
- interventions : `statut = 'en_cours'` si et seulement si `date_fin` est NULL.
