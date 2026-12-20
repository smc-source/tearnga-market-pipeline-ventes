#!/bin/bash
# -----------------------------------------------------------------------------
# rapport.sh : ÉTAPE 4, produit le rapport (chiffre d'affaires, top produits)
#   connexion avec le rôle ventes_lecture : un rapport n'a besoin que de LIRE
# -----------------------------------------------------------------------------
source "$(dirname "$0")/config.sh"

RAPPORT="$RAPPORTS/rapport_$(date '+%Y-%m-%d_%H%M%S').txt"
log INFO "Generation du rapport (role $ROLE_LECTURE)"

psql -h "$PGHOST" -U "$ROLE_LECTURE" -d "$BDD" -v ON_ERROR_STOP=1 -q > "$RAPPORT" 2>&1 <<'SQL'
\pset footer off
\echo '================================================================'
\echo '              RAPPORT DES VENTES'
\echo '================================================================'
SELECT to_char(now(), 'DD/MM/YYYY HH24:MI') AS "Rapport genere le";

\echo ''
\echo '--- 1. Chiffre d affaires global ---'
SELECT count(*)                                         AS "Nombre de ventes",
       to_char(sum(montant), 'FM999G999G999G990')    AS "Chiffre d affaires (FCFA)",
       to_char(avg(montant), 'FM999G999G990')        AS "Panier moyen (FCFA)",
       min(date_vente) AS "Du", max(date_vente) AS "Au"
FROM ventes;

\echo '--- 2. Top 5 des produits (par chiffre d affaires) ---'
SELECT row_number() OVER (ORDER BY sum(montant) DESC) AS "Rang",
       produit                                         AS "Produit",
       sum(quantite)                                   AS "Quantite vendue",
       to_char(sum(montant), 'FM999G999G990')       AS "CA (FCFA)"
FROM ventes
GROUP BY produit
ORDER BY sum(montant) DESC
LIMIT 5;

\echo '--- 3. Chiffre d affaires par ville ---'
SELECT ville AS "Ville",
       count(*) AS "Ventes",
       to_char(sum(montant), 'FM999G999G990') AS "CA (FCFA)"
FROM ventes
GROUP BY ville
ORDER BY sum(montant) DESC;
SQL

if [ $? -ne 0 ]; then
    log ERREUR "Echec du rapport, voir $RAPPORT"
    exit 1
fi
log INFO "Rapport ecrit : $RAPPORT"
