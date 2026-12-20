#!/usr/bin/env python3
# -----------------------------------------------------------------------------
# generer_ventes.py : fabrique un fichier CSV de ventes de TEST
#   - 100 000 lignes par défaut
#   - environ 3 % de lignes volontairement FAUSSES (pour la démo du nettoyage)
#
# Utilisation :
#   python3 generer_ventes.py                 -> 100 000 lignes dans ../entrant/
#   python3 generer_ventes.py 5000            -> 5 000 lignes
#   python3 generer_ventes.py 100000 /tmp     -> dossier de sortie au choix
# -----------------------------------------------------------------------------
import os
import random
import sys
from datetime import date, datetime, timedelta

NB_LIGNES = int(sys.argv[1]) if len(sys.argv) > 1 else 100_000
BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DOSSIER = sys.argv[2] if len(sys.argv) > 2 else os.path.join(BASE, "entrant")
TAUX_ERREUR = 0.03  # 3 % de lignes fausses

# (produit, catégorie, prix de base en FCFA)
PRODUITS = [
    ("Riz 5kg", "Alimentation", 4500), ("Huile 1L", "Alimentation", 1500),
    ("Sucre 1kg", "Alimentation", 750), ("Lait en poudre", "Alimentation", 2500),
    ("Cafe Touba 250g", "Alimentation", 1200), ("Pain", "Alimentation", 150),
    ("Savon", "Hygiene", 300), ("Dentifrice", "Hygiene", 900),
    ("Lessive 1kg", "Hygiene", 1800), ("Eau 1.5L", "Boissons", 400),
    ("Jus de bissap", "Boissons", 500), ("Soda 33cl", "Boissons", 450),
    ("Cle USB 32Go", "Informatique", 6000), ("Souris", "Informatique", 5000),
    ("Clavier", "Informatique", 9000), ("Ecouteurs", "Electronique", 7500),
    ("Chargeur USB-C", "Electronique", 4000), ("Ampoule LED", "Electronique", 1000),
    ("Cahier 200p", "Papeterie", 800), ("Stylo bleu", "Papeterie", 100),
]
VILLES = ["Dakar", "Thies", "Saint-Louis", "Touba", "Kaolack",
          "Ziguinchor", "Mbour", "Rufisque"]


def ligne_correcte(id_vente, jour):
    produit, categorie, prix = random.choice(PRODUITS)
    prix_unitaire = round(prix * random.uniform(0.9, 1.1), 2)
    quantite = random.randint(1, 20)
    return [str(id_vente), jour.isoformat(), produit, categorie,
            str(quantite), f"{prix_unitaire:.2f}", random.choice(VILLES)]


def abimer(champs, id_precedent):
    """Transforme une ligne correcte en ligne fausse (une erreur au hasard)."""
    erreur = random.choice(["vide", "champ_manquant", "quantite_negative",
                            "prix_texte", "date_fausse", "doublon",
                            "produit_vide", "colonnes_en_trop"])
    if erreur == "vide":
        return ""
    if erreur == "champ_manquant":
        champs = champs[:-1]                      # il manque la ville
    elif erreur == "quantite_negative":
        champs[4] = str(-random.randint(1, 10))
    elif erreur == "prix_texte":
        champs[5] = random.choice(["abc", "N/A", "", "12,5O"])
    elif erreur == "date_fausse":
        champs[1] = random.choice(["2026-13-45", "31/02/2026", "hier", ""])
    elif erreur == "doublon":
        champs[0] = str(id_precedent)             # même id qu'une ligne déjà vue
    elif erreur == "produit_vide":
        champs[2] = ""
    elif erreur == "colonnes_en_trop":
        champs = champs + ["???"]
    return ",".join(champs)


def main():
    os.makedirs(DOSSIER, exist_ok=True)
    horodatage = datetime.now().strftime("%Y%m%d_%H%M%S")
    nom = f"ventes_{horodatage}.csv"
    # On écrit d'abord dans un fichier caché, puis on le renomme :
    # ainsi le pipeline ne lit jamais un fichier à moitié écrit.
    tmp = os.path.join(DOSSIER, "." + nom + ".tmp")
    final = os.path.join(DOSSIER, nom)

    premier_id = int(datetime.now().strftime("%y%m%d%H%M%S")) * 1_000_000
    debut = date.today() - timedelta(days=30)
    nb_fausses = 0
    with open(tmp, "w", encoding="utf-8") as f:
        f.write("id_vente,date_vente,produit,categorie,quantite,prix_unitaire,ville\n")
        for i in range(NB_LIGNES):
            id_vente = premier_id + i
            jour = debut + timedelta(days=random.randint(0, 29))
            champs = ligne_correcte(id_vente, jour)
            if i > 0 and random.random() < TAUX_ERREUR:
                f.write(abimer(champs, id_vente - 1) + "\n")
                nb_fausses += 1
            else:
                f.write(",".join(champs) + "\n")
    os.rename(tmp, final)
    print(f"Fichier créé : {final}")
    print(f"  {NB_LIGNES} lignes de ventes, dont {nb_fausses} volontairement fausses")


if __name__ == "__main__":
    main()
