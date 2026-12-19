# Optimisations spécifiques Oracle

Format : **Problème → Règle → Exemple → GAIN (avec statut de preuve) → Source**.

---

### OR-1 — Partition pruning : intervalle semi-ouvert sur la colonne de partitionnement
**Problème** : `WHERE EXTRACT(YEAR FROM date) = 2026` empêche le pruning (fonction sur la colonne).
**Règle** : utiliser un **intervalle semi-ouvert** sur la colonne : `>= début` et `< début de l'année suivante`. `BETWEEN DATE '2026-01-01' AND DATE '2026-12-31'` **exclut** la fin du 31 décembre après minuit.
**Exemple** :
```sql
-- ❌ WHERE EXTRACT(YEAR FROM created_at) = 2026
-- ❌ WHERE created_at BETWEEN DATE '2026-01-01' AND DATE '2026-12-31'  -- exclut le 31/12 après 00:00
-- ✅ WHERE created_at >= DATE '2026-01-01' AND created_at < DATE '2027-01-01'
```
**GAIN** : seules les partitions utiles lues. **Estimé avec hypothèses** ; mesurer avant/après.
**Source** : b10736 5-18 ; Oracle 19c, Partition Pruning — https://docs.oracle.com/en/database/oracle/oracle-database/19/vldbg/partition-pruning.html

### OR-2 — Hints : conditionnels, jamais systématiques (Oracle)
**Problème** : l'optimiseur peut se tromper (stats manquantes, skew) — mais un hint ne convient pas à tous les cas.
**Règle** : `/*+ APPEND */`, `/*+ PARALLEL(t,n) */`, `/*+ FIRST_ROWS(n) */`, `/*+ LEADING(...) */`, `/*+ USE_NL/USE_HASH */` sont **conditionnels**. `FIRST_ROWS(n)` demande à l'optimiseur de rendre vite les n premières lignes (écrans paginés), là où `ALL_ROWS`, le défaut, optimise le temps total ; n n'est pas une limite du résultat : écrire pagination et ordre stable explicitement. `PARALLEL` peut réduire la latence en augmentant les ressources totales. Préférer des statistiques à jour.
**GAIN** : dépend du hint et du contexte. **Non mesuré** par défaut.
**Source** : b10736 ch.18/24, 24-88 ; Oracle 19c, Comments — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/Comments.html ; Oracle 19c, Influencing the Optimizer — https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/influencing-the-optimizer.html

### OR-4 — Vues matérialisées : éligibilité et coûts à vérifier (Oracle)
**Problème** : recalculer une agrégation coûteuse à chaque requête.
**Règle** : MV avec `ENABLE QUERY REWRITE`, contraintes `ENABLE VALIDATE`, `REFRESH FAST` + PCT — vérifier éligibilité au FAST refresh, logs, fraîcheur et query rewrite. Comptabiliser refresh, stockage et écritures.
**GAIN** : agrégat calculé au refresh plutôt qu'à chaque requête. **Non mesuré** ; pas de gain « ÷ nombre de lectures » garanti.
**Source** : b10736 ch.18 ; Oracle 19c, Basic Materialized Views — https://docs.oracle.com/en/database/oracle/oracle-database/19/dwhsg/basic-materialized-views.html ; Oracle 19c, Refreshing Materialized Views — https://docs.oracle.com/en/database/oracle/oracle-database/19/dwhsg/refreshing-materialized-views.html

### OR-7 — Bind variables : réduire la multiplication des textes SQL (Oracle)
**Problème** : `WHERE empno = 100` puis `= 200` = textes SQL différents = parses répétés.
**Règle** : `WHERE empno = :v_id` avec des types cohérents favorise le partage de curseur — mais ne garantit pas un seul hard parse ni un seul plan (distribution des valeurs, histograms). Mentionner types cohérents, partage des curseurs et distributions de valeurs.
**GAIN** : potentiellement moins de hard parses. **Non mesuré** par défaut.
**Source** : DBA I ch.5 ; Oracle 19c, Improving Real-World Performance Through Cursor Sharing — https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/improving-rwp-cursor-sharing.html

### OR-9 — Index partitionnés : local vs global selon les accès (Oracle)
**Problème** : un index global peut être parcouru intégralement même si une seule partition de table suffit.
**Règle** : choisir local/global selon accès, unicité et opérations de maintenance, avec compromis documentés. Un index global ne signifie pas un scan intégral.
**GAIN** : pruning possible aussi sur l'index quand local. **Estimé avec hypothèses**.
**Source** : b10736 ch.5 ; Oracle 19c, Index Partitioning — https://docs.oracle.com/en/database/oracle/oracle-database/19/vldbg/index-partitioning.html

### OR-10 — Échantillonnage dynamique : choisir selon la charge (Oracle)
**Problème** : une table sans statistiques laisse l'optimiseur sans estimation de cardinalité.
**Règle** : pour une requête ponctuelle sur une table sans statistiques, l'échantillonnage dynamique, nommé « dynamic statistics » depuis 12c (paramètre `OPTIMIZER_DYNAMIC_SAMPLING`, hint `DYNAMIC_SAMPLING`) fournit une estimation sans collecte complète. Pour une table interrogée régulièrement, collecter des statistiques (SGBD-4) : l'échantillonnage se paie à chaque analyse de la requête. Comparer la qualité des estimations et le coût de collecte. Proposer le réglage ; aucun `ALTER SESSION` pendant un audit.
**GAIN** : estimation rapide sans collecte complète, quand justifié. **Non mesuré**.
**Source** : b10736 24-88 ; Oracle 19c, Optimizer Statistics Concepts — https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/optimizer-statistics-concepts.html ; Oracle 19c, OPTIMIZER_DYNAMIC_SAMPLING — https://docs.oracle.com/en/database/oracle/oracle-database/19/refrn/OPTIMIZER_DYNAMIC_SAMPLING.html

