# Optimisations spécifiques Oracle

Format : **Problème → Règle → Exemple → GAIN → Source**.

---

### OR-1 — Partition pruning : filtrer sur la colonne de partitionnement SANS fonction
**Problème** : `WHERE EXTRACT(YEAR FROM date) = 2026` = full scan de toutes les partitions.
**Règle** : `WHERE date BETWEEN DATE '2026-01-01' AND DATE '2026-12-31'` → pruning.
**GAIN** : seules les partitions 2026 lues au lieu de toutes. Sur 10 ans de données : 90% d'I/O économisé.
**Source** : b10736 5-18 : *"Partition pruning dramatically reduces the amount of data retrieved from disk."*

### OR-2 — Hints : dernier recours pour forcer un plan sobre
**Problème** : l'optimiseur se trompe parfois (stats manquantes, skew).
**Règle** : `/*+ APPEND */`, `/*+ PARALLEL(t,n) */`, `/*+ FIRST_ROWS(n) */`, `/*+ LEADING(...) */`, `/*+ USE_NL/USE_HASH */` — mais préférer des stats à jour.
**GAIN** : dépend du hint. FIRST_ROWS(20) sur écran web = réponse rapide, moins de ressources maintenues ouvertes.
**Source** : b10736 ch.18/24.

### OR-3 — Direct-path INSERT : `APPEND` + `NOLOGGING`
**Problème** : INSERT classique cherche un bloc libre (free list) + génère du redo.
**Règle** : `INSERT /*+ APPEND */ INTO t NOLOGGING SELECT ...;` pour chargements massifs de données reconstructibles.
**GAIN** : pas de parcours de free list + zéro redo = I/O disque massivement réduit sur 10M de lignes (plusieurs Go de redo évités).
**Source** : DBA II 19-4/19-5 : *"All data loaded using direct-load insert is loaded above the high-water mark."*

### OR-4 — Query Rewrite / Vues matérialisées
**Problème** : recalculer une agrégation coûteuse à chaque requête.
**Règle** : MV avec `ENABLE QUERY REWRITE`, contraintes `ENABLE VALIDATE`, `REFRESH FAST` + PCT.
**GAIN** : agrégat calculé 1× au refresh au lieu de N× par les requêtes. 100 requêtes/jour sur 100M lignes → I/O ÷ 100.
**Source** : b10736 ch.18.

### OR-5 — Statistiques + histograms (`DBMS_STATS`)
**Problème** : sans stats, l'optimiseur devine la cardinalité → mauvais plan (full scan).
**Règle** : `GATHER_TABLE_STATS(..., method_opt => 'FOR ALL COLUMNS SIZE AUTO', cascade => TRUE)` régulièrement.
**GAIN** : bon plan dès le départ. *"tables are not analyzed"* = full scans (b10736 24-77).
**Source** : b10736 ch.13/17.

### OR-6 — `EXPLAIN PLAN` systématique avant/après
**Problème** : optimiser à l'aveugle peut aggraver.
**Règle** : `EXPLAIN PLAN FOR ...; SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);`
**GAIN** : identifier FULL/SORT TEMP/mauvais NESTED LOOPS. FULL→RANGE SCAN sur 1M lignes = dizaines de Go d'I/O économisés.
**Source** : b10736 18-65.

### OR-7 — Bind variables plutôt que littéraux
**Problème** : `WHERE empno = 100` puis `= 200` = 2 hard parses (CPU shared pool).
**Règle** : `WHERE empno = :v_id` → 1 curseur parsé, réutilisé (soft parse).
**GAIN** : N hard parses → 1. Sur 10k requêtes/min : CPU de parsing ÷ 10 000.
**Source** : DBA I ch.5 : *"the text, schema, and bind variables must be exactly the same"* pour partager le curseur.

### OR-8 — `FIRST_ROWS(n)` pour écrans interactifs
**Problème** : `ALL_ROWS` (défaut) optimise le temps total, pas la première réponse.
**Règle** : `SELECT /*+ FIRST_ROWS(20) */ ...` pour les écrans paginés.
**GAIN** : plan qui retourne vite les 20 premières lignes (nested loop + index) vs calcul complet. Moins de ressources maintenues ouvertes.
**Source** : b10736 24-88 : *"optimize the query to return n rows in the shortest amount of time."*

### OR-9 — Index partitionnés LOCAL
**Problème** : index global = scan de tout l'index même si 1 partition de table suffit.
**Règle** : `CREATE INDEX ... LOCAL;` (index local partitionné).
**GAIN** : pruning aussi sur l'index = moins d'I/O index. *"eliminates index partitions even when table partitions cannot be eliminated"* (b10736 5-19).
**Source** : b10736 ch.5.

### OR-10 — Dynamic sampling ponctuel
**Problème** : table non analysée, requête ponctuelle.
**Règle** : `ALTER SESSION SET OPTIMIZER_DYNAMIC_SAMPLING = 4;` (moins éco que des stats complètes).
**GAIN** : estimation rapide sans full analyze. Préférer `DBMS_STATS` pour le long terme.
**Source** : b10736 24-88.

### OR-11 — `NOLOGGING` au niveau table de staging
**Problème** : redo log ralentit les batchs de staging.
**Règle** : `ALTER TABLE staging NOLOGGING;` avant le batch, remettre `LOGGING` après.
**GAIN** : zéro redo pendant le batch = I/O disque économisé. *"set NOLOGGING before the load and reset to LOGGING once completed"* (DBA II 19-5).
**Source** : DBA II ch.19.
