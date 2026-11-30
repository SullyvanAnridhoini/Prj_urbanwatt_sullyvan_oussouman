# Plan de répartition des tâches

Équipe : Sullyvan Anridhoini (SQL / base) et Ousmane Niang (infra / appli / sécurité).

| # | Étape du sujet | Tâche | Qui | Statut |
|---|---|---|---|---|
| 1 | Initialiser le projet | Dépôt Git, dossiers docs/ sql/ app/ infra/ sauvegardes/ | Les deux | Fait |
| 1 | Initialiser le projet | Analyse des CSV (docs/analyse_csv.md) | Ousmane | Fait |
| 1 | Initialiser le projet | README et plan de tâches | Ousmane | Fait |
| 2 | Analyser et modéliser | MCD | Les deux | Fait |
| 2 | Analyser et modéliser | MLD, dictionnaire de données, règles de gestion | Sullyvan | À faire |
| 3 | Déployer la base | Docker Compose (Postgres + pgAdmin) dans infra/ | Ousmane | À faire |
| 3 | Déployer la base | Rôle applicatif aux droits limités | Ousmane | À faire |
| 3 | Déployer la base | sql/01_schema.sql (version stations/bornes en premier pour l'API) | Sullyvan | À faire |
| 3 | Déployer la base | Import des 9 CSV, liste des erreurs | Sullyvan | À faire |
| 3 | Déployer la base | sql/02_verifications.sql, 2 index minimum justifiés | Sullyvan | À faire |
| 4 | Exploiter en SQL | sql/03_requetes.sql : Q1 à 15, 5 parmi Q16 à 24, 1 parmi Q25 à 31 | Sullyvan | À faire |
| 4 | Exploiter en SQL | Captures des requêtes | Sullyvan | À faire |
| 5 | Portail minimal | API (GET /api/stations, GET /api/stations/{id}/bornes) | Ousmane | À faire |
| 5 | Portail minimal | Page web stations puis bornes, gestion des erreurs | Ousmane | À faire |
| 6 | Sécuriser et sauvegarder | .env.example, secrets hors Git | Ousmane | À faire |
| 6 | Sécuriser et sauvegarder | pg_dump, restauration sur base de test, preuve dans sauvegardes/ | Ousmane | À faire |
| 7 | Tester et documenter | Stratégie de tests, 5 scénarios, rapport de validation | Ousmane | À faire |
| 8 | Finaliser | Vérif des livrables, démo (10 min + 5 min de questions) | Les deux | À faire |

Le schéma passe en premier : l'API a besoin des tables stations et bornes, donc Sullyvan livre une première version de 01_schema.sql assez tôt. En attendant, Ousmane commence par Docker Compose et le squelette de l'API.