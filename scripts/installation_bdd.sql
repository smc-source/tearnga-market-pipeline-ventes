-- -----------------------------------------------------------------------------
-- installation_bdd.sql : crée la base, les deux rôles et les tables
-- À lancer UNE SEULE FOIS, en tant qu'administrateur PostgreSQL :
--     sudo -u postgres psql < scripts/installation_bdd.sql
-- -----------------------------------------------------------------------------

-- 1) Les deux utilisateurs (rôles) de la base
--    ventes_ecriture : le pipeline, il peut écrire
--    ventes_lecture  : les analystes, ils peuvent seulement lire
--    (Changez ces mots de passe si vous le souhaitez, et mettez les mêmes dans ~/.pgpass)
CREATE ROLE ventes_ecriture LOGIN PASSWORD 'Ecriture2026';
CREATE ROLE ventes_lecture  LOGIN PASSWORD 'Lecture2026';

-- 2) La base de données, qui appartient au rôle d'écriture
CREATE DATABASE ventes_db OWNER ventes_ecriture;

-- Personne d'autre que nos deux rôles ne peut s'y connecter
REVOKE ALL ON DATABASE ventes_db FROM PUBLIC;
GRANT CONNECT ON DATABASE ventes_db TO ventes_ecriture, ventes_lecture;

-- 3) On entre dans la nouvelle base
\connect ventes_db

-- On devient le rôle d'écriture : les tables créées lui appartiendront
SET ROLE ventes_ecriture;

-- Table finale : uniquement des données propres
CREATE TABLE ventes (
    id_vente       BIGINT        PRIMARY KEY,
    date_vente     DATE          NOT NULL,
    produit        TEXT          NOT NULL,
    categorie      TEXT          NOT NULL,
    quantite       INTEGER       NOT NULL CHECK (quantite > 0),
    prix_unitaire  NUMERIC(10,2) NOT NULL CHECK (prix_unitaire > 0),
    ville          TEXT          NOT NULL,
    montant        NUMERIC(12,2) GENERATED ALWAYS AS (quantite * prix_unitaire) STORED,
    fichier_source TEXT,
    charge_le      TIMESTAMP     DEFAULT now()
);

-- Table de transit : le fichier propre y est copié avant d'aller dans "ventes"
CREATE UNLOGGED TABLE ventes_import (
    id_vente       BIGINT,
    date_vente     DATE,
    produit        TEXT,
    categorie      TEXT,
    quantite       INTEGER,
    prix_unitaire  NUMERIC(10,2),
    ville          TEXT
);

-- Index pour accélérer les rapports
CREATE INDEX idx_ventes_date    ON ventes (date_vente);
CREATE INDEX idx_ventes_produit ON ventes (produit);

-- 4) Droits du rôle lecture seule : SELECT uniquement, rien d'autre
GRANT USAGE  ON SCHEMA public TO ventes_lecture;
GRANT SELECT ON ventes        TO ventes_lecture;

RESET ROLE;

-- Vérification : affiche les droits sur la table ventes
\dp ventes
