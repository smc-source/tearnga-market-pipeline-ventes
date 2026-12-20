#!/bin/bash
# -----------------------------------------------------------------------------
# sauvegarde.sh : ÉTAPE 5, garde une copie complète de la base
#   pg_dump -Fc = format compressé de PostgreSQL, restaurable avec pg_restore
#   on garde les 7 dernières sauvegardes, les plus anciennes sont supprimées
# -----------------------------------------------------------------------------
source "$(dirname "$0")/config.sh"

FICHIER="$SAUVEGARDES/${BDD}_$(date '+%Y-%m-%d_%H%M%S').dump"
log INFO "Sauvegarde de la base $BDD"

if pg_dump -h "$PGHOST" -U "$ROLE_ECRITURE" -d "$BDD" -Fc -f "$FICHIER" 2>>"$JOURNAL"; then
    log INFO "Sauvegarde OK : $FICHIER ($(du -h "$FICHIER" | cut -f1))"
else
    log ERREUR "Echec de la sauvegarde"
    exit 1
fi

# Rotation : on ne garde que les N plus récentes
ls -1t "$SAUVEGARDES"/*.dump 2>/dev/null | tail -n +$((NB_SAUVEGARDES_GARDEES + 1)) | while read -r vieux; do
    rm -f "$vieux"
    log INFO "Ancienne sauvegarde supprimee : $(basename "$vieux")"
done
