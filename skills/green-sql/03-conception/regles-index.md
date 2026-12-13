# Règles Index — Accès sobres aux données

Format : **Problème → Règle → Exemple → GAIN → Source** (DBA Fundamentals I ch.12).

---

### Règle IDX-1 — Choisir B-tree vs Bitmap selon le cas
**Problème** : un mauvais type d'index = perfs médiocres ou contention.
**Règle** :
- **B-tree** : haute cardinalité, plages (`BETWEEN`, `>`), `ORDER BY`, OLTP
- **Bitmap** : basse cardinalité (peu de valeurs distinctes), data warehouse, lecture seule
**GAIN** : B-tree sur colonne à haute cardinalité = accès O(log n). Bitmap en OLTP concurrent = verrous et rebuild coûteux.
**Source** : DBA I 12-5 à 12-9.

### Règle IDX-2 — N'indexer que ce qui sert
**Problème** : chaque index ralentit les écritures (maintenance = I/O redo) et occupe du disque.
**Règle** : indexer uniquement les colonnes fréquentes en `WHERE`/`JOIN`/`ORDER BY`, les clés étrangères, les colonnes sélectives. PAS les petites tables, PAS les colonnes peu sélectives (sauf bitmap WH).
**Exemple** :
```sql
-- ✅ CREATE INDEX idx_emp_dept ON emp(deptno);  -- si WHERE deptno fréquent
-- ❌ CREATE INDEX idx_emp_sexe ON emp(sexe);    -- 2 valeurs = peu sélectif en OLTP
```
**GAIN** : chaque index inutile = 100% de coût en écriture, 0% de bénéfice en lecture.
**Source** : DBA I 12-14 (guidelines).

### Règle IDX-3 — Supprimer les index inutilisés
**Problème** : un index jamais utilisé par l'optimiseur consomme stockage et ralentit les écritures.
**Règle** : auditer régulièrement (`V$OBJECT_USAGE`, stats d'utilisation) et `DROP INDEX` les inutilisés.
**GAIN** : espace disque libéré + écritures accélérées. Sur 1000 index dont 200 inutilisés : 20% d'I/O d'écriture économisé.
**Source** : DBA I 12-30.

### Règle IDX-4 — Rebuild / Coalesce les index fragmentés
**Problème** : après beaucoup de DELETE/INSERT, l'index est fragmenté (blocs partiellement vides).
**Règle** : `ALTER INDEX ... REBUILD ONLINE` ou `COALESCE` périodiquement.
**GAIN** : index compact = moins de blocs lus par requête. Un index 2× moins fragmenté = 2× moins d'I/O.
**Source** : DBA I 12-22 à 12-25.

### Règle IDX-5 — Indexer les clés étrangères
**Problème** : sans index sur la FK, une suppression sur la table parent verrouille toute la table enfant.
**Règle** : toujours indexer les clés étrangères.
**GAIN** : évite les full table locks sur les grosses tables enfants = disponibilité + moins de contention.
**Source** : DBA I ch.13, Advanced SQL V1 ch.6.

### Règle IDX-6 — Index fonctionnel pour les filtres sur expression
**Problème** : `WHERE UPPER(last_name) = 'SMITH'` ne peut pas utiliser d'index normal.
**Règle** : créer un index fonctionnel `CREATE INDEX ... ON emp(UPPER(last_name))`.
**GAIN** : full scan → index range scan sur l'expression.
**Source** : Advanced SQL V1 6-24.

### Règle IDX-7 — Covering index (index couvrant)
**Problème** : lire la table en plus de l'index = 2 I/O par ligne (index + table).
**Règle** : inclure dans l'index toutes les colonnes nécessaires à la requête (index-only scan).
**Exemple** :
```sql
-- ✅ CREATE INDEX idx_emp_dept_sal ON emp(deptno, sal);
--    SELECT deptno, SUM(sal) FROM emp GROUP BY deptno;  -- lit uniquement l'index
```
**GAIN** : index-only scan = zéro accès à la table = I/O divisé par 2 (voire plus).
**Source** : principe Oracle, DBA I ch.12.
