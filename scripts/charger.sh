#!/bin/bash
# -----------------------------------------------------------------------------
# charger.sh : ÉTAPE 3, met le CSV propre dans PostgreSQL
#   utilisation : ./charger.sh propres/ventes_xxx.csv
#   connexion avec le rôle ventes_ecriture (le seul qui a le droit d'écrire)
# -----------------------------------------------------------------------------
source "$(dirname "$0")/config.sh"

FICHIER="$1"
if [ ! -f "$FICHIER" ]; then
    log ERREUR "chargement : fichier introuvable : $FICHIER"
    exit 1
fi
NOM="$(basename "$FICHIER")"
log INFO "Chargement de $NOM dans la base $BDD (role $ROLE_ECRITURE)"

# ON_ERROR_STOP=1 : psql s'arrête à la première erreur (et le script le voit)
# Tout se passe dans une transaction : soit tout est chargé, soit rien.
RESULTAT=$(psql -h "$PGHOST" -U "$ROLE_ECRITURE" -d "$BDD" \
               -v ON_ERROR_STOP=1 -q -t -A <<SQL 2>&1
BEGIN;
TRUNCATE ventes_import;
\copy ventes_import FROM '$FICHIER' WITH (FORMAT csv, HEADER true)
WITH ajout AS (
    INSERT INTO ventes (id_vente, date_vente, produit, categorie, quantite, prix_unitaire, ville, fichier_source)
    SELECT id_vente, date_vente, produit, categorie, quantite, prix_unitaire, ville, '$NOM'
    FROM ventes_import
    ON CONFLICT (id_vente) DO NOTHING
    RETURNING 1
)
SELECT count(*) FROM ajout;
TRUNCATE ventes_import;
COMMIT;
SQL
)
CODE=$?

if [ $CODE -ne 0 ]; then
    log ERREUR "Echec du chargement : $RESULTAT"
    exit 1
fi
AJOUTEES=$(echo "$RESULTAT" | grep -E '^[0-9]+$' | tail -1)
TOTAL=$(psql -h "$PGHOST" -U "$ROLE_ECRITURE" -d "$BDD" -t -A -c "SELECT count(*) FROM ventes;")
log INFO "Lignes inserees : $AJOUTEES | total dans la table ventes : $TOTAL"
