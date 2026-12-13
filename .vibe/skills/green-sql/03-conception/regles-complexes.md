# Règles complexes — Jointures, structure physique, PL/SQL avancé

Format : **Problème → Règle → Exemple → GAIN → Source**.

---

## 1. Stratégie de jointure

### RC-1 — Choisir nested loop / hash join / sort merge selon le volume
**Problème** : la mauvaise stratégie = I/O ou CPU excessifs.
**Règle** :
- **Nested loop** : petite table externe + index sur l'inner → I/O minimal
- **Hash join** : deux grosses tables sans index → 1 passe chacune
- **Sort merge** : données déjà triées, éviter le tri externe
**GAIN** : nested loop bien indexé sur 10 lignes externes = ~10 blocs lus. Hash join mal choisi avec skew = déséquilibre CPU.
**Source** : b10736 ch.24 (join methods, 24-66 à 24-77).

### RC-2 — Driving table = la plus sélective après filtres
**Problème** : la table lue en premier détermine combien de fois les suivantes sont parcourues.
**Règle** : mettre en driving (outer) la table qui retourne le moins de lignes après WHERE.
**Exemple** :
```sql
-- ✅ si le filtre sur ol ne retourne que 50 lignes sur 10M :
FROM (SELECT * FROM order_line WHERE product_id = 42) ol JOIN orders o ON ...
```
**GAIN** : 1M accès à la 2ème table → 50. I/O divisé par 20 000.
**Source** : b10736 (driving table, join order).

### RC-3 — Ordre du WHERE : sélectivité décroissante
**Problème** : filtrer tard = traiter des lignes inutiles dans les étapes suivantes.
**Règle** : conditions indexées/égalités d'abord, plages ensuite, non-sargables en dernier.
**GAIN** : moins de lignes intermédiaires = moins de CPU dans jointures/tris/agrégats suivants.
**Source** : b10736 ch.22 (optimiseur, évaluation des prédicats).

## 2. Structure physique des lignes

### RC-4 — Éviter le row chaining et la row migration
**Problème** : ligne > bloc = chaînage (N blocs pour 1 ligne) ; UPDATE qui agrandit = migration (I/O + fragmentation).
**Règle** : PCTFREE adapté (0 read-only, 20-30% si UPDATE) ; LOB plutôt que LONG ; colonnes larges en dernier.
**GAIN** : pas de chaînage = 1 bloc par ligne. Pas de migration = zéro I/O de déplacement.
**Source** : DBA I 11-12 : *"LONGs are primarily stored as chained row pieces."*

### RC-5 — Ordre des colonnes : fréquentes en premier, LOB en dernier/séparés
**Problème** : colonnes rarement utilisées en tête de ligne = lues inutilement.
**Règle** : colonnes fréquemment filtrées/triées en premier dans le CREATE TABLE ; LOB dans une table séparée.
**GAIN** : blocs plus efficaces, LOB non chargés quand non nécessaires.
**Source** : DBA I 9-11/11-12 (block contents).

## 3. PL/SQL avancé

### RC-6 — `%TYPE` / `%ROWTYPE` pour éviter les conversions implicites
**Problème** : types en dur = conversion implicite si le type colonne change = index inutilisable.
**Règle** : `v_id emp.empno%TYPE; v_emp emp%ROWTYPE;`
**GAIN** : préserve l'utilisation des index, évite les erreurs de type.
**Source** : PL/SQL Avancé ch.3.

### RC-7 — Curseurs paramétrés : filtrer côté serveur
**Problème** : curseur sans WHERE charge toute la table côté client.
**Règle** : `CURSOR c(p_dept NUMBER) IS SELECT * FROM emp WHERE deptno = p_dept;`
**GAIN** : seules les lignes utiles quittent le serveur (réseau + mémoire + CPU réduits).
**Source** : PL/SQL Avancé ch.6.6.

## 4. Hiérarchies et agrégats

### RC-8 — `CONNECT BY` plutôt qu'auto-jointures récursives
**Problème** : auto-jointure récursive = N lectures de la table (N = profondeur).
**Règle** : `START WITH ... CONNECT BY PRIOR ...` (pas de jointure dans le SELECT).
**GAIN** : 1 scan au lieu de N.
**Source** : SQL Avancé ch.2 : *"La requête SELECT ne doit pas contenir de jointure."*

### RC-9 — Vues matérialisées pour agrégats fréquents sur gros volumes
**Problème** : recalculer une agrégation sur 100M de lignes à chaque requête.
**Règle** : MV avec `REFRESH FAST` + `ENABLE QUERY REWRITE` + PCT.
**GAIN** : calcul 1× (refresh) au lieu de N× (requêtes). I/O et CPU ÷ ~N.
**Source** : b10736 ch.18.

## 5. Anti-patterns de structure

| ❌ | ✅ | GAIN |
|---|---|---|
| Table 500 colonnes | Normaliser (Merise) | moins de row chaining |
| `LONG` pour texte long | `CLOB` (locator + stockage séparé) | accès aléatoire, pas de chaînage |
| `SELECT *` dans vue fréquente | colonnes utiles | pas de LOB chargé |
| PCTFREE=10% sur table read-only | PCTFREE=0 | ~10% d'espace disque économisé |
| Curseur sans WHERE | curseur paramétré | moins de transfert réseau |
