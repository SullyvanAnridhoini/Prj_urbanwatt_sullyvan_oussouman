# Procédure de sauvegarde et de restauration — URBANWATT

## 1. Prérequis et sécurité
- Services PostgreSQL et pgAdmin lancés via Docker Compose (`infra/docker-compose.yml`).
- Variables d'environnement chargées depuis `infra/.env` (fichier ignoré par Git ; modèle fourni dans `infra/.env.example`).
- Aucun mot de passe ni fichier de dump sensible n'est versionné dans le dépôt Git.

## 2. Vérification de la persistance après redémarrage
Depuis le dossier `infra/` :
```bash
set -a && source .env && set +a
docker compose --env-file .env restart
docker compose --env-file .env ps