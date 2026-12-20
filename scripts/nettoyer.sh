#!/bin/bash
# -----------------------------------------------------------------------------
# nettoyer.sh : ÉTAPE 2, sépare les bonnes lignes des mauvaises
#   utilisation : ./nettoyer.sh entrant/ventes_xxx.csv
#   produit     : propres/ventes_xxx.csv        (lignes gardées)
#                 rejets/ventes_xxx_rejets.csv  (lignes rejetées + raison)
# -----------------------------------------------------------------------------
source "$(dirname "$0")/config.sh"

FICHIER="$1"
if [ ! -f "$FICHIER" ]; then
    log ERREUR "nettoyage : fichier introuvable : $FICHIER"
    exit 1
fi
NOM="$(basename "$FICHIER" .csv)"
SORTIE_OK="$PROPRES/$NOM.csv"
SORTIE_KO="$REJETS/${NOM}_rejets.csv"

log INFO "Nettoyage de $(basename "$FICHIER")"

# awk lit le fichier ligne par ligne et applique les règles de contrôle
awk -F',' -v OK="$SORTIE_OK" -v KO="$SORTIE_KO" '
BEGIN { OFS="," }
{ sub(/\r$/, "") }                                  # retire les fins de ligne Windows
NR == 1 { print > OK; print "numero_ligne,raison,ligne" > KO; next }   # en-tête
{
    raison = ""
    if ($0 ~ /^[[:space:]]*$/)                          raison = "ligne vide"
    else if (NF != 7)                                   raison = "nombre de colonnes incorrect (" NF ")"
    else if ($1 !~ /^[0-9]+$/)                          raison = "id invalide"
    else if ($1 in deja_vu)                             raison = "doublon (id deja present)"
    else if ($2 !~ /^20[0-9][0-9]-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])$/) raison = "date invalide"
    else if ($3 == "" || $4 == "" || $7 == "")          raison = "champ manquant"
    else if ($5 !~ /^[0-9]+$/ || $5 + 0 == 0)           raison = "quantite invalide"
    else if ($6 !~ /^[0-9]+(\.[0-9]{1,2})?$/ || $6 + 0 == 0) raison = "prix invalide"

    if (raison == "") { print > OK; deja_vu[$1] = 1; gardees++ }
    else              { print NR, raison, "\"" $0 "\"" > KO; rejetees++; motif[raison]++ }
}
END {
    printf "%d %d\n", gardees, rejetees > "/dev/stderr"
    for (m in motif) printf "   - %-40s : %d\n", m, motif[m] > "/dev/stderr"
}' "$FICHIER" 2> "$LOGS/.bilan_nettoyage"

read GARDEES REJETEES < <(head -1 "$LOGS/.bilan_nettoyage")
log INFO "Lignes gardees : $GARDEES | lignes rejetees : $REJETEES"
tail -n +2 "$LOGS/.bilan_nettoyage" | while read -r ligne; do log DETAIL "rejet $ligne"; done
log INFO "Fichier propre : $SORTIE_OK"
log INFO "Fichier des rejets : $SORTIE_KO"
rm -f "$LOGS/.bilan_nettoyage"
