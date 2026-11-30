"""URBANWATT - portail minimal : API Flask reliée à PostgreSQL + page web."""
import os
from pathlib import Path

import psycopg
from psycopg.rows import dict_row
from dotenv import load_dotenv
from flask import Flask, jsonify, request, send_from_directory

# Les identifiants viennent de infra/.env (jamais commité).
load_dotenv(Path(__file__).resolve().parent.parent / "infra" / ".env")

app = Flask(__name__, static_folder="static", static_url_path="/static")


def get_connection():
    """Ouvre une connexion avec le rôle applicatif (lecture seule)."""
    return psycopg.connect(
        host=os.getenv("DB_HOST", "127.0.0.1"),
        port=os.getenv("DB_PORT", "5432"),
        dbname=os.getenv("POSTGRES_DB", "urbanwatt"),
        user=os.getenv("APP_DB_USER"),
        password=os.getenv("APP_DB_PASSWORD"),
        connect_timeout=3,
        row_factory=dict_row,
    )


@app.get("/")
def accueil():
    return send_from_directory(app.static_folder, "index.html")


@app.get("/api/stations")
def liste_stations():
    with get_connection() as conn:
        stations = conn.execute(
            "SELECT id_station, code_station, nom_station, ville, adresse, "
            "date_ouverture::text AS date_ouverture "
            "FROM stations ORDER BY id_station"
        ).fetchall()
    return jsonify(stations)


@app.get("/api/stations/<int:id_station>/bornes")
def bornes_d_une_station(id_station):
    with get_connection() as conn:
        # Requêtes paramétrées : la valeur est passée à part, jamais collée dans le SQL.
        station = conn.execute(
            "SELECT 1 FROM stations WHERE id_station = %s", (id_station,)
        ).fetchone()
        if station is None:
            return jsonify(erreur=f"Station {id_station} introuvable"), 404
        bornes = conn.execute(
            "SELECT id_borne, code_borne, puissance_kw, connecteur, etat "
            "FROM bornes WHERE id_station = %s ORDER BY id_borne",
            (id_station,),
        ).fetchall()
    return jsonify(bornes)


# ----- Gestion des erreurs (réponses JSON claires, sans détail technique) -----

@app.errorhandler(404)
def non_trouve(erreur):
    if request.path.startswith("/api/"):
        return jsonify(erreur="Ressource introuvable"), 404
    return erreur


@app.errorhandler(psycopg.OperationalError)
def base_indisponible(erreur):
    app.logger.error("Base indisponible : %s", erreur)
    return jsonify(erreur="Base de données indisponible, réessayez plus tard"), 503


@app.errorhandler(psycopg.Error)
def erreur_base(erreur):
    app.logger.error("Erreur SQL : %s", erreur)
    return jsonify(erreur="Erreur interne lors de l'accès aux données"), 500


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000)