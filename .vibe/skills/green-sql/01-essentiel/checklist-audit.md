# Checklist d'audit écoconception SQL / SGBD

À cocher lors de la revue d'un code ou d'un schéma. Chaque point non
respecté = une consommation de ressources inutile.

## Requêtes SQL
- [ ] `SELECT *` évité — seules les colonnes nécessaires sont lues
- [ ] `EXISTS (SELECT 1 ...)` plutôt que `IN` pour les sous-requêtes
- [ ] `WITH` utilisé pour factoriser les blocs coûteux répétés
- [ ] Pas de sous-requête corrélée quand une jointure suffit
- [ ] `UNION ALL` plutôt que `UNION` si pas de doublons à éliminer
- [ ] `WHERE` avant `HAVING` (filtrer tôt)
- [ ] `ORDER BY` justifié (sinon supprimé — tri coûteux)
- [ ] Fonctions analytiques plutôt que auto-jointures
- [ ] `MERGE` plutôt que UPDATE + INSERT séparés
- [ ] INSERT multitable plutôt que plusieurs INSERT...SELECT (ETL)

## Index
- [ ] Chaque index a une justification (colonne filtrée/triée souvent)
- [ ] Pas d'index sur table petite ou colonne peu sélective (hors bitmap WH)
- [ ] Pas d'index redondant avec un index composite existant
- [ ] Clés étrangères indexées
- [ ] Index inutilisés supprimés (audit régulier)
- [ ] Index fonctionnels pour les filtres sur expression (UPPER, etc.)
- [ ] Index couvrant (covering) envisagé pour les requêtes fréquentes

## Schéma (Merise)
- [ ] Schéma normalisé (pas de redondance de données)
- [ ] Types de données au plus juste (pas de VARCHAR2(4000) inutile)
- [ ] Colonnes `NOT NULL` quand toujours renseignées
- [ ] Clés primaires courtes (réduit la taille des index secondaires)
- [ ] Cardinalités justifiées (pas de tables de jonction inutiles)
- [ ] Dénormalisation documentée et justifiée (lecture dominante)

## PL/SQL
- [ ] `BULK COLLECT` + `FORALL` plutôt que curseur + DML ligne par ligne
- [ ] COMMIT par lots (ni par ligne, ni transaction géante)
- [ ] Exceptions gérées sans annuler la transaction inutilement
- [ ] Packages utilisés pour réduire les allers-retours client↔serveur
- [ ] Pas d'anti-pattern curseur + procédure appelée dans la boucle
- [ ] DDL hors des transactions longues (auto-commit)

## SGBD / Administration
- [ ] Tablespaces en `EXTENT MANAGEMENT LOCAL` + `SEGMENT SPACE MANAGEMENT AUTO` (ASSM)
- [ ] Tablespace temporaire dédié et dimensionné au juste
- [ ] UNDO dimensionné au juste (ni trop petit ni trop grand)
- [ ] Statistiques à jour (`DBMS_STATS`) pour l'optimiseur
- [ ] `EXPLAIN PLAN` vérifié avant/après optimisation
- [ ] Grosses tables partitionnées (partition pruning)
- [ ] `NOLOGGING` pour les opérations massives non critiques
- [ ] Données froides archivées (tablespace read-only) ou purgées
- [ ] `TRUNCATE` plutôt que `DELETE` pour vider une table
- [ ] PCTFREE ajusté au profil d'UPDATE (0-5% si lecture seule)
- [ ] Resource Manager configuré pour plafonner la conso CPU par groupe
- [ ] Shared Server envisagé si nombreuses connexions courtes

## Pratiques avancées
- [ ] `GROUPING SETS` plutôt que `CUBE` quand tous les groupements ne sont pas utiles
- [ ] Colonnes composites `(b,c)` dans ROLLUP/CUBE pour sauter les niveaux inutiles
- [ ] Tables externes pour lire des fichiers sans les charger en base
- [ ] GTT (`GLOBAL TEMPORARY TABLE`) pour les résultats intermédiaires réutilisés
- [ ] Filtres sargables (pas de fonction/wildcard leading sur colonnes indexées)
- [ ] Pas de conversion implicite de type dans les comparaisons
- [ ] `EXISTS (SELECT 1 ...)` plutôt que `IN` / sous-requêtes corrélées

## Impact environnemental à documenter
Pour chaque correction proposée, estimer :
- **I/O disque évités** (moins de blocs lus/écrits)
- **CPU économisé** (moins de context switches, moins de tris)
- **Réseau** (moins d'allers-retours, moins de données transférées)
- **Stockage** (index supprimés, données purgées, types compacts)
