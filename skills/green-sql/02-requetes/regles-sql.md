# Règles SQL — Requêtes sobres

Format : **Problème → Règle → Exemple (❌→✅) → GAIN → Source**.

---

### Règle SQL-1 — `EXISTS (SELECT 1 ...)` plutôt que `IN`
**Problème** : `IN` évalue toute la sous-requête ; `EXISTS` s'arrête au premier match.
**Règle** : pour un test d'existence, utiliser `EXISTS` avec `SELECT 1` (constante, pas de colonne).
**Exemple** :
```sql
-- ❌ WHERE e.id IN (SELECT id FROM dept)        -- évalue tout
-- ❌ WHERE EXISTS (SELECT d.id FROM dept ...)     -- lit une colonne inutile
-- ✅ WHERE EXISTS (SELECT 1 FROM dept d WHERE d.id = e.dept_id)
```
**GAIN** : arrêt précoce = I/O et CPU réduits. N lignes externes → ~1 probe par match au lieu de N exécutions complètes.
**Source** : Advanced SQL V1 4-19 : *"it is faster to select a constant than a column... more efficient than using the IN operator."*

### Règle SQL-2 — `WITH` clause pour factoriser
**Problème** : un bloc coûteux répété est recalculé à chaque occurrence.
**Règle** : déclarer le bloc dans un `WITH` pour qu'il ne soit évalué qu'une fois.
**Exemple** :
```sql
-- ✅ WITH agg AS (SELECT deptno, SUM(sal) s FROM emp GROUP BY deptno)
--    SELECT * FROM agg WHERE s > (SELECT AVG(s) FROM agg);
```
**GAIN** : 2 évaluations → 1. CPU et I/O temporaire divisés par le nombre d'occurrences.
**Source** : Advanced SQL V1 4-26 : *"Evaluates a clause only once... enhancing performance."*

### Règle SQL-3 — Jointure plutôt que sous-requête corrélée
**Problème** : une sous-requête corrélée s'exécute une fois PAR ligne de la table externe.
**Règle** : remplacer par une jointure quand la sémantique le permet.
**Exemple** :
```sql
-- ❌ SELECT last_name, (SELECT d.name FROM dept d WHERE d.id = e.dept_id) FROM emp e;
-- ✅ SELECT e.last_name, d.name FROM emp e JOIN dept d ON d.id = e.dept_id;
```
**GAIN** : N exécutions de sous-requête → 1 jointure. Sur 100k employés : 100k probes → 1 parcours.
**Source** : SQL Avancé ch.3 (mécanisme ligne par ligne des sous-requêtes corrélées).

### Règle SQL-4 — `UNION ALL` plutôt que `UNION`
**Problème** : `UNION` trie et dédoublonne le résultat entier.
**Règle** : utiliser `UNION ALL` si les doublons sont impossibles ou acceptables.
**GAIN** : suppression d'un tri + hash de dédoublonnage sur tout le résultat (CPU + I/O temporaire).
**Source** : SQL Avancé ch.4.2.

### Règle SQL-5 — Lister les colonnes, jamais `SELECT *`
**Problème** : `SELECT *` lit toutes les colonnes, y compris BLOB/CLOB/JSON, même inutiles.
**Règle** : ne sélectionner que les colonnes réellement utilisées.
**GAIN** : I/O disque, bande passante réseau et mémoire client réduits proportionnellement. Une colonne BLOB de 1 Mo × 10k lignes = 10 Go évités.
**Source** : principe fondamental.

### Règle SQL-6 — Filtrer tôt : `WHERE` avant `HAVING`
**Problème** : `HAVING` filtre après agrégation (sur les groupes), `WHERE` filtre avant (sur les lignes).
**Règle** : mettre les filtres sur lignes individuelles dans `WHERE`, réserver `HAVING` aux filtres sur agrégats.
**GAIN** : moins de lignes à agréger = moins de CPU et de mémoire temporaire.
**Source** : principe SQL standard.

### Règle SQL-7 — Fonctions analytiques plutôt qu'auto-jointures
**Problème** : calculer un rang/moyenne par département via sous-requête corrélée = N exécutions.
**Règle** : utiliser `OVER (PARTITION BY ...)` pour les calculs de fenêtre.
**Exemple** :
```sql
-- ❌ sous-requête corrélée AVG par dept (N exécutions)
-- ✅ SELECT e.*, AVG(sal) OVER (PARTITION BY deptno) FROM emp e;  -- 1 passe
```
**GAIN** : 1 scan de la table au lieu de N. Fonctions : `RANK()`, `ROW_NUMBER()`, `LAG()`, `LEAD()`, `SUM() OVER()`.
**Source** : SQL Avancé ch.1.3.

### Règle SQL-8 — `MERGE` plutôt que UPDATE + INSERT séparés
**Problème** : deux requêtes = deux parcours des données.
**Règle** : utiliser `MERGE` pour faire les deux en une seule passe.
**GAIN** : 2 scans → 1 scan de la source.
**Source** : principe SQL avancé.

### Règle SQL-9 — INSERT multitable plutôt que plusieurs INSERT...SELECT
**Problème** : N `INSERT...SELECT` sur la même source = N lectures de la source.
**Règle** : utiliser `INSERT ALL ... SELECT` (une seule lecture de la source).
**GAIN** : N scans de la source → 1. Peut être parallélisé et direct-path.
**Source** : Advanced SQL V1 6-4 : *"significant performance improvement over multiple INSERT...SELECT statements."*

### Règle SQL-10 — `ORDER BY` justifié, sinon supprimé
**Problème** : un tri sur grosse table sans index adapté = tri externe sur disque (I/O temporaire massif).
**Règle** : ne garder `ORDER BY` que si l'ordre est requis ; créer un index sur la clé de tri si fréquent.
**GAIN** : suppression d'un SORT externe = économie de plusieurs Go d'I/O temporaire sur 1M de lignes.
**Source** : principe, confirmé par EXPLAIN PLAN (opération SORT ORDER BY).
