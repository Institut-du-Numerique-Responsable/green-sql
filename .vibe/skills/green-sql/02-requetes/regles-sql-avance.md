# Règles SQL avancé

Format : **Problème → Règle → Exemple (❌→✅) → GAIN (avec statut de preuve) → Source**.

---

### SA-2 — Agrégats multi-niveaux : `ROLLUP` / `GROUPING SETS` ciblés plutôt que `CUBE` ou `UNION ALL`
**Problème** : produire détail et sous-totaux avec plusieurs requêtes `UNION ALL` relit la source à chaque requête. `CUBE(a,b,c)` calcule 2^3 = 8 ensembles de groupement, même si seuls certains servent.
**Règle** : calculer les niveaux en une requête : `GROUP BY ROLLUP(deptno, job)` pour une hiérarchie, `GROUPING SETS ((a,b),(a),(b))` pour ne calculer que les niveaux demandés par le métier. CUBE à n colonnes produit 2^n **ensembles de groupement**, pas obligatoirement 2^n scans. `GROUPING(col)` distingue un NULL de sous-total d'un NULL réel.
**GAIN** : potentiellement 1 scan au lieu de N, et moins d'agrégats calculés. **Non mesuré** par défaut.
**Source** : SQL Avancé ch.1.2 ; Advanced SQL V1 3-6 à 3-22 ; Oracle 19c, SQL for Aggregation in Data Warehouses — https://docs.oracle.com/en/database/oracle/oracle-database/19/dwhsg/sql-aggregation-data-warehouses.html

### SA-6 — `CONNECT BY` pour les hiérarchies (Oracle)
**Problème** : une auto-jointure récursive peut multiplier les lectures.
**Règle** : `START WITH ... CONNECT BY PRIOR ...`. Ne pas interdire les jointures dans une requête hiérarchique : documenter racines, cycles et version. Une requête hiérarchique n'a pas un nombre de scans garanti.
**GAIN** : **non mesuré** ; dépend du plan.
**Source** : Oracle, Hierarchical Queries ; Oracle 19c, Hierarchical Queries — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/Hierarchical-Queries.html

### SA-7 — UPDATE/DELETE set-based, avec le bon dialecte
**Problème** : une sous-requête corrélée dans un UPDATE peut être exécutée par ligne.
**Règle** : écrire la mise à jour en une instruction ensembliste, dans le dialecte du moteur cible. La jointure directe dans `UPDATE`/`DELETE` (`UPDATE ... FROM`, `UPDATE ... JOIN`) varie selon le moteur et, pour Oracle, selon la version : la vérifier sur la cible. Formes Oracle valables quelle que soit la version : `MERGE INTO ... USING`, ou `UPDATE (SELECT ...)` sur une vue modifiable (clé préservée). Vérifier l'unicité de la source de jointure : une source non unique rend la mise à jour non déterministe ou la fait échouer.
**Exemple** :
```sql
-- ❌ UPDATE emp e SET sal = (SELECT s.new_sal FROM sal_upd s WHERE s.empno = e.empno)
--    WHERE e.empno IN (SELECT empno FROM sal_upd);  -- deux accès à sal_upd par ligne
-- ✅ Oracle : MERGE INTO emp e USING sal_upd s ON (s.empno = e.empno)
--            WHEN MATCHED THEN UPDATE SET e.sal = s.new_sal;
-- ✅ PostgreSQL : UPDATE emp e SET sal = s.new_sal FROM sal_upd s WHERE s.empno = e.empno;
```
**GAIN** : potentiellement 1 parcours au lieu de N. **Non mesuré**.
**Source** : SQL Avancé ch.3.3/3.4 ; Oracle, MERGE et UPDATE ; Oracle 19c, MERGE — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/MERGE.html ; Oracle 19c, Managing Views, Sequences, and Synonyms — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-views-sequences-and-synonyms.html

### SA-8 — SQL qui génère du SQL via le dictionnaire de données (Oracle)
**Problème** : maintenance manuelle = requêtes répétées, erreurs humaines.
**Règle** : interroger les vues `USER_`/`ALL_`/`DBA_` pour générer les commandes (ex. collecte de statistiques sur les tables).
**GAIN** : 1 batch automatisé au lieu de N commandes manuelles. **Estimé avec hypothèses**.
**Source** : SQL Avancé ch.5 ; Oracle 19c, Data Dictionary and Dynamic Performance Views — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/data-dictionary-and-dynamic-performance-views.html

