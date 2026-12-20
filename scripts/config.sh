#!/bin/bash
# -----------------------------------------------------------------------------
# config.sh : réglages communs, chargés par tous les autres scripts
# -----------------------------------------------------------------------------
# Dossier racine du projet (le dossier parent de "scripts"), calculé tout seul
BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# 1. Dossier de réception : les CSV envoyés par le client (scp) arrivent ici.
#    Sur le serveur Solar Dev, c'est /srv/solardev/entrant (créé par installer_serveur_ssh.sh).
#    S'il n'existe pas (test sur une seule machine), on utilise pipeline_ventes/entrant.
if [ -d /srv/solardev/entrant ]; then
    ENTRANT="/srv/solardev/entrant"
else
    ENTRANT="$BASE/entrant"
fi
PROPRES="$BASE/propres"          # 2. les CSV nettoyés
REJETS="$BASE/rejets"            # 2. les lignes refusées (avec la raison)
ARCHIVES="$BASE/archives"        # le CSV d'origine, une fois traité
RAPPORTS="$BASE/rapports"        # 4. les rapports
SAUVEGARDES="$BASE/sauvegardes"  # 5. les copies de la base
LOGS="$BASE/logs"                # le journal
JOURNAL="$LOGS/pipeline.log"

# Connexion PostgreSQL (les mots de passe sont dans ~/.pgpass, jamais ici)
PGHOST="localhost"
BDD="ventes_db"
ROLE_ECRITURE="ventes_ecriture"
ROLE_LECTURE="ventes_lecture"

NB_SAUVEGARDES_GARDEES=7

mkdir -p "$ENTRANT" "$PROPRES" "$REJETS" "$ARCHIVES" "$RAPPORTS" "$SAUVEGARDES" "$LOGS"

# Écrit une ligne datée dans le journal ET à l'écran
#   utilisation : log INFO "message"
log() {
    local niveau="$1"; shift
    echo "$(date '+%Y-%m-%d %H:%M:%S') [$niveau] $*" | tee -a "$JOURNAL"
}
