const message = document.getElementById("message");
const corpsStations = document.getElementById("stations");
const corpsBornes = document.getElementById("bornes");
const titreBornes = document.getElementById("titre-bornes");
const tableBornes = document.getElementById("table-bornes");

function afficherMessage(texte, type) {
  message.textContent = texte;
  message.className = texte ? type : "";
}

// Appelle l'API et renvoie le JSON, ou lève une erreur avec un message lisible.
async function appelApi(url) {
  let reponse;
  try {
    reponse = await fetch(url);
  } catch (e) {
    throw new Error("Impossible de joindre l'API (serveur arrêté ou problème réseau).");
  }
  let donnees = null;
  try {
    donnees = await reponse.json();
  } catch (e) {
    // réponse sans JSON : on garde le code HTTP
  }
  if (!reponse.ok) {
    throw new Error((donnees && donnees.erreur) || "Erreur " + reponse.status);
  }
  return donnees;
}

function cellule(texte) {
  const td = document.createElement("td");
  td.textContent = texte;
  return td;
}

async function chargerStations() {
  afficherMessage("Chargement des stations...", "info");
  try {
    const stations = await appelApi("/api/stations");
    corpsStations.replaceChildren();
    for (const s of stations) {
      const tr = document.createElement("tr");
      tr.append(cellule(s.code_station), cellule(s.nom_station), cellule(s.ville),
                cellule(s.adresse), cellule(s.date_ouverture));
      const tdBouton = document.createElement("td");
      const bouton = document.createElement("button");
      bouton.textContent = "Voir les bornes";
      bouton.addEventListener("click", () => chargerBornes(s));
      tdBouton.append(bouton);
      tr.append(tdBouton);
      corpsStations.append(tr);
    }
    afficherMessage(stations.length === 0 ? "Aucune station à afficher." : "", "info");
  } catch (e) {
    afficherMessage(e.message, "erreur");
  }
}

async function chargerBornes(station) {
  afficherMessage("Chargement des bornes...", "info");
  try {
    const bornes = await appelApi("/api/stations/" + encodeURIComponent(station.id_station) + "/bornes");
    corpsBornes.replaceChildren();
    for (const b of bornes) {
      const tr = document.createElement("tr");
      tr.append(cellule(b.code_borne), cellule(b.puissance_kw), cellule(b.connecteur), cellule(b.etat));
      corpsBornes.append(tr);
    }
    titreBornes.textContent = "Bornes de " + station.nom_station + " (" + station.code_station + ")";
    titreBornes.hidden = false;
    tableBornes.hidden = false;
    afficherMessage(bornes.length === 0 ? "Cette station n'a aucune borne." : "", "info");
  } catch (e) {
    titreBornes.hidden = true;
    tableBornes.hidden = true;
    afficherMessage(e.message, "erreur");
  }
}

chargerStations();