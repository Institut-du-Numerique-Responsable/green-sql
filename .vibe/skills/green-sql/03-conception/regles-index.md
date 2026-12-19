# Règles Index — Accès sobres aux données

Format : **Problème → Règle → Exemple → GAIN (avec statut de preuve) → Source** (DBA Fundamentals I ch.12).

---

### Règle IDX-1 — Choisir B-tree vs Bitmap selon le cas (bitmap : Oracle)
**Problème** : un mauvais type d'index = perfs médiocres ou contention.
**Règle** :
- **B-tree** : haute cardinalité, plages (`BETWEEN`, `>`), `ORDER BY`, OLTP
- **Bitmap** : basse cardinalité (peu de valeurs distinctes), data warehouse, lecture seule. Index persistant propre à Oracle : PostgreSQL et MySQL n'en ont pas
**GAIN** : B-tree sur colonne à haute cardinalité = accès O(log n). Bitmap en OLTP concurrent = verrous et rebuild coûteux. **Estimé avec hypothèses** selon la charge.
**Source** : DBA I 12-5 à 12-9 ; Oracle 19c, Indexes and Index-Organized Tables — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/indexes-and-index-organized-tables.html

### Règle IDX-2 — Indexer selon la sélectivité du prédicat, pas par principe
**Problème** : chaque index ralentit les écritures (maintenance = redo) et occupe du disque — mais une valeur rare, un index composite, une contrainte ou une requête couvrante peuvent justifier un index même sur une petite table ou une colonne peu cardinale.
**Règle** : indexer les colonnes fréquentes en `WHERE`/`JOIN`/`ORDER BY` et les contraintes nécessaires. Distinguer **cardinalité de la colonne** et **sélectivité du prédicat**. Ne pas interdire tous les index sur petites tables ou colonnes binaires à 2 valeurs : un prédicat sur valeur rare peut les justifier.
**Exemple** :
```sql
-- ✅ CREATE INDEX idx_emp_dept ON emp(deptno);  -- si WHERE deptno fréquent ET sélectif
```
**GAIN** : chaque index inutile = coût en écriture sans bénéfice. **Non mesuré** par défaut.
**Source** : DBA I 12-14 (guidelines) ; Oracle 19c, Managing Indexes — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-indexes.html

### Règle IDX-3 — Supprimer un index uniquement sur preuve
**Problème** : un index jamais utilisé consomme stockage et ralentit les écritures — mais l'absence d'utilisation observée ne prouve pas l'inutilité.
**Règle** : auditer l'usage avec la vue du moteur (Oracle : `DBA_OBJECT_USAGE` si le suivi `MONITORING USAGE` est déjà actif, `V$OBJECT_USAGE` avant 12c ; PostgreSQL : `pg_stat_user_indexes.idx_scan` ; MySQL : `sys.schema_unused_indexes`), en vérifiant la **période d'observation**, les traitements rares, les contraintes PK/UNIQUE, les dépendances FK et la concurrence. Proposer une suppression avec preuve, validation et retour arrière ; **ne jamais exécuter un DROP INDEX pendant un audit**.
**GAIN** : espace disque libéré + écritures accélérées, une fois la preuve faite. **Non mesuré** : mesurer la taille de l'index et le coût des écritures avant/après.
**Source** : DBA I 12-30 ; Oracle, DBA_OBJECT_USAGE — https://docs.oracle.com/en/database/oracle/oracle-database/19/refrn/DBA_OBJECT_USAGE.html ; PostgreSQL, Cumulative Statistics System — https://www.postgresql.org/docs/current/monitoring-stats.html ; MySQL, schema_unused_indexes — https://dev.mysql.com/doc/refman/8.4/en/sys-schema-unused-indexes.html

### Règle IDX-4 — Rebuild/Coalesce uniquement sur mesure du problème (Oracle)
**Problème** : après beaucoup de DELETE/INSERT, un index peut être fragmenté (blocs partiellement vides).
**Règle** : ne pas prescrire de REBUILD/COALESCE périodique par défaut. Mesurer le problème, l'espace récupérable et les coûts/contraintes de l'opération (y compris support de ONLINE selon la version). Un taux de remplissage ne suffit pas à justifier une reconstruction.
**GAIN** : **non mesuré** ; décider sur mesures.
**Source** : DBA I 12-22 à 12-25 ; Oracle 19c, Managing Indexes — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-indexes.html

### Règle IDX-5 — Évaluer l'indexation des clés étrangères selon le moteur
**Problème** : sans index sur la FK, certaines opérations sur la table parent peuvent verrouiller largement la table enfant.
**Règle** : ne pas prescrire « toujours indexer les FK ». Évaluer selon le moteur, le volume des DML parent/enfant, la contention, et l'existence d'un index composite déjà présent (une FK déjà couverte ne doit pas déclencher de doublon). Expliquer les enjeux Oracle sans annoncer un verrouillage identique dans tous les moteurs. Pour Oracle, la documentation recommande d'indexer les FK, sauf quand la clé parente n'est jamais modifiée ni supprimée.
**GAIN** : disponibilité améliorée quand justifié. **Non mesuré** par défaut.
**Source** : DBA I ch.13, Advanced SQL V1 ch.6 ; Oracle 19c, Data Integrity — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/data-integrity.html

### Règle IDX-6 — Index fonctionnel pour les égalités sur expression
**Problème** : `WHERE UPPER(last_name) = 'SMITH'` ne peut pas utiliser d'index B-tree classique.
**Règle** : créer un index fonctionnel `CREATE INDEX ... ON emp(UPPER(last_name))` — cela aide une **égalité** sur `UPPER(col)`, mais ne transforme pas automatiquement `LIKE '%texte%'` en recherche sélective B-tree. Conserver casse, accents et sémantique de recherche.
**GAIN** : full scan → index range scan possible sur l'expression. **Estimé avec hypothèses**.
**Source** : Advanced SQL V1 6-24 ; Oracle 19c, CREATE INDEX — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/CREATE-INDEX.html

### Règle IDX-7 — Index couvrant, en intégrant le coût en écriture
**Problème** : lire la table en plus de l'index = accès index + table par ligne.
**Règle** : inclure dans l'index les colonnes nécessaires à la requête (index-only scan) — un accès couvrant ne vaut pas systématiquement « 2 I/O → 1 ». Intégrer le coût en écriture et en stockage. Dans un B-tree Oracle `(deptno, sal)`, les lignes où **toutes** les clés sont NULL sont absentes de l'index : ne pas garantir un index-only scan sans plan ni contraintes adaptées.
**Exemple** :
```sql
-- ✅ CREATE INDEX idx_emp_dept_sal ON emp(deptno, sal);
--    SELECT deptno, SUM(sal) FROM emp GROUP BY deptno;  -- peut lire uniquement l'index
```
**GAIN** : potentiellement zéro accès à la table. **Non mesuré** sans plan.
**Source** : principe Oracle, DBA I ch.12 ; Oracle 19c, Indexes and Index-Organized Tables — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/indexes-and-index-organized-tables.html
