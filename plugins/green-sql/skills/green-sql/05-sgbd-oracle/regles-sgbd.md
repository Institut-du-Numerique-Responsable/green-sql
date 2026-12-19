# Règles SGBD — Administration sobre (Oracle)

Format : **Problème → Règle → Exemple → GAIN (avec statut de preuve) → Source** (DBA Fundamentals I/II).
Ces règles concernent **Oracle** et des versions/éditions précises : ne pas les transposer à d'autres SGBD.

---

### Règle SGBD-1 — Tablespaces en `EXTENT MANAGEMENT LOCAL` + ASSM quand compatible (Oracle)
**Problème** : un tablespace `DICTIONARY` peut déclencher des opérations récursives sur le dictionnaire à chaque allocation d'extent ; la gestion manuelle de l'espace des segments (free lists) crée de la contention en INSERT concurrents.
**Règle** : vérifier d'abord l'état réel (`SELECT tablespace_name, extent_management, segment_space_management FROM dba_tablespaces`). Les bases créées avec les réglages par défaut récents sont déjà en LOCAL : la règle ne concerne que les tablespaces encore en `DICTIONARY` ou en `MANUAL`. Créer les tablespaces concernés en `LOCAL AUTOALLOCATE` + `SEGMENT SPACE MANAGEMENT AUTO`. ASSM concerne les objets et tablespaces compatibles : ne pas le prescrire « partout » ni le transposer à d'autres moteurs. Sous ASSM, `PCTUSED` n'a pas le même rôle.
**Exemple** :
```sql
-- ✅ CREATE TABLESPACE app DATAFILE 'app.dbf' SIZE 1G
--      EXTENT MANAGEMENT LOCAL AUTOALLOCATE
--      SEGMENT SPACE MANAGEMENT AUTO;
-- ❌ EXTENT MANAGEMENT DICTIONARY  -- opérations récursives sur le dictionnaire
```
**GAIN** : pas d'opérations récursives sur le dictionnaire pour gérer l'espace (vs DICTIONARY) ; meilleure concurrence en INSERT sous ASSM. **Estimé avec hypothèses** : dépend de la charge concurrente.
**Source** : DBA I 8-12 à 8-14, 9-16 à 9-18 ; Oracle 19c, Logical Storage Structures — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/logical-storage-structures.html ; Oracle 19c, Managing Tablespaces — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-tablespaces.html

### Règle SGBD-2 — Tablespace temporaire dédié et dimensionné au juste (Oracle)
**Problème** : sur une base ancienne dont SYSTEM est géré par dictionnaire, les tris sans tablespace temporaire dédié peuvent saturer SYSTEM. Quand SYSTEM est géré localement, Oracle impose un tablespace temporaire par défaut : le sujet devient son dimensionnement.
**Règle** : `DEFAULT TEMPORARY TABLESPACE` dédié, dimensionné au juste. Vérifier d'abord l'existant (`SELECT property_value FROM database_properties WHERE property_name = 'DEFAULT_TEMP_TABLESPACE'`) : si la base en a déjà un, examiner surtout son dimensionnement et les débordements de tri.
**GAIN** : évite la contention sur SYSTEM + gaspillage d'espace. **Estimé avec hypothèses**.
**Source** : DBA I 8-18 à 8-22 ; Oracle 19c, Logical Storage Structures — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/logical-storage-structures.html ; Oracle 19c, Managing Tablespaces — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-tablespaces.html

### Règle SGBD-3 — UNDO dimensionné au juste (Oracle)
**Problème** : UNDO trop petit = ORA-01555 (snapshot too old). Trop grand = gaspillage disque.
**Règle** : dimensionner selon le volume de transactions (Automatic Undo Management).
**GAIN** : évite les recalculs coûteux et le gaspillage. **Non mesuré**.
**Source** : DBA I ch.10 ; Oracle 19c, Managing Undo — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-undo.html

### Règle SGBD-4 — Statistiques à jour, collecte raisonnée (`DBMS_STATS`, Oracle)
**Problème** : sans statistiques, ou avec des statistiques obsolètes, l'optimiseur devine la cardinalité et peut choisir de mauvais plans.
**Règle** : collecter avec `method_opt => 'FOR ALL COLUMNS SIZE AUTO'` (histogrammes selon la distribution) et `cascade => TRUE`, mais examiner estimation vs réalité, distribution et **coût de la collecte** ; éviter les collectes globales aveugles. Des stats à jour ne garantissent pas qu'un index sera choisi, et un full scan n'est pas nécessairement mauvais.
**GAIN** : meilleurs plans quand les stats reflètent la réalité. **Non mesuré** par défaut.
**Source** : b10736 ch.13/17 ; Oracle 19c, Gathering Optimizer Statistics — https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/gathering-optimizer-statistics.html ; Oracle 19c, DBMS_STATS — https://docs.oracle.com/en/database/oracle/oracle-database/19/arpls/DBMS_STATS.html

### Règle SGBD-5 — Lire les plans : estimations vs statistiques réelles (Oracle)
**Problème** : optimiser à l'aveugle peut aggraver les perfs.
**Règle** : `EXPLAIN PLAN FOR ...; SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);` fournit des **estimations**. Quand des statistiques réelles de curseur ont été collectées et sont accessibles, les lire avec le bon `SQL_ID`/child (`DBMS_XPLAN.DISPLAY_CURSOR`) — ne pas promettre que `DISPLAY_CURSOR` fournit des mesures sans collecte. Éviter toute dépendance implicite à AWR/Diagnostics Pack.
**GAIN** : identifier les opérations coûteuses (FULL, SORT TEMP, mauvais NESTED LOOPS). **Estimé** (plan) ou **mesuré** (stats runtime) selon la collecte.
**Source** : b10736 ch.18-65 ; Oracle, DBMS_XPLAN ; Oracle 19c, DBMS_XPLAN — https://docs.oracle.com/en/database/oracle/oracle-database/19/arpls/DBMS_XPLAN.html ; Oracle 19c, Explaining and Displaying Execution Plans — https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/generating-and-displaying-execution-plans.html

### Règle SGBD-6 — Partitionnement justifié par des mesures (Oracle)
**Problème** : une grosse table n'exige pas automatiquement un partitionnement.
**Règle** : partitionner par plage (date) ou hash **uniquement avec justification** : pruning observé, maintenance, contraintes de version/édition. Filtrer sur la colonne de partitionnement pour déclencher le pruning.
**GAIN** : partition pruning = seules les partitions utiles lues. **Estimé avec hypothèses** ; mesurer avant/après.
**Source** : b10736 ch.5 ; Oracle 19c, Partitioning Concepts — https://docs.oracle.com/en/database/oracle/oracle-database/19/vldbg/partition-concepts.html ; Oracle 19c, Partition Pruning — https://docs.oracle.com/en/database/oracle/oracle-database/19/vldbg/partition-pruning.html

### Règle SGBD-7 — `NOLOGGING` : propriété de table + chargement direct-path, scénario autorisé (Oracle)
**Problème** : un INSERT classique cherche des blocs libres et génère du redo ; le redo ralentit les chargements massifs de staging.
**Règle** : pour un chargement massif **autorisé**, trois opérations distinctes : poser la propriété de table (`ALTER TABLE staging NOLOGGING;`), charger en direct-path (`INSERT /*+ APPEND */ INTO staging SELECT ...;`), puis restaurer la politique de journalisation convenue (`LOGGING`). Le COMMIT appartient au contrat du chargement. `INSERT /*+ APPEND */ INTO t NOLOGGING SELECT ...` n'active **pas** NOLOGGING : à cette position, le mot est lu comme un alias de table. Seules les opérations éligibles échappent au redo ; il reste du redo résiduel (index, dictionnaire), et `FORCE LOGGING` l'annule. Vérifier les contraintes du direct-path et les implications de restauration et de standby. Repasser en LOGGING ne recrée pas le redo manquant : prévoir sauvegarde ou reconstruction selon la politique de reprise. Ne jamais garantir « zéro redo » ; l'absence de criticité des données ne suffit pas comme condition.
**GAIN** : redo réduit sur les opérations éligibles. **Non mesuré**.
**Source** : DBA II ch.6/19, 19-4/19-5 ; Oracle, logging_clause ; Oracle 19c, logging_clause — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/logging_clause.html ; Oracle 19c, Managing Tables — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-tables.html

### Règle SGBD-8 — Archives : sauvegarde initiale et stratégie de restauration vérifiées (Oracle)
**Problème** : les données rarement accédées alourdissent les tables actives et les backups.
**Règle** : une archive exige une **sauvegarde initiale**, faite après le passage en lecture seule, et une stratégie de restauration vérifiée. Sans elles, garder le tablespace dans les sauvegardes régulières. `ALTER TABLESPACE archive READ ONLY` ne déplace ni ne purge les données d'une table active ; les économies de sauvegardes dépendent de la stratégie retenue.
**GAIN** : **non mesuré** ; dépend de la politique de sauvegarde.
**Source** : DBA I 8-26 ; Oracle 19c, Managing Tablespaces — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-tablespaces.html

