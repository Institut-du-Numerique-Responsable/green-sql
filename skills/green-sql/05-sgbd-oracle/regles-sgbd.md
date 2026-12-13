# Règles SGBD — Administration sobre

Format : **Problème → Règle → Exemple → GAIN → Source** (DBA Fundamentals I/II).

---

### Règle SGBD-1 — Tablespaces en `EXTENT MANAGEMENT LOCAL` + ASSM
**Problème** : `DICTIONARY` génère de l'undo à chaque allocation d'extent.
**Règle** : toujours `LOCAL AUTOALLOCATE` + `SEGMENT SPACE MANAGEMENT AUTO`.
**Exemple** :
```sql
-- ✅ CREATE TABLESPACE t DATAFILE 't.dbf' SIZE 1G EXTENT MANAGEMENT LOCAL AUTOALLOCATE SEGMENT SPACE MANAGEMENT AUTO;
-- ❌ EXTENT MANAGEMENT DICTIONARY  -- génère de l'undo
```
**GAIN** : zéro undo pour la gestion d'espace = moins d'I/O. Blocs plus denses = moins de lectures.
**Source** : DBA I 8-12 à 8-14, 9-16 : *"Changes to the extent bitmaps do not generate undo information."*

### Règle SGBD-2 — Tablespace temporaire dédié et dimensionné au juste
**Problème** : sans temporary tablespace dédié, les tris saturent SYSTEM.
**Règle** : `DEFAULT TEMPORARY TABLESPACE` dédié, dimensionné au juste.
**GAIN** : évite la contention sur SYSTEM + gaspillage d'espace.
**Source** : DBA I 8-18 à 8-22.

### Règle SGBD-3 — UNDO dimensionné au juste
**Problème** : UNDO trop petit = ORA-01555 (snapshot too old). Trop grand = gaspillage disque.
**Règle** : dimensionner selon le volume de transactions (Automatic Undo Management).
**GAIN** : évite les recalculs coûteux (ORA-01555) et le gaspillage.
**Source** : DBA I ch.10 (Sizing an UNDO Tablespace).

### Règle SGBD-4 — Statistiques à jour (`DBMS_STATS`)
**Problème** : statistiques obsolètes → l'optimiseur choisit de mauvais plans (full scans).
**Règle** : `EXEC DBMS_STATS.GATHER_SCHEMA_STATS(...)` régulièrement, avec `method_opt => 'FOR ALL COLUMNS SIZE AUTO'` et `cascade => TRUE`.
**GAIN** : bon plan dès le départ = pas de full scan évitable. *"tables are not analyzed"* = mauvais plans (b10736 24-77).
**Source** : b10736 ch.13/17.

### Règle SGBD-5 — `EXPLAIN PLAN` avant/après toute optimisation
**Problème** : optimiser à l'aveugle peut aggraver les perfs.
**Règle** : toujours mesurer le plan d'exécution avant et après.
**Exemple** :
```sql
EXPLAIN PLAN FOR SELECT ...;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
```
**GAIN** : identifier les opérations coûteuses (FULL, SORT TEMP, mauvais NESTED LOOPS) = cibler la bonne correction. FULL → RANGE SCAN sur 1M lignes = dizaines de Go d'I/O économisés.
**Source** : b10736 ch.18-65.

### Règle SGBD-6 — Partitionner les grosses tables
**Problème** : une requête sur 100M de lignes lit tout même si 1% suffit.
**Règle** : partitionner par plage (date) ou hash ; filtrer sur la colonne de partitionnement pour déclencher le pruning.
**GAIN** : partition pruning = seules les partitions utiles lues. *"dramatically reduces the amount of data retrieved from disk"* (b10736 5-18).
**Source** : b10736 ch.5.

### Règle SGBD-7 — `NOLOGGING` pour opérations massives non critiques
**Problème** : le redo log ralentit les chargements massifs.
**Règle** : `INSERT /*+ APPEND */ ... NOLOGGING` ou `CREATE TABLE ... NOLOGGING` pour données reconstructibles (staging, index).
**GAIN** : zéro redo = I/O disque économisé sur les gros volumes (plusieurs Go de redo évités sur 10M de lignes).
**Source** : DBA II ch.6/19.

### Règle SGBD-8 — Archiver/purger les données froides en tablespace read-only
**Problème** : les données rarement accédées polluent les tables actives et les backups.
**Règle** : `ALTER TABLESPACE archive READ ONLY;` pour les données froides.
**GAIN** : zéro redo, exclu des backups réguliers (stockage backup économisé), I/O de lecture réduit sur les tables actives.
**Source** : DBA I 8-26.

### Règle SGBD-9 — Limiter les allers-retours applicatifs
**Problème** : N requêtes individuelles = N round-trips réseau + N parsings.
**Règle** : préférer les requêtes qui retournent plusieurs lignes, ou les procédures stockées côté serveur.
**GAIN** : N round-trips → 1. Latence réseau et CPU de parsing divisés par N.
**Source** : DBA II ch.5 (Shared Server).
