#!/bin/bash
# -----------------------------------------------------------------------------
# installer_cron.sh : programme le pipeline dans cron (sans éditer à la main)
#   ./installer_cron.sh demo     -> toutes les minutes (pour la démo et la vidéo)
#   ./installer_cron.sh prod     -> tous les jours à 6h00
#   ./installer_cron.sh retirer  -> enlève la tâche
# -----------------------------------------------------------------------------
source "$(dirname "$0")/config.sh"
COMMANDE="$BASE/scripts/pipeline.sh >> $LOGS/cron.log 2>&1"

case "$1" in
    demo) HORAIRE="* * * * *" ;;
    prod) HORAIRE="0 6 * * *" ;;
    retirer) HORAIRE="" ;;
    *) echo "Utilisation : $0 demo | prod | retirer"; exit 1 ;;
esac

# On reprend la crontab actuelle SANS l'ancienne ligne du pipeline, puis on ajoute la nouvelle
{
    crontab -l 2>/dev/null | grep -v "pipeline_ventes/scripts/pipeline.sh"
    [ -n "$HORAIRE" ] && echo "$HORAIRE $COMMANDE"
} | crontab -

echo "Crontab actuelle :"
crontab -l
