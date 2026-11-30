# Portail URBANWATT (API + page web)

API Flask reliée à PostgreSQL, et une page qui affiche les stations puis les bornes.

## Prérequis
- Python 3.10 ou plus
- La base lancée (voir infra/) avec le schéma et les données importés
- Le fichier infra/.env rempli (copie de infra/.env.example)

## Lancer (Git Bash, depuis la racine du projet)

    cd app
    python -m venv .venv
    source .venv/Scripts/activate
    pip install -r requirements.txt
    python app.py

Puis ouvrir http://127.0.0.1:5000

## Routes
- GET /api/stations : liste des stations
- GET /api/stations/{id}/bornes : bornes d'une station (404 si la station n'existe pas)

L'API se connecte avec le rôle applicatif (lecture seule), pas avec l'admin.