# Règles SQL — Requêtes sobres

Format : **Problème → Règle → Exemple (❌→✅) → GAIN (avec statut de preuve) → Source**.

---

### Règle SQL-1 — Tester l'existence avec `EXISTS`, selon la sémantique et le plan
**Problème** : le choix entre `IN`, `EXISTS` et sous-requête corrélée dépend de la sémantique (NULL) et du plan choisi par l'optimiseur, pas d'une hiérarchie universelle. `NOT IN` et `NOT EXISTS` ne sont pas équivalents : si la sous-requête renvoie un NULL, `NOT IN` ne renvoie aucune ligne.
**Règle** : pour un test d'existence pur, `EXISTS (SELECT 1 ...)` est un bon candidat, mais comparer les plans ; `IN` et `EXISTS` peuvent devenir le même semi-join. Qualifier les colonnes et comparer des expressions équivalentes des deux côtés du filtre. Avant de réécrire `NOT IN` en `NOT EXISTS`, prouver que la colonne de la sous-requête et la colonne comparée sont `NOT NULL` : avec un NULL dans la colonne comparée, `NOT IN` écarte la ligne alors que `NOT EXISTS` la garde. Si la colonne de la sous-requête peut être NULL, l'équivalent strict ajoute `AND NOT EXISTS (SELECT 1 FROM ... WHERE col IS NULL)` ; le retirer est une correction fonctionnelle à valider avec le métier.
**Exemple** :
```sql
-- Deux écritures équivalentes (même clé des deux côtés) : comparer leurs plans.
-- ✅ WHERE e.dept_id IN (SELECT d.id FROM dept d)
-- ✅ WHERE EXISTS (SELECT 1 FROM dept d WHERE d.id = e.dept_id)
-- ⚠ Comparer e.id à dept.id serait un bug de clé, pas une optimisation.
```
**GAIN** : **non mesuré**. `EXISTS` peut s'arrêter au premier match ; `SELECT 1` exprime une intention, pas un gain garanti.
**Source** : Advanced SQL V1 ch.4 ; Oracle, query transformations ; Oracle 19c, IN Condition — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/IN-Condition.html ; Oracle 19c, Joins — https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/joins.html

### Règle SQL-2 — `WITH` (CTE) pour factoriser, sans garantie de calcul unique
**Problème** : un bloc coûteux peut être recalculé à chaque occurrence s'il est inliné.
**Règle** : déclarer le bloc dans un `WITH` pour le factoriser — mais une CTE peut être fusionnée/inlinée ou matérialisée selon le moteur, sa version et le plan. Vérifier les recalculs effectifs.
**Exemple** :
```sql
-- ✅ WITH agg AS (SELECT deptno, SUM(sal) s FROM emp GROUP BY deptno)
--    SELECT * FROM agg WHERE s > (SELECT AVG(s) FROM agg);
```
**GAIN** : **non mesuré**. Peut diviser les évaluations par le nombre d'occurrences si matérialisée ; aucun gain garanti sinon.
**Source** : Advanced SQL V1 4-26 ; Oracle, query transformations ; Oracle 19c, SELECT — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/SELECT.html

### Règle SQL-3 — Jointure plutôt que sous-requête scalaire, en préservant les lignes
**Problème** : une sous-requête scalaire corrélée peut être évaluée une fois par ligne externe — mais l'optimiseur peut aussi la décorréler.
**Règle** : remplacer par une jointure quand la sémantique le permet. Une sous-requête scalaire renvoie une valeur (et peut lever une erreur si plusieurs lignes) ; un `INNER JOIN` **supprime les lignes sans correspondance**. Sous unicité prouvée de la clé cible, préférer `LEFT JOIN`. Sans unicité, ne pas réécrire sans preuve.
**Exemple** :
```sql
-- ❌ SELECT e.last_name,
--        (SELECT d.name FROM dept d WHERE d.id = e.dept_id) AS department_name
--    FROM emp e;
-- ✅ Précondition : dept.id est unique.
--    SELECT e.last_name, d.name AS department_name
--    FROM emp e LEFT JOIN dept d ON d.id = e.dept_id;
```
**GAIN** : **non mesuré**. Le plan réel décide ; une réécriture peut perdre des lignes si la clé est NULL ou absente.
**Source** : SQL Avancé ch.3 ; Oracle, query transformations ; Oracle 19c, Scalar Subquery Expressions — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/Scalar-Subquery-Expressions.html ; Oracle 19c, Query Transformations — https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/query-transformations.html

### Règle SQL-4 — `UNION ALL` quand la multiplicité est acceptable
**Problème** : `UNION` dédoublonne le résultat entier (par tri ou hash), même quand les doublons sont impossibles.
**Règle** : utiliser `UNION ALL` si les doublons sont impossibles ou acceptables. `UNION`, `UNION ALL`, `INTERSECT` et `MINUS`/`EXCEPT` n'ont pas la même sémantique : ne changer l'opérateur que si la multiplicité demandée l'autorise. `ORDER BY` se place une seule fois, en fin de requête composée.
**GAIN** : suppression d'un dédoublonnage complet. **Estimé avec hypothèses** selon le volume et l'algorithme choisi.
**Source** : SQL Avancé ch.4.2, 4.5.1 ; Oracle 19c, The UNION [ALL], INTERSECT, MINUS Operators — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/The-UNION-ALL-INTERSECT-MINUS-Operators.html

### Règle SQL-5 — Projeter les colonnes utiles (pas d'interdiction absolue de `SELECT *`)
**Problème** : lire toutes les colonnes, y compris BLOB/CLOB/JSON inutiles, augmente le transfert réseau et le décodage client.
**Règle** : lister les colonnes que l'application utilise. `SELECT *` peut rester intentionnel (ex. `EXISTS (SELECT * ...)`) : ne pas l'interdire par principe. Distinguer octets réseau, décodage client et lectures de blocs. L'ordre des colonnes dans la table ne garantit pas d'éviter une lecture de bloc ni le chargement d'un LOB : le stockage in-row/out-of-row et les NULL terminaux en décident. Séparer une table seulement sur preuve de bénéfice, coût des jointures compris.
**Exemple** :
```sql
-- ❌ SELECT * FROM orders;  -- charge aussi raw_payload, internal_notes...
-- ✅ SELECT id, status, total_amount, created_at FROM orders;
```
**GAIN** : **non mesuré par défaut**. La projection réduit les octets transmis si l'application ne lit pas les colonnes retirées ; le nombre de blocs lus peut rester identique. Mesurer octets réseau et lectures logiques avant/après.
**Source** : principe fondamental ; DBA I 9-11/11-12 (block contents) ; Oracle 19c, Tables and Table Clusters — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/tables-and-table-clusters.html

### Règle SQL-6 — Filtrer tôt : `WHERE` avant `HAVING`
**Problème** : `HAVING` filtre après agrégation (sur les groupes), `WHERE` filtre avant (sur les lignes).
**Règle** : mettre les filtres sur lignes individuelles dans `WHERE`, réserver `HAVING` aux filtres sur agrégats.
**GAIN** : moins de lignes à agréger = moins de CPU et de mémoire temporaire. **Estimé avec hypothèses**.
**Source** : principe SQL standard ; Oracle 19c, SELECT — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/SELECT.html

### Règle SQL-7 — Fonctions analytiques plutôt qu'auto-jointures, en vérifiant le coût
**Problème** : calculer une moyenne par département via sous-requête corrélée peut coûter N exécutions.
**Règle** : utiliser les fonctions de fenêtre (`RANK()`, `AVG()`, `LAG()`, `LEAD()` avec `OVER (PARTITION BY ... ORDER BY ...)`) pour les rangs, moyennes et comparaisons entre lignes — mais une fenêtre peut trier et déborder en temporaire. Vérifier la sémantique (département NULL : une sous-requête `e2.deptno = e.deptno` ne trouve pas les NULL, une fenêtre `PARTITION BY deptno` les regroupe — vérifier `NOT NULL` ou adapter).
**Exemple** :
```sql
-- ❌ SELECT e.*, (SELECT AVG(sal) FROM emp e2 WHERE e2.deptno = e.deptno) FROM emp e;
-- ✅ SELECT e.*, AVG(sal) OVER (PARTITION BY deptno) FROM emp e;
```
**GAIN** : potentiellement 1 passe au lieu de N. **Non mesuré** ; le tri de la fenêtre a un coût.
**Source** : SQL Avancé ch.1.3 ; Oracle 19c, SQL for Analysis and Reporting — https://docs.oracle.com/en/database/oracle/oracle-database/19/dwhsg/sql-analysis-reporting-data-warehouses.html

### Règle SQL-8 — `MERGE` avec précautions (unicité, concurrence, dialecte)
**Problème** : UPDATE + INSERT séparés = potentiellement deux parcours des données.
**Règle** : `MERGE` peut faire les deux en une passe, mais ne garantit pas un seul scan ni un remplacement sans risque. Vérifier l'unicité de la source, la concurrence, les erreurs possibles, les triggers et le dialecte. Mesurer le plan.
**GAIN** : potentiellement 1 scan de la source au lieu de 2. **Non mesuré** par défaut.
**Source** : principe SQL avancé ; Oracle, MERGE ; Oracle 19c, MERGE — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/MERGE.html

### Règle SQL-9 — INSERT multitable plutôt que plusieurs INSERT...SELECT (Oracle)
**Problème** : N `INSERT...SELECT` sur la même source = N lectures potentielles de la source.
**Règle** : utiliser `INSERT ALL ... SELECT` (syntaxe Oracle) pour lire la source une fois. Le chargement peut être parallélisé et direct-path. Sur un autre moteur, chercher l'équivalent (CTE de modification PostgreSQL) ou mesurer le coût des lectures répétées.
**GAIN** : N scans de la source → potentiellement 1. **Estimé avec hypothèses** selon le plan.
**Source** : Advanced SQL V1 6-4 ; Oracle 19c, INSERT — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/INSERT.html

### Règle SQL-10 — `ORDER BY` justifié, en préservant ordre métier et pagination stable
**Problème** : un tri sur grosse table sans index adapté peut provoquer un tri externe sur disque.
**Règle** : ne garder `ORDER BY` que si l'ordre est requis sur le plan métier ; envisager un index sur la clé de tri si le tri est fréquent, coût en écriture compris (voir IDX-2). La déduplication d'un `UNION` peut se faire par tri ou par hash — ne pas en déduire que tout `ORDER BY` est un simple coût à retirer.
**GAIN** : suppression d'un SORT externe = économie d'I/O temporaire. **Estimé avec hypothèses**.
**Source** : principe, confirmé par EXPLAIN PLAN (opération SORT ORDER BY) ; Oracle 19c, SELECT — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/SELECT.html
