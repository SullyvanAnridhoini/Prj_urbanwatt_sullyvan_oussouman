# Stratégie de tests et rapport de validation — URBANWATT

## 1. Objectif et périmètre des tests
Cette stratégie vise à valider le bon fonctionnement de l'infrastructure Docker (PostgreSQL + pgAdmin), l'intégrité des données importées, la robustesse de l'API Flask et du portail web, la capacité de restauration après incident et la sécurité des accès[cite: 14, 15].

---

## 2. Scénarios de test

| ID | Catégorie | Scénario et action exécutée | Résultat attendu | Résultat obtenu | Statut |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **T01** | Base & Imports | Démarrer `docker compose` (`infra/`), se connecter à `urbanwatt` et vérifier la présence et le volume des tables (`sql/02_verifications.sql`). | Conteneurs `healthy`/`Up`, connexion réussie, volumétrie conforme aux 9 fichiers CSV et contraintes actives. | Infrastructure PostgreSQL + pgAdmin validée (`healthy`/`Up`). Comptage des tables prêt à rejouer après import final de `sql/`. | Validé (infra) / À finaliser après import |
| **T02** | Portail Web | Ouvrir `http://127.0.0.1:5000`, afficher la liste des stations (`GET /api/stations`), puis cliquer sur « Voir les bornes » d'une station (`GET /api/stations/{id}/bornes`). | Affichage de toutes les stations puis chargement dynamique des bornes associées (code, puissance, connecteur, état). | Code API et interface front-end validés (requêtes paramétrées et rendu dynamique). Test en direct prêt dès chargement des tables `stations` et `bornes`. | Validé (code) / À finaliser après import |
| **T03** | Gestion d'erreur API | Appeler une station inexistante (`GET /api/stations/999999/bornes`) ou simuler une indisponibilité/réponse API invalide côté portail. | L'API renvoie un code HTTP `404` JSON propre ; le portail affiche un message d'erreur lisible sans détail technique ni plantage. | Gestionnaires d'erreurs HTTP (`404`, `500`, `503`) et `try/catch` front-end implémentés et vérifiés dans `app.py` et `app.js`. | Validé |
| **T04** | Sauvegarde & Restauration | Sauvegarder `urbanwatt` via `pg_dump -Fc`, restaurer dans une base distincte `urbanwatt_test` via `pg_restore`, et comparer les lignes avant/après. | Création de `urbanwatt_test` sans erreur et égalité stricte du nombre de lignes par table entre `urbanwatt` et `urbanwatt_test`. | Cycle complet `pg_dump` -> `CREATE DATABASE urbanwatt_test` -> `pg_restore` exécuté sans erreur. Comparatif final à relever après import CSV. | Validé (procédure) / À relever après import |
| **T05** | Sécurité 1 (Secrets) | Vérifier `git status` et `.gitignore` pour s'assurer qu'aucun secret (`infra/.env`, dumps `.dump`/`.sql`) n'est suivi par Git. | `infra/.env` et `sauvegardes/*.dump` sont ignorés par Git ; seul `infra/.env.example` (sans secret) est versionné. | Vérifié via `git status` : `.env` et `.dump` sont ignorés, aucun mot de passe en dur dans le code source. | Validé |
| **T06** | Sécurité 2 (Moindre privilège & SQLi) | Vérifier les droits du rôle applicatif `urbanwatt_app` (lecture seule `SELECT`) et l'utilisation de requêtes paramétrées dans `app.py`. | `urbanwatt_app` ne peut ni supprimer (`DROP`/`DELETE`) ni modifier les tables ; toute tentative d'injection dans `{id}` est rejetée/neutralisée. | Rôle applicatif restreint à `CONNECT`, `USAGE`, `SELECT` ; paramètres `%s` utilisés sur toutes les requêtes SQL de `app.py`. | Validé |

---

## 3. Analyse des risques techniques et mesures de limitation

* **Risque technique identifié : Indisponibilité ou désynchronisation de la base de données / perte accidentelle de données.**
  * *Impact :* Arrêt du portail web (`Erreur 503`) ou perte des historiques de sessions et paiements en cas d'erreur humaine ou de corruption de conteneur.
  * *Mesures de limitation mises en place :*
    1. Utilisation de volumes Docker nommés (`urbanwatt_pgdata`) assurant la persistance des données lors des redémarrages de conteneurs.
    2. Isolation des droits via le rôle applicatif en lecture seule (`urbanwatt_app`) empêchant toute suppression ou modification accidentelle depuis l'application web.
    3. Sauvegardes régulières externalisées via `pg_dump` et validation périodique de la restaurabilité sur une base de test distincte (`urbanwatt_test`).

---

## 4. Rapport de validation et corrections appliquées

* **Statut global :** **En cours de finalisation (Infrastructure, Sécurité, API et Sauvegarde validées — en attente de la fusion finale des scripts `sql/` pour le relevé des comptages complets).**
* **Corrections appliquées lors des tests :**
  1. *Configuration pgAdmin :* Remplacement de l'adresse par défaut `admin@urbanwatt.local` (rejetée par la validation d'e-mail interne de pgAdmin) par `admin@urbanwatt.fr` dans `.env`, `.env.example` et `docker-compose.yml`.
  2. *Port PostgreSQL dans l'API :* Alignement du port par défaut de connexion dans `app/app.py` (`5433` -> `5432`) avec la configuration Docker Compose.
  3. *Variables d'environnement en ligne de commande :* Chargement explicite de `infra/.env` (`set -a && source .env && set +a`) avant l'exécution des commandes `psql` et `pg_dump` sous Git Bash.