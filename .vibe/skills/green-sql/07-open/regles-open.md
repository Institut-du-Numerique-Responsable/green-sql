# Règles SGBD open source — PostgreSQL, MySQL/MariaDB, SQLite

Format : **Problème → Règle → Exemple → GAIN (avec statut de preuve) → Source**.
Ces règles concernent des moteurs **open source** ; ne pas transposer de recommandations
Oracle (PL/SQL, ASSM, `DBMS_STATS`, `CONNECT BY`) vers ces moteurs, ni l'inverse.

---

### OPEN-1 — Lire le plan réellement exécuté, pas seulement estimé (PostgreSQL)
**Problème** : `EXPLAIN` seul donne des estimations ; optimiser sur des estimations peut aggraver les perfs.
**Règle** : utiliser `EXPLAIN (ANALYZE, BUFFERS)` sur un environnement de **test autorisé** — `ANALYZE` exécute réellement la requête (une SELECT peut appeler des fonctions à effets de bord ; pour un DML, encadrer par `BEGIN; ... ROLLBACK;`). Comparer boucles, blocs lus (shared hit/read) et temps réel.
**GAIN** : **mesuré** si exécuté sur données réelles avec protocole avant/après ; sinon non mesuré.
**Source** : PostgreSQL, EXPLAIN — https://www.postgresql.org/docs/current/sql-explain.html

### OPEN-2 — Index partiels et couvrants (PostgreSQL)
**Problème** : un index classique couvre toute la table, y compris les lignes jamais filtrées.
**Règle** : créer un index **partiel** (`CREATE INDEX ... WHERE <prédicat fréquent>`) ou couvrant (`INCLUDE (...)`, PostgreSQL ≥ 11) quand le prédicat est stable. Vérifier que la requête correspond bien au prédicat partiel.
**Exemple** :
```sql
-- ✅ CREATE INDEX idx_orders_pending ON orders (created_at) WHERE status = 'pending';
--    sert : SELECT ... FROM orders WHERE status = 'pending' ORDER BY created_at;
```
**GAIN** : index plus petit = moins de stockage, écritures et lectures d'index. **Estimé avec hypothèses**.
**Source** : PostgreSQL, index partiels et INCLUDE — https://www.postgresql.org/docs/current/indexes-partial.html

### OPEN-3 — `EXPLAIN ANALYZE` et statistiques à jour (MySQL/MariaDB)
**Problème** : statistiques obsolètes → mauvais choix de plan (full scan au lieu d'index).
**Règle** : `ANALYZE TABLE t;` après des chargements massifs significatifs ; lire le plan estimé avec `EXPLAIN FORMAT=JSON` (MySQL 8) et le plan exécuté avec `EXPLAIN ANALYZE` (MySQL ≥ 8.0.18) ou `ANALYZE <requête>` (MariaDB), sur un environnement de test autorisé : les deux exécutent la requête. Ne pas lancer de collecte globale aveugle.
**GAIN** : meilleur plan quand les stats reflètent la réalité. **Non mesuré** par défaut.
**Source** : MySQL/MariaDB, ANALYZE TABLE — https://dev.mysql.com/doc/refman/8.0/en/analyze-table.html

### OPEN-6 — Requêtes ensemblistes et CTE (tous moteurs open source)
**Problème** : traiter ligne par ligne côté applicatif multiplie les allers-retours.
**Règle** : préférer `INSERT ... SELECT`, `UPDATE ... FROM` (PostgreSQL) ou les CTE ; en MySQL 8, les CTE peuvent être matérialisées ou fusionnées selon le plan — vérifier avec `EXPLAIN`. Ne pas supposer qu'une CTE est toujours calculée une seule fois.
**GAIN** : potentiellement moins d'allers-retours et de re-scans. **Non mesuré** par défaut.
**Source** : PostgreSQL, MySQL — documentation officielle des CTE et du planificateur.

### OPEN-7 — SQLite : propriétés relationnelles seulement, jamais de plan Oracle/PLSQL
**Problème** : utiliser SQLite pour "valider" des recommandations Oracle ou du PL/SQL est une erreur de méthode.
**Règle** : SQLite peut illustrer une **propriété relationnelle** (perte de lignes d'un INNER JOIN, NULL et NOT IN, multiplicité d'un UNION). Il ne valide jamais un plan Oracle ni du PL/SQL. Toujours le dire explicitement.
**GAIN** : rigueur méthodologique, pas un gain chiffré.
**Source** : principe de validation (docs/measurement.md).

### OPEN-8 — Repérer les requêtes au coût cumulé le plus élevé (PostgreSQL, MySQL)
**Problème** : sans statistiques d'exécution, l'audit vise la requête la plus lente à l'unité, pas celle qui coûte le plus au total (fréquence × coût).
**Règle** : lire, sans rien modifier, les statistiques cumulées par requête normalisée. PostgreSQL : `pg_stat_statements` (`calls`, `total_exec_time`, nommé `total_time` avant la version 13, `rows`, `shared_blks_read`). MySQL : `performance_schema.events_statements_summary_by_digest` (`COUNT_STAR`, `SUM_TIMER_WAIT`). Trier par coût total et noter la période couverte depuis la dernière remise à zéro. `pg_stat_statements` est une extension à précharger : si elle manque, proposer son activation sans l'installer pendant un audit.
**GAIN** : la fréquence d'exécution devient **mesurée** au lieu d'estimée, et le classement par impact (`SKILL.md`, section 3) repose sur des données.
**Source** : PostgreSQL, pg_stat_statements — https://www.postgresql.org/docs/current/pgstatstatements.html ; MySQL, Statement Summary Tables — https://dev.mysql.com/doc/refman/8.4/en/performance-schema-statement-summary-tables.html

### OPEN-9 — Lignes mortes et nettoyage (PostgreSQL)
**Problème** : chaque `UPDATE` ou `DELETE` laisse une version morte de la ligne. Tant que VACUUM ne l'a pas nettoyée, elle occupe la table et ses index, et les parcours la lisent.
**Règle** : sur les tables très modifiées, lire `pg_stat_user_tables` (`n_dead_tup`, `n_live_tup`, `last_autovacuum`). Chercher ce qui retarde le nettoyage : une transaction longue, ou un réglage d'autovacuum trop lâche pour la table. Proposer un réglage par table plutôt qu'un `VACUUM FULL`, qui réécrit la table sous verrou exclusif et ne s'exécute jamais pendant un audit. Un VACUUM simple rend l'espace réutilisable dans la table ; il le rend rarement au système de fichiers.
**GAIN** : pages lues et stockage réduits sur les tables concernées. **Non mesuré** par défaut ; mesurer la taille de la table et les lignes mortes avant/après.
**Source** : PostgreSQL, Routine Vacuuming — https://www.postgresql.org/docs/current/routine-vacuuming.html ; Cumulative Statistics System — https://www.postgresql.org/docs/current/monitoring-stats.html

### OPEN-10 — Clé primaire courte sous InnoDB (MySQL/MariaDB)
**Problème** : InnoDB range la table selon sa clé primaire (index clusterisé), et chaque enregistrement d'index secondaire contient les colonnes de cette clé. Une clé primaire longue grossit tous les index secondaires.
**Règle** : garder une clé primaire courte sur les tables qui portent plusieurs index secondaires (voir SCH-5 pour les UUID). Changer une clé primaire reconstruit la table : proposer le changement et le mesurer sur une copie, sans rien exécuter pendant un audit.
**GAIN** : index secondaires plus petits. **Estimé avec hypothèses** : taille de la clé × nombre de lignes × nombre d'index secondaires.
**Source** : MySQL, Clustered and Secondary Indexes — https://dev.mysql.com/doc/refman/8.4/en/innodb-index-types.html

### OPEN-11 — SQLite : regrouper les écritures dans une transaction
**Problème** : hors transaction explicite, chaque instruction d'écriture forme sa propre transaction, et SQLite attend que les données soient sur le disque avant de la terminer. N `INSERT` isolés coûtent N synchronisations disque.
**Règle** : entourer les écritures en série de `BEGIN` … `COMMIT`, la frontière suivant le contrat métier (GEN-7). Le mode WAL (`PRAGMA journal_mode=WAL`) laisse les lecteurs travailler pendant une écriture ; ce réglage persiste dans le fichier : le proposer, ne pas le changer pendant un audit. Lire le plan avec `EXPLAIN QUERY PLAN`.
**GAIN** : N synchronisations disque → 1 par transaction. **Estimé avec hypothèses** ; mesurer la durée d'un lot avant/après.
**Source** : SQLite, FAQ « INSERT is really slow » — https://www.sqlite.org/faq.html#q19 ; Write-Ahead Logging — https://www.sqlite.org/wal.html ; EXPLAIN QUERY PLAN — https://www.sqlite.org/eqp.html
