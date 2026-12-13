# Règles SQL avancé

Format : **Problème → Règle → Exemple (❌→✅) → GAIN → Source**.

---

### SA-1 — Fonctions analytiques (`OVER`) plutôt qu'auto-jointures/corrélées
**Problème** : calculer rang/moyenne par groupe via sous-requête corrélée = N exécutions.
**Règle** : `RANK() OVER (PARTITION BY ... ORDER BY ...)`, `AVG() OVER (...)`, `LAG()`, `LEAD()`.
**Exemple** :
```sql
-- ❌ SELECT e.*, (SELECT AVG(sal) FROM emp e2 WHERE e2.deptno=e.deptno) FROM emp e;  -- N exécutions
-- ✅ SELECT e.*, AVG(sal) OVER (PARTITION BY deptno) FROM emp e;  -- 1 passe
```
**GAIN** : 1 scan au lieu de N. Sur 100k lignes : 100k probes → 1 parcours.
**Source** : SQL Avancé ch.1.3.

### SA-2 — `ROLLUP` / `GROUPING SETS` / `GROUPING()` pour agrégats multi-niveaux
**Problème** : produire détail + sous-totaux avec plusieurs requêtes UNION ALL = plusieurs scans.
**Règle** : `GROUP BY ROLLUP(deptno, job)` en une seule requête. `GROUPING(col)` pour distinguer NULL de sous-total.
**GAIN** : N scans → 1. CUBE sur n colonnes = 2ⁿ groupements ; GROUPING SETS ciblé = seulement les utiles.
**Source** : SQL Avancé ch.1.2, Advanced SQL V1 3-6 à 3-22.

### SA-3 — `UNION ALL` plutôt que `UNION`, `INTERSECT`, `MINUS`
**Problème** : `UNION` trie + dédoublonne. `MINUS`/`INTERSECT` remplacent avantageusement des sous-requêtes corrélées.
**Règle** : `UNION ALL` si pas de doublons ; `ORDER BY` uniquement en fin de requête globale.
**GAIN** : suppression du tri/dédoublonnage = CPU + I/O temporaire économisés.
**Source** : SQL Avancé 4.2, 4.5.1 : *"Les lignes doublons sont automatiquement retirées excepté avec UNION ALL."*

### SA-4 — Sous-requêtes : `EXISTS (SELECT 1)` > `IN` > corrélée
**Problème** : type de sous-requête mal choisi = exécutions multiples.
**Règle** : existence → `EXISTS (SELECT 1 ...)` ; factoriser → `WITH` ; éviter corrélée → jointure.
**GAIN** : arrêt au 1er match vs évaluation complète.
**Source** : Advanced SQL V1 ch.4.

### SA-5 — `WITH` clause = factoriser pour calculer 1×
**Problème** : bloc coûteux répété = recalculé à chaque occurrence.
**Règle** : `WITH nom AS (...) SELECT ... FROM nom ...`
**GAIN** : N évaluations → 1 (stocké en temporaire).
**Source** : Advanced SQL V1 4-26.

### SA-6 — `CONNECT BY` pour les hiérarchies
**Problème** : auto-jointure récursive = N lectures de la table.
**Règle** : `START WITH ... CONNECT BY PRIOR ...` (pas de jointure dans le SELECT).
**GAIN** : 1 scan vs N.
**Source** : SQL Avancé ch.2 : *"La requête SELECT ne doit pas contenir de jointure."*

### SA-7 — UPDATE/DELETE avec jointure plutôt que corrélés
**Problème** : sous-requête corrélée dans UPDATE = exécutée par ligne.
**Règle** : `UPDATE ... FROM` (jointure) ou `UPDATE (SELECT ...)` set-based.
**GAIN** : N exécutions → 1 parcours.
**Source** : SQL Avancé ch.3.3/3.4.

### SA-8 — SQL qui génère du SQL via le dictionnaire de données
**Problème** : maintenance manuelle = requêtes répétées, erreurs humaines.
**Règle** : interroger `USER_`/`ALL_`/`DBA_` vues pour générer les commandes (ex: GATHER_STATS pour toutes les tables).
**GAIN** : 1 batch automatisé au lieu de N commandes manuelles.
**Source** : SQL Avancé ch.5.

### SA-9 — Ordre des opérations : filtre fort d'abord dans requête composée
**Problème** : opérateur le moins filtrant en premier = volume inutile dans les étapes suivantes.
**Règle** : parenthéser pour exécuter le sous-ensemble le plus sélectif en premier.
**GAIN** : moins de lignes à trier/dédoublonner/transférer ensuite.
**Source** : SQL Avancé 4.5.1.
