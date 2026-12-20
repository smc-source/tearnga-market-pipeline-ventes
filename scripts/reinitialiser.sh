#!/bin/bash
# -----------------------------------------------------------------------------
# reinitialiser.sh : remet le projet à zéro AVANT une répétition ou la vidéo
#   - vide la table ventes (les données, pas la structure)
#   - vide les dossiers entrant, propres, rejets, archives, rapports, logs
#   - garde les sauvegardes (on ne sait jamais)
# -----------------------------------------------------------------------------
source "$(dirname "$0")/config.sh"

read -r -p "Tout remettre à zéro (données de la base + fichiers) ? Tapez OUI : " REPONSE
if [ "$REPONSE" != "OUI" ]; then
    echo "Annulé, rien n'a été touché."
    exit 0
fi

psql -h "$PGHOST" -U "$ROLE_ECRITURE" -d "$BDD" -q -c "TRUNCATE ventes, ventes_import;" \
    && echo "Table ventes vidée."
rm -f "$ENTRANT"/*.csv "$PROPRES"/*.csv "$REJETS"/*.csv "$ARCHIVES"/*.csv "$RAPPORTS"/*.txt
rm -f "$LOGS"/*.log
echo "Dossiers vidés. Le projet est prêt pour une nouvelle démo."
