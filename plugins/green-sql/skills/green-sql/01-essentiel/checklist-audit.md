# Checklist d'audit écoconception SQL / SGBD

À cocher lors de la revue d'un code ou d'un schéma. Chaque point non
respecté n'implique pas automatiquement une consommation excessive :
justifier ou corriger, et classer chaque gain (mesuré / estimé / non mesuré).

## Requêtes SQL
- [ ] Pas de requête par ligne affichée ou traitée (N+1, ORM) : requête ensembliste ou lot
- [ ] Pagination par clé (keyset) plutôt qu'OFFSET profond, ordre stable
- [ ] Recherche à joker en tête (`LIKE '%x%'`) traitée par un index plein texte/trigramme ou revue avec le métier
- [ ] Colonnes utiles projetées (`SELECT *` seulement si intentionnel)
- [ ] Test d'existence avec `EXISTS (SELECT 1 ...)`, plan comparé avec `IN`
- [ ] `WITH` (CTE) pour factoriser — sans supposer un calcul unique garanti
- [ ] Pas de sous-requête scalaire remplacée par INNER JOIN sans vérification des lignes sans correspondance (préférer LEFT JOIN sous unicité prouvée)
- [ ] `UNION ALL` plutôt que `UNION` si la multiplicité le permet
- [ ] `WHERE` avant `HAVING` (filtrer tôt)
- [ ] `ORDER BY` justifié sur le plan métier (ordre et pagination stables préservés)
- [ ] Fonctions analytiques plutôt que sous-requêtes corrélées, coût de fenêtre vérifié
- [ ] `MERGE` avec unicité/concurrence/dialecte vérifiés
- [ ] INSERT multitable plutôt que plusieurs INSERT...SELECT (ETL)
- [ ] Filtres sargables (intervalle semi-ouvert sur les dates : `>= début AND < début suivant`)

## Index
- [ ] Chaque index a une justification vérifiable (sélectivité du prédicat, contrainte, requête couvrante)
- [ ] Pas de DROP/REBUILD automatique depuis une simple absence dans les statistiques
- [ ] Pas d'index en double avec un index composite existant (FK déjà couverte)
- [ ] Index fonctionnel pour les égalités sur expression (pas pour `LIKE '%...%'`)
- [ ] Index couvrant envisagé, coût en écriture/stockage intégré

## Schéma (Merise)
- [ ] Politique de rétention/purge définie (durée légale, archivage, suppression vérifiée)
- [ ] Redondance accidentelle éliminée ; instantanés métier préservés
- [ ] Types de données au plus juste (VARCHAR2/NUMBER de longueur variable : pas d'économie physique automatique)
- [ ] `NOT NULL` quand la donnée est obligatoire sur le plan métier
- [ ] Clés primaires compactes (effet selon l'organisation de table : heap/IOT)
- [ ] Dénormalisation justifiée par la charge, pas par un seuil universel

## PL/SQL
- [ ] `BULK COLLECT` borné (`LIMIT`) + `FORALL`, dernier lot partiel traité, arrêt sur collection vide
- [ ] Frontière de commit définie par le contrat métier (pas de COMMIT toutes les N lignes imposé)
- [ ] Exceptions : propagation et frontières transactionnelles documentées, erreurs non masquées
- [ ] Appels client/serveur regroupés en lot quand pertinent
- [ ] Pas d'anti-pattern curseur + procédure appelée dans la boucle (préférer l'ensembliste)
- [ ] DDL hors des transactions longues

## SGBD / Administration (Oracle, versions précisées)
- [ ] Tablespaces en `EXTENT MANAGEMENT LOCAL` + ASSM quand compatible
- [ ] Tablespace temporaire dédié et dimensionné au juste
- [ ] UNDO dimensionné au juste
- [ ] Statistiques à jour, collecte raisonnée (`DBMS_STATS`)
- [ ] Plan estimé (EXPLAIN PLAN) distingué du plan réellement exécuté (stats runtime)
- [ ] Partitionnement justifié par des mesures (pruning observé)
- [ ] `NOLOGGING` : propriété de table + direct-path, scénario autorisé, restauration prévue
- [ ] Archives : sauvegarde initiale et stratégie de restauration vérifiées
- [ ] `TRUNCATE` utilisé uniquement après vérification FK/droits/autorisation
- [ ] PCTFREE ajusté à la croissance réelle (Oracle)
- [ ] Resource Manager : mécanisme de la version cible documenté
- [ ] Shared Server envisagé si nombreuses connexions courtes (PGA/UGA/SGA distingués)

## SGBD open source (PostgreSQL, MySQL/MariaDB, SQLite)
- [ ] Plan réellement exécuté lu (`EXPLAIN ANALYZE` PostgreSQL, `EXPLAIN FORMAT=JSON` MySQL 8) sur environnement de test autorisé
- [ ] Index partiels/couvrants envisagés quand le prédicat est stable (PostgreSQL)
- [ ] `ANALYZE TABLE` après chargements massifs significatifs (MySQL/MariaDB)
- [ ] Frontière de commit selon le contrat métier (pas de nombre fixe)
- [ ] SQLite utilisé uniquement pour illustrer une propriété relationnelle, jamais pour valider un plan Oracle/PL/SQL
- [ ] Requêtes au coût cumulé le plus élevé identifiées (`pg_stat_statements`, `events_statements_summary_by_digest`)
- [ ] PostgreSQL : lignes mortes et autovacuum surveillés, aucune transaction longue ne bloque le nettoyage
- [ ] MySQL/InnoDB : clé primaire courte, poids reporté sur chaque index secondaire vérifié
- [ ] SQLite : écritures en série regroupées dans une transaction

## SQL Server
- [ ] Plan réel et lectures lus (`SET STATISTICS IO, TIME`) sur environnement de test autorisé
- [ ] Requêtes au coût cumulé le plus élevé identifiées (Query Store)
- [ ] Paramètres du type exact de la colonne (pas de `CONVERT_IMPLICIT` sur la colonne)
- [ ] SQL dynamique paramétré avec `sp_executesql`
- [ ] `SET NOCOUNT ON` dans les procédures qui n'ont pas besoin du compte de lignes
- [ ] Index manquants et inutilisés traités comme des pistes, vérifiés sur la charge réelle
- [ ] Aucun `NOLOCK` posé pour accélérer une requête
- [ ] Fonctions scalaires et variables de table vérifiées selon le niveau de compatibilité
- [ ] Pas de reconstruction d'index planifiée sans mesure

## Mainframe (Db2 for z/OS, COBOL/CICS/IMS)
- [ ] `RUNSTATS` ciblé (HISTOGRAM si distribution skewed), collecte raisonnée
- [ ] Plan lu via EXPLAIN / PLAN_TABLE ; plan estimé distingué des mesures réelles
- [ ] Variables hôtes (bind) avec types cohérents pour partager le plan
- [ ] Pagination par clé (keyset) préférée à l'OFFSET profond ; ordre stable documenté
- [ ] `FETCH FIRST n` (limite) vs `OPTIMIZE FOR n` (objectif) distingués
- [ ] Niveau d'isolation choisi selon la cohérence requise (jamais `WITH UR` par défaut)
- [ ] Compatibilité vérifiée via APPLCOMPAT / niveau de fonctions, pas le seul n° de version
- [ ] Curseur `WITH HOLD` choisi selon le contrat ; impact sur les verrous documenté
- [ ] COBOL : rowsets bornés, dernier rowset partiel traité via SQLERRD(3)/SQLCA, indicateurs NULL testés
- [ ] CICS/IMS : syncpoint du gestionnaire de transaction (pas `EXEC SQL COMMIT` systématique)
- [ ] Reprise batch idempotente (checkpoint cohérent, pas de lot marqué fait avant durabilité)
- [ ] Coût aussi mesuré en temps CPU et GETPAGE (pas seulement en temps de réponse ; GETPAGE ≠ lecture disque ; MSU pour la facturation)

## Pratiques avancées
- [ ] `GROUPING SETS` ciblé plutôt que `CUBE` quand tous les groupements ne servent pas
- [ ] Colonnes composites `(b,c)` dans ROLLUP/CUBE pour sauter les niveaux inutiles
- [ ] Tables externes pour lire des fichiers (lectures réelles comptabilisées)
- [ ] GTT pour résultats intermédiaires (coût de population et nettoyage pris en compte)
- [ ] Pas de conversion implicite de type (binds typés, prédicats du plan inspectés)
- [ ] `NOT IN` vs `NOT EXISTS` : non équivalents en présence de NULL

## Preuve des gains
Pour chaque correction proposée, classer le gain :
- **mesuré** (données avant/après, protocole documenté)
- **estimé avec hypothèses** (hypothèses explicitées)
- **non mesuré** (protocole de mesure proposé, aucun chiffre inventé)

Distinguer : latence, CPU, lectures logiques/physiques, écritures, volume réseau,
mémoire maximale, stockage, temps de maintenance. Ne pas convertir octets/ms
en kWh/CO₂ sans modèle documenté.
