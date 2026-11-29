# URBANWATT : plateforme de recharge électrique

Prototype de gestion d'un réseau de stations de recharge pour véhicules électriques : base PostgreSQL, requêtes d'analyse SQL, API et portail web minimal, sécurité et sauvegarde.

Les données sont un jeu fictif dédié à l'enseignement (aucune donnée personnelle réelle).

## Équipe

| Membre | Contribution |
|---|---|
| Ousmane Niang | MLD et dictionnaire de données, schéma SQL, import des CSV, vérifications et index, requêtes SQL, captures |
| Sullyvan Anridhoini | Docker Compose, rôle applicatif, secrets, API, portail web, sauvegarde/restauration, tests, README, plan de tâches |
| Les deux | MCD, documentation, soutenance |

Détail et planning : voir [`docs/plan_taches.md`](docs/plan_taches.md).

## Arborescence

urbanwatt/
├── README.md        Présentation et instructions de lancement
├── data/            Les 9 fichiers CSV sources (noms d'origine conservés)
├── docs/            Besoin, règles de gestion, MCD, MLD, dictionnaire, tests, captures
├── sql/             01_schema.sql, 02_verifications.sql, 03_requetes.sql,  index
├── app/             Code source de l'API et du portail, dépendances
├── infra/           Docker Compose, .env.example, config proxy éventuelle
└── sauvegardes/     Procédure et preuve de restauration (sans dump de données réelles)

## Prérequis

- PostgreSQL et pgAdmin (ou Docker + Docker Compose)
- Git
- Environnement de l'API (à préciser : Python ou Node.js)

## Lancement

1. Copier `infra/.env.example` en `.env` et renseigner les valeurs (ne jamais commiter `.env`).
2. Démarrer la base : `docker compose -f infra/docker-compose.yml up -d`
3. Créer le schéma : exécuter `sql/01_schema.sql`
4. Importer les 9 CSV dans l'ordre des clés étrangères (procédure dans `sql/`)
5. Vérifier l'import : exécuter `sql/02_verifications.sql`
6. Lancer l'application (voir `app/`)
7. Ouvrir le portail : `http://localhost:<port>`

## Sauvegarde / restauration

Voir `sauvegardes/` : sauvegarde avec `pg_dump`, restauration dans une base de test distincte, comparaison des nombres de lignes avant/après.

## Sécurité

- Secrets et mots de passe hors du dépôt Git (`.env` ignoré, `.env.example` fourni)
- Rôle applicatif avec permissions minimales
- Requêtes paramétrées dans l'API
