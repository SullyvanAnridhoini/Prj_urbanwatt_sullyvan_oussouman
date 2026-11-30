# URBANWATT — Plateforme de supervision de recharge électrique

Prototype centralisé de gestion et de supervision d'un réseau de stations et bornes de recharge pour véhicules électriques (base de données PostgreSQL, scripts d'analyse SQL, API REST Flask et portail web de consultation)[cite: 2, 11, 12].

---

## Équipe et répartition des tâches

* **Membre 1 (SQL & Modélisation) — Sullyvan :**
  * Analyse des fichiers CSV, règles de gestion, MCD, MLD et dictionnaire de données (`docs/`).
  * Création du schéma relationnel et des contraintes (`sql/01_schema.sql`).
  * Import des 9 fichiers CSV, scripts de vérification et indexation (`sql/02_verifications.sql`).
  * Rédaction et exécution des requêtes d'exploitation SQL (`sql/03_requetes.sql`).
* **Membre 2 (Infrastructure, Application & Sécurité) — Ousmane  :**
  * Déploiement Docker Compose (PostgreSQL + pgAdmin) et gestion sécurisée des variables d'environnement (`infra/`).
  * Création du rôle applicatif à droits limités (`urbanwatt_app`).
  * Développement de l'API REST Flask (`GET /api/stations`, `GET /api/stations/{id}/bornes`) et du portail web (`app/`).
  * Procédure de sauvegarde (`pg_dump`), test de restauration (`sauvegardes/`), stratégie de tests et rapport de validation (`docs/`).

---

## Arborescence du projet

```text
Prj_urbanwatt_sullyvan_oussouman/
├── app/                # API Flask et interface web statique (HTML/JS)
├── data/               # 9 jeux de données CSV fournis
├── docs/               # MCD, MLD, dictionnaire de données, stratégie et rapport de tests
├── infra/              # Docker Compose (Postgres + pgAdmin) et .env.example
├── sauvegardes/        # Procédure de sauvegarde/restauration et preuves
├── sql/                # Schéma SQL, import, vérifications, index et requêtes
├── .gitignore          # Exclusion des secrets (.env) et fichiers de dump
└── README.md           # Présentation générale et guide de lancement