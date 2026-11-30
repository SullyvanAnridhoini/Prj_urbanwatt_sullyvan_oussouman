-- URBANWATT - schéma PostgreSQL
DROP TABLE IF EXISTS interventions, incidents, paiements, sessions_recharge,
                     vehicules, clients, techniciens, bornes, stations CASCADE;

CREATE TABLE stations (
    id_station     INTEGER PRIMARY KEY,
    code_station   VARCHAR(20)  NOT NULL UNIQUE,
    nom_station    VARCHAR(100) NOT NULL,
    ville          VARCHAR(80)  NOT NULL,
    adresse        VARCHAR(150) NOT NULL,
    date_ouverture DATE
);

CREATE TABLE bornes (
    id_borne     INTEGER PRIMARY KEY,
    id_station   INTEGER      NOT NULL REFERENCES stations(id_station),
    code_borne   VARCHAR(20)  NOT NULL UNIQUE,
    puissance_kw NUMERIC(6,1) NOT NULL CHECK (puissance_kw > 0),
    connecteur   VARCHAR(20)  NOT NULL CHECK (connecteur IN ('Type2','CCS')),
    etat         VARCHAR(20)  NOT NULL CHECK (etat IN ('disponible','maintenance','hors_service'))
);

CREATE TABLE clients (
    id_client        INTEGER PRIMARY KEY,
    prenom           VARCHAR(80)  NOT NULL,
    nom              VARCHAR(80)  NOT NULL,
    email            VARCHAR(150) NOT NULL,
    ville            VARCHAR(80),
    date_inscription DATE
);

CREATE TABLE vehicules (
    id_vehicule           INTEGER PRIMARY KEY,
    id_client             INTEGER      NOT NULL REFERENCES clients(id_client),
    immatriculation       VARCHAR(20)  NOT NULL UNIQUE,
    marque                VARCHAR(50),
    modele                VARCHAR(50),
    capacite_batterie_kwh NUMERIC(6,1) CHECK (capacite_batterie_kwh > 0)
);

CREATE TABLE techniciens (
    id_technicien INTEGER PRIMARY KEY,
    prenom        VARCHAR(80)  NOT NULL,
    nom           VARCHAR(80)  NOT NULL,
    email         VARCHAR(150) NOT NULL
);

CREATE TABLE sessions_recharge (
    id_session    INTEGER PRIMARY KEY,
    id_borne      INTEGER      NOT NULL REFERENCES bornes(id_borne),
    id_vehicule   INTEGER      NOT NULL REFERENCES vehicules(id_vehicule),
    debut_session TIMESTAMP    NOT NULL,
    fin_session   TIMESTAMP,
    energie_kwh   NUMERIC(8,2) CHECK (energie_kwh >= 0),
    cout_eur      NUMERIC(8,2) CHECK (cout_eur >= 0),
    statut        VARCHAR(20)  NOT NULL CHECK (statut IN ('terminee','interrompue','annulee')),
    CHECK (fin_session IS NULL OR fin_session >= debut_session)
);

CREATE TABLE paiements (
    id_paiement   INTEGER PRIMARY KEY,
    id_session    INTEGER      NOT NULL UNIQUE REFERENCES sessions_recharge(id_session),
    date_paiement TIMESTAMP    NOT NULL,
    montant_eur   NUMERIC(8,2) NOT NULL CHECK (montant_eur >= 0),
    mode_paiement VARCHAR(20)  NOT NULL CHECK (mode_paiement IN ('carte','application','abonnement')),
    statut        VARCHAR(20)  NOT NULL CHECK (statut IN ('accepte','refuse','en_attente'))
);

CREATE TABLE incidents (
    id_incident      INTEGER PRIMARY KEY,
    id_borne         INTEGER     NOT NULL REFERENCES bornes(id_borne),
    date_signalement TIMESTAMP   NOT NULL,
    date_resolution  TIMESTAMP,
    categorie        VARCHAR(40) NOT NULL,
    gravite          VARCHAR(20) NOT NULL CHECK (gravite IN ('faible','moyenne','haute')),
    statut           VARCHAR(20) NOT NULL CHECK (statut IN ('ouvert','resolu')),
    description      TEXT,
    CHECK (date_resolution IS NULL OR date_resolution >= date_signalement)
);

CREATE TABLE interventions (
    id_intervention INTEGER PRIMARY KEY,
    id_incident     INTEGER     NOT NULL REFERENCES incidents(id_incident),
    id_technicien   INTEGER     NOT NULL REFERENCES techniciens(id_technicien),
    date_debut      TIMESTAMP   NOT NULL,
    date_fin        TIMESTAMP,
    statut          VARCHAR(20) NOT NULL CHECK (statut IN ('terminee','en_cours')),
    compte_rendu    TEXT,
    CHECK (date_fin IS NULL OR date_fin >= date_debut)
);

-- Contraintes ajoutées après vérification des données
ALTER TABLE incidents
    ADD CONSTRAINT ck_incidents_categorie
    CHECK (categorie IN ('defaut_reseau','surchauffe','erreur_paiement','panne_connecteur'));

ALTER TABLE incidents
    ADD CONSTRAINT ck_incidents_statut_resolution
    CHECK ((statut = 'ouvert' AND date_resolution IS NULL)
        OR (statut = 'resolu' AND date_resolution IS NOT NULL));

ALTER TABLE interventions
    ADD CONSTRAINT ck_interventions_statut_fin
    CHECK ((statut = 'en_cours' AND date_fin IS NULL)
        OR (statut = 'terminee' AND date_fin IS NOT NULL));

-- Unicité des e-mails (vérifiée : 0 doublon dans les données)
ALTER TABLE clients      ADD CONSTRAINT uq_clients_email      UNIQUE (email);
ALTER TABLE techniciens  ADD CONSTRAINT uq_techniciens_email  UNIQUE (email);
