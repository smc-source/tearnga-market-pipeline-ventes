#!/bin/bash
# -----------------------------------------------------------------------------
# pipeline.sh : LE CHEF D'ORCHESTRE, enchaîne les 5 étapes
#   C'est ce script que cron lance automatiquement.
#   1. Réception   : cherche les CSV dans entrant/
#   2. Nettoyage   : nettoyer.sh
#   3. Stockage    : charger.sh
#   4. Rapport     : rapport.sh
#   5. Sauvegarde  : sauvegarde.sh
# -----------------------------------------------------------------------------
source "$(dirname "$0")/config.sh"
DIR_SCRIPTS="$(dirname "$0")"

# Verrou : si une exécution est déjà en cours, on ne lance pas une 2e en même temps
exec 9>"$LOGS/pipeline.lock"
if ! flock -n 9; then
    log ATTENTION "Pipeline deja en cours, on ne relance pas"
    exit 0
fi

log INFO "==================== DEBUT DU PIPELINE ===================="
DEBUT=$(date +%s)

# ÉTAPE 1 : réception (seuls les *.csv complets sont pris ; un envoi en cours
#           s'appelle *.csv.part et est donc ignoré)
shopt -s nullglob
FICHIERS=("$ENTRANT"/*.csv)
if [ ${#FICHIERS[@]} -eq 0 ]; then
    log INFO "Aucun nouveau fichier dans $ENTRANT, rien a faire"
    log INFO "==================== FIN DU PIPELINE ======================"
    exit 0
fi
log INFO "Etape 1 - Reception : ${#FICHIERS[@]} fichier(s) trouve(s)"

ERREURS=0
for F in "${FICHIERS[@]}"; do
    NOM="$(basename "$F")"
    log INFO "Fichier $NOM recu (depose par l'utilisateur $(stat -c %U "$F")) : $(($(wc -l < "$F") - 1)) lignes de donnees"

    log INFO "Etape 2 - Nettoyage"
    if ! "$DIR_SCRIPTS/nettoyer.sh" "$F" ; then ERREURS=$((ERREURS+1)); continue; fi

    log INFO "Etape 3 - Stockage dans PostgreSQL"
    if ! "$DIR_SCRIPTS/charger.sh" "$PROPRES/$NOM" ; then ERREURS=$((ERREURS+1)); continue; fi

    # le fichier d'origine est archivé : il ne sera pas traité deux fois
    mv "$F" "$ARCHIVES/"
    log INFO "Fichier d'origine archive dans $ARCHIVES/"
done

log INFO "Etape 4 - Rapport"
"$DIR_SCRIPTS/rapport.sh" || ERREURS=$((ERREURS+1))

log INFO "Etape 5 - Sauvegarde"
"$DIR_SCRIPTS/sauvegarde.sh" || ERREURS=$((ERREURS+1))

DUREE=$(( $(date +%s) - DEBUT ))
if [ $ERREURS -eq 0 ]; then
    log INFO "Pipeline termine avec succes en ${DUREE}s"
else
    log ERREUR "Pipeline termine avec $ERREURS erreur(s) en ${DUREE}s"
fi
log INFO "==================== FIN DU PIPELINE ======================"
[ $ERREURS -eq 0 ]
