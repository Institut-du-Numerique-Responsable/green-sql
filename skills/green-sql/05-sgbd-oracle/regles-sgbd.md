# Règles SGBD — Administration sobre (Oracle)

Format : **Problème → Règle → Exemple → GAIN (avec statut de preuve) → Source** (DBA Fundamentals I/II).
Ces règles concernent **Oracle** et des versions/éditions précises : ne pas les transposer à d'autres SGBD.

---

### Règle SGBD-1 — Tablespaces en `EXTENT MANAGEMENT LOCAL` + ASSM quand compatible (Oracle)
**Problème** : `DICTIONARY` génère de l'undo à chaque allocation d'extent.
**Règle** : `LOCAL AUTOALLOCATE` + `SEGMENT SPACE MANAGEMENT AUTO` sur les tablespaces compatibles — ASSM ne s'applique pas « partout » ; sous ASSM, `PCTUSED` n'a pas le même rôle.
**Exemple** :
```sql
-- ✅ CREATE TABLESPACE t DATAFILE 't.dbf' SIZE 1G EXTENT MANAGEMENT LOCAL AUTOALLOCATE SEGMENT SPACE MANAGEMENT AUTO;
-- ❌ EXTENT MANAGEMENT DICTIONARY  -- génère de l'undo
```
**GAIN** : zéro undo pour la gestion d'espace (vs DICTIONARY). **Estimé avec hypothèses**.
**Source** : DBA I 8-12 à 8-14, 9-16.

### Règle SGBD-2 — Tablespace temporaire dédié et dimensionné au juste (Oracle)
**Problème** : sans temporary tablespace dédié, les tris peuvent saturer SYSTEM.
**Règle** : `DEFAULT TEMPORARY TABLESPACE` dédié, dimensionné au juste.
**GAIN** : évite la contention sur SYSTEM + gaspillage d'espace. **Estimé avec hypothèses**.
**Source** : DBA I 8-18 à 8-22.

### Règle SGBD-3 — UNDO dimensionné au juste (Oracle)
**Problème** : UNDO trop petit = ORA-01555 (snapshot too old). Trop grand = gaspillage disque.
**Règle** : dimensionner selon le volume de transactions (Automatic Undo Management).
**GAIN** : évite les recalculs coûteux et le gaspillage. **Non mesuré**.
**Source** : DBA I ch.10.

### Règle SGBD-4 — Statistiques à jour, collecte raisonnée (`DBMS_STATS`, Oracle)
**Problème** : statistiques obsolètes → l'optimiseur peut choisir de mauvais plans.
**Règle** : collecter régulièrement avec `method_opt => 'FOR ALL COLUMNS SIZE AUTO'` et `cascade => TRUE` — mais examiner estimation vs réalité, distribution et **coût de la collecte** ; éviter les collectes globales aveugles. Des stats à jour ne garantissent pas qu'un index sera choisi, et un full scan n'est pas nécessairement mauvais.
**GAIN** : meilleurs plans quand les stats reflètent la réalité. **Non mesuré** par défaut.
**Source** : b10736 ch.13/17.

### Règle SGBD-5 — Lire les plans : estimations vs statistiques réelles (Oracle)
**Problème** : optimiser à l'aveugle peut aggraver les perfs.
**Règle** : `EXPLAIN PLAN FOR ...; SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);` fournit des **estimations**. Quand des statistiques réelles de curseur ont été collectées et sont accessibles, les lire avec le bon `SQL_ID`/child (`DBMS_XPLAN.DISPLAY_CURSOR`) — ne pas promettre que `DISPLAY_CURSOR` fournit des mesures sans collecte. Éviter toute dépendance implicite à AWR/Diagnostics Pack.
**GAIN** : identifier les opérations coûteuses (FULL, SORT TEMP, mauvais NESTED LOOPS). **Estimé** (plan) ou **mesuré** (stats runtime) selon la collecte.
**Source** : b10736 ch.18-65 ; Oracle, DBMS_XPLAN.

### Règle SGBD-6 — Partitionnement justifié par des mesures (Oracle)
**Problème** : une grosse table n'exige pas automatiquement un partitionnement.
**Règle** : partitionner par plage (date) ou hash **uniquement avec justification** : pruning observé, maintenance, contraintes de version/édition. Filtrer sur la colonne de partitionnement pour déclencher le pruning.
**GAIN** : partition pruning = seules les partitions utiles lues. **Estimé avec hypothèses** ; mesurer avant/après.
**Source** : b10736 ch.5.

### Règle SGBD-7 — `NOLOGGING` : propriété de table + chargement direct-path, scénario autorisé (Oracle)
**Problème** : le redo log ralentit les chargements massifs.
**Règle** : `INSERT /*+ APPEND */ INTO t NOLOGGING` n'active **pas** le mode NOLOGGING par cette position. Opérations distinctes : `ALTER TABLE staging NOLOGGING;` → chargement direct-path (`INSERT /*+ APPEND */`) → remettre `LOGGING`. Opérations éligibles seulement, redo résiduel, FORCE LOGGING, maintenance d'index, contraintes du direct-path, implications de restauration/standby. Repasser en LOGGING ne recrée pas le redo manquant. Prévoir sauvegarde ou reconstruction. Ne jamais garantir « zéro redo ».
**GAIN** : redo réduit sur les opérations éligibles. **Non mesuré**.
**Source** : DBA II ch.6/19 ; Oracle, logging_clause.

### Règle SGBD-8 — Archives : sauvegarde initiale et stratégie de restauration vérifiées (Oracle)
**Problème** : les données rarement accédées alourdissent les tables actives et les backups.
**Règle** : ne pas annoncer « read-only = exclu des backups ». Une archive exige une **sauvegarde initiale** et une stratégie de restauration vérifiée. `ALTER TABLESPACE archive READ ONLY` ne déplace ni ne purge les données d'une table active ; les économies de sauvegardes dépendent de la stratégie retenue.
**GAIN** : **non mesuré** ; dépend de la politique de sauvegarde.
**Source** : DBA I 8-26.

### Règle SGBD-9 — Limiter les allers-retours applicatifs
**Problème** : N requêtes individuelles = N round-trips réseau + N parsings.
**Règle** : préférer les requêtes qui retournent plusieurs lignes, ou les procédures appelées côté serveur en lot.
**GAIN** : N round-trips → potentiellement 1. **Estimé avec hypothèses**.
**Source** : DBA II ch.5.
