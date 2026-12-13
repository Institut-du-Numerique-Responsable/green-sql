# Règles SQL avancé

Format : **Problème → Règle → Exemple (❌→✅) → GAIN (avec statut de preuve) → Source**.

---

### SA-1 — Fonctions analytiques (`OVER`) plutôt qu'auto-jointures/corrélées
**Problème** : calculer rang/moyenne par groupe via sous-requête corrélée peut coûter une exécution par ligne externe.
**Règle** : `RANK() OVER (PARTITION BY ... ORDER BY ...)`, `AVG() OVER (...)`, `LAG()`, `LEAD()`. Une fenêtre peut trier et déborder en temporaire : vérifier le coût. Pour la moyenne par département, une sous-requête `e2.deptno = e.deptno` ne trouve pas les départements NULL tandis que `PARTITION BY deptno` les regroupe : vérifier `NOT NULL` ou adapter la réécriture.
**Exemple** :
```sql
-- ❌ SELECT e.*, (SELECT AVG(sal) FROM emp e2 WHERE e2.deptno=e.deptno) FROM emp e;
-- ✅ SELECT e.*, AVG(sal) OVER (PARTITION BY deptno) FROM emp e;
```
**GAIN** : potentiellement 1 passe au lieu de N. **Non mesuré** par défaut.
**Source** : SQL Avancé ch.1.3.

### SA-2 — `ROLLUP` / `GROUPING SETS` / `GROUPING()` pour agrégats multi-niveaux
**Problème** : produire détail + sous-totaux avec plusieurs requêtes UNION ALL = plusieurs scans.
**Règle** : `GROUP BY ROLLUP(deptno, job)` en une seule requête. `GROUPING(col)` distingue un NULL de sous-total d'un NULL réel. CUBE à n colonnes produit 2ⁿ **ensembles de groupement**, pas obligatoirement 2ⁿ scans.
**GAIN** : potentiellement 1 scan au lieu de N. **Non mesuré**.
**Source** : SQL Avancé ch.1.2, Advanced SQL V1 3-6 à 3-22.

### SA-3 — Choisir l'opérateur d'ensemble selon la sémantique, pas par réflexe
**Problème** : `UNION`, `UNION ALL`, `INTERSECT` et `MINUS` n'ont pas la même sémantique (multiplicité des lignes).
**Règle** : `UNION ALL` si les doublons sont impossibles ou acceptables ; ne changer `UNION` que si la multiplicité demandée l'autorise. `ORDER BY` uniquement en fin de requête globale.
**GAIN** : suppression d'un dédoublonnage quand il n'est pas requis. **Estimé avec hypothèses**.
**Source** : SQL Avancé 4.2, 4.5.1.

### SA-4 — Sous-requêtes : choisir selon sémantique et plan, pas de hiérarchie universelle
**Problème** : `EXISTS`, `IN` et sous-requête corrélée ne sont pas interchangeables : `IN` et `EXISTS` peuvent devenir le même semi-join ; `EXISTS` peut être corrélé ; `SELECT 1` exprime une intention, pas un gain garanti. `NOT IN` et `NOT EXISTS` ne sont pas équivalents quand des NULL sont possibles.
**Règle** : existence → `EXISTS (SELECT 1 ...)` ; factoriser → `WITH` ; éviter la corrélée → jointure quand la sémantique le permet. Toujours comparer les plans.
**GAIN** : **non mesuré** ; dépend du plan réellement choisi.
**Source** : Advanced SQL V1 ch.4 ; Oracle, query transformations.

### SA-5 — `WITH` (CTE) pour factoriser, sans garantie de calcul unique
**Problème** : un bloc coûteux peut être recalculé à chaque occurrence s'il est inliné.
**Règle** : `WITH nom AS (...) SELECT ... FROM nom ...` — la CTE peut être fusionnée ou matérialisée selon le moteur et le plan.
**GAIN** : **non mesuré** ; vérifier les recalculs effectifs.
**Source** : Advanced SQL V1 4-26.

### SA-6 — `CONNECT BY` pour les hiérarchies (Oracle)
**Problème** : une auto-jointure récursive peut multiplier les lectures.
**Règle** : `START WITH ... CONNECT BY PRIOR ...`. Ne pas interdire les jointures dans une requête hiérarchique : documenter racines, cycles et version. Une requête hiérarchique n'a pas un nombre de scans garanti.
**GAIN** : **non mesuré** ; dépend du plan.
**Source** : Oracle, Hierarchical Queries.

### SA-7 — UPDATE/DELETE set-based, avec le bon dialecte
**Problème** : une sous-requête corrélée dans un UPDATE peut être exécutée par ligne.
**Règle** : `UPDATE ... FROM` (jointure) ou `UPDATE (SELECT ...)` set-based — donner un dialecte/version pour chaque exemple ; ne pas présenter `UPDATE ... FROM` comme syntaxe Oracle générique (non supporté en Oracle 9i/19c). Vérifier les contraintes des vues modifiables et `MERGE`.
**GAIN** : potentiellement 1 parcours au lieu de N. **Non mesuré**.
**Source** : SQL Avancé ch.3.3/3.4.

### SA-8 — SQL qui génère du SQL via le dictionnaire de données
**Problème** : maintenance manuelle = requêtes répétées, erreurs humaines.
**Règle** : interroger les vues `USER_`/`ALL_`/`DBA_` pour générer les commandes (ex. collecte de statistiques sur les tables).
**GAIN** : 1 batch automatisé au lieu de N commandes manuelles. **Estimé avec hypothèses**.
**Source** : SQL Avancé ch.5.

### SA-9 — Requête composée : penser sémantique avant ordre physique
**Problème** : parenthéser un sous-ensemble sélectif ne force pas un ordre d'exécution — les parenthèses définissent d'abord l'expression logique et peuvent changer le résultat.
**Règle** : ne pas déduire un ordre physique de la forme textuelle. Optimiser la sargabilité et étudier le plan ; ne pas utiliser l'ordre des `AND` pour empêcher une conversion dangereuse.
**GAIN** : **non mesuré**.
**Source** : SQL Avancé 4.5.1 ; Oracle, query transformations.
