# Teranga Market — Pipeline de données de ventes (Ubuntu / WSL & PostgreSQL 18)

Pipeline ETL validé en local sur `ventes_db` (`public.ventes`), avec rôles `ventes_ecriture` et `ventes_lecture`, authentification `~/.pgpass`, nettoyage (`nettoyer.sh`), chargement idempotent (`charger.sh` — 96 948 lignes), logs (0 erreur), rapport CA (2 452 612 985 FCFA), sauvegarde `.dump`, cron quotidien à 6h00 (`0 6 * * *`) et tests RBAC (`DELETE` / `DROP` refusés pour `ventes_lecture`).

## Suite en équipe
- Intégration du transfert multi-machines par SSH/SCP (`envoyer_ventes.sh`, compte `depot`, clés publiques, IP serveur).
