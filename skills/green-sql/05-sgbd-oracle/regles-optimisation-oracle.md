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
**Source** : b10736 5-18.

### OR-2 — Hints : conditionnels, jamais systématiques (Oracle)
**Problème** : l'optimiseur peut se tromper (stats manquantes, skew) — mais un hint ne convient pas à tous les cas.
**Règle** : `/*+ APPEND */`, `/*+ PARALLEL(t,n) */`, `/*+ FIRST_ROWS(n) */`, `/*+ LEADING(...) */`, `/*+ USE_NL/USE_HASH */` sont **conditionnels**. `FIRST_ROWS(n)` n'oblige pas le résultat final à n lignes : écrire pagination et ordre stable explicitement. `PARALLEL` peut réduire la latence en augmentant les ressources totales. Préférer des statistiques à jour.
**GAIN** : dépend du hint et du contexte. **Non mesuré** par défaut.
**Source** : b10736 ch.18/24.

### OR-3 — Direct-path INSERT : propriété NOLOGGING de table, pas clause magique (Oracle)
**Problème** : un INSERT classique cherche un bloc libre et génère du redo.
**Règle** : pour un chargement massif autorisé : poser `ALTER TABLE t NOLOGGING;` **avant**, puis `INSERT /*+ APPEND */ INTO t SELECT ...;` (le COMMIT appartient au contrat du chargement), puis restaurer la politique de journalisation convenue. Ne pas écrire `INSERT /*+ APPEND */ INTO t NOLOGGING SELECT ...` (position incorrecte). Voir SGBD-7 pour les précautions (restauration, standby, index).
**GAIN** : redo réduit sur opérations éligibles. **Non mesuré**.
**Source** : DBA II 19-4/19-5 ; Oracle, logging_clause.

### OR-4 — Vues matérialisées : éligibilité et coûts à vérifier (Oracle)
**Problème** : recalculer une agrégation coûteuse à chaque requête.
**Règle** : MV avec `ENABLE QUERY REWRITE`, contraintes `ENABLE VALIDATE`, `REFRESH FAST` + PCT — vérifier éligibilité au FAST refresh, logs, fraîcheur et query rewrite. Comptabiliser refresh, stockage et écritures.
**GAIN** : agrégat calculé au refresh plutôt qu'à chaque requête. **Non mesuré** ; pas de gain « ÷ nombre de lectures » garanti.
**Source** : b10736 ch.18.

### OR-5 — Statistiques + histograms : collecte raisonnée (`DBMS_STATS`, Oracle)
**Problème** : sans stats, l'optimiseur devine la cardinalité.
**Règle** : `GATHER_TABLE_STATS(..., method_opt => 'FOR ALL COLUMNS SIZE AUTO', cascade => TRUE)` — examiner estimation/réalité, distribution et coût de collecte. Un full scan n'est pas nécessairement mauvais ; des stats à jour ne garantissent pas un index.
**GAIN** : meilleurs plans quand les stats sont pertinentes. **Non mesuré**.
**Source** : b10736 ch.13/17.

### OR-6 — Lire les plans : estimations (EXPLAIN PLAN) vs exécution réelle (Oracle)
**Problème** : optimiser à l'aveugle peut aggraver.
**Règle** : `EXPLAIN PLAN FOR ...; SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);` donne des **estimations**. Pour des statistiques réelles de curseur collectées : `DBMS_XPLAN.DISPLAY_CURSOR` avec le bon `SQL_ID`/child — sans collecte, aucune mesure n'est disponible. Éviter toute dépendance implicite à AWR/Diagnostics Pack.
**GAIN** : cibler la bonne correction. **Estimé** (EXPLAIN PLAN) ou **mesuré** (stats runtime) selon la collecte.
**Source** : b10736 18-65 ; Oracle, DBMS_XPLAN.

### OR-7 — Bind variables : réduire la multiplication des textes SQL (Oracle)
**Problème** : `WHERE empno = 100` puis `= 200` = textes SQL différents = parses répétés.
**Règle** : `WHERE empno = :v_id` avec des types cohérents favorise le partage de curseur — mais ne garantit pas un seul hard parse ni un seul plan (distribution des valeurs, histograms). Mentionner types cohérents, partage des curseurs et distributions de valeurs.
**GAIN** : potentiellement moins de hard parses. **Non mesuré** par défaut.
**Source** : DBA I ch.5.

### OR-8 — `FIRST_ROWS(n)` pour écrans interactifs (Oracle)
**Problème** : `ALL_ROWS` (défaut) optimise le temps total, pas la première réponse.
**Règle** : `SELECT /*+ FIRST_ROWS(20) */ ...` pour les écrans paginés — **n** est une cible d'optimisation pour les premières lignes, pas une limite du résultat ; écrire pagination et ordre stable explicitement.
**GAIN** : retour rapide des premières lignes. **Non mesuré** par défaut.
**Source** : b10736 24-88.

### OR-9 — Index partitionnés : local vs global selon les accès (Oracle)
**Problème** : un index global peut être parcouru intégralement même si une seule partition de table suffit.
**Règle** : choisir local/global selon accès, unicité et opérations de maintenance, avec compromis documentés. Un index global ne signifie pas un scan intégral.
**GAIN** : pruning possible aussi sur l'index quand local. **Estimé avec hypothèses**.
**Source** : b10736 ch.5.

### OR-10 — Échantillonnage dynamique : choisir selon la charge (Oracle)
**Problème** : table non analysée, requête ponctuelle.
**Règle** : ne pas affirmer que le sampling est « toujours moins éco » que des stats complètes. Choisir selon charge, qualité des estimations et coût de collecte. Aucun `ALTER SESSION` automatique.
**GAIN** : estimation rapide sans collecte complète, quand justifié. **Non mesuré**.
**Source** : b10736 24-88.

### OR-11 — `NOLOGGING` au niveau table de staging, scénario autorisé (Oracle)
**Problème** : le redo ralentit les batchs de staging.
**Règle** : `ALTER TABLE staging NOLOGGING;` avant le batch, chargement direct-path, puis remettre `LOGGING` après. Le COMMIT appartient au contrat du chargement. Repasser en LOGGING ne recrée pas le redo manquant : prévoir sauvegarde ou reconstruction selon la politique de reprise.
**GAIN** : redo réduit pendant la fenêtre autorisée. **Non mesuré**.
**Source** : DBA II ch.19.
