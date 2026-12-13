# Règles complexes — Jointures, structure physique, PL/SQL avancé

Format : **Problème → Règle → Exemple → GAIN (avec statut de preuve) → Source**.

---

## 1. Stratégie de jointure

### RC-1 — Choisir nested loop / hash join / sort merge selon les volumes réels
**Problème** : la mauvaise stratégie = I/O ou CPU excessifs.
**Règle** :
- **Nested loop** : petite table externe + index sur l'inner
- **Hash join** : deux volumes importants sans index adapté
- **Sort merge** : données déjà triées
**GAIN** : les choix dépendent des volumes **après filtre**, de la distribution, de la mémoire, des accès et des statistiques — ne pas déduire « 10 lignes externes = 10 blocs lus ». **Non mesuré** sans plan.
**Source** : b10736 ch.24 (join methods, 24-66 à 24-77).

### RC-2 — La forme textuelle ne fixe pas l'ordre des jointures
**Problème** : une sous-requête dans le FROM n'impose pas la driving table à l'optimiseur.
**Règle** : étudier cardinalités, sélectivité, statistiques et **plan réellement choisi** ; la forme textuelle ne détermine pas l'ordre d'exécution.
**Exemple** :
```sql
-- Le filtre sur ol réduira les lignes, mais c'est le plan qui décide de l'ordre réel :
FROM (SELECT * FROM order_line WHERE product_id = 42) ol JOIN orders o ON ...
```
**GAIN** : **non mesuré** ; un plan identique avant/après est un résultat acceptable.
**Source** : b10736 (driving table, join order) ; Oracle, query transformations.

### RC-3 — Sargabilité avant ordre d'écriture des prédicats
**Problème** : l'ordre d'évaluation des prédicats n'est pas garanti par l'ordre d'écriture dans le WHERE.
**Règle** : optimiser la sargabilité et étudier le plan ; ne pas utiliser l'ordre des `AND` pour empêcher une conversion dangereuse.
**GAIN** : **non mesuré**.
**Source** : b10736 ch.22 ; Oracle, query transformations.

## 2. Structure physique des lignes

### RC-4 — Éviter le row chaining et la row migration (Oracle)
**Problème** : ligne > bloc = chaînage (N blocs pour 1 ligne) ; UPDATE qui agrandit = migration.
**Règle** : PCTFREE adapté à la croissance réelle (voir règle essentielle 10) ; `CLOB` plutôt que `LONG`. Changer PCTFREE ne récupère pas instantanément de l'espace et ne garantit pas zéro migration. Distinguer migration et chaining.
**GAIN** : **non mesuré** ; mesurer les chaînages/migrations avant/après.
**Source** : DBA I 11-12 ; Oracle, physical attributes clause.

### RC-5 — Projection utile, sans affirmation sur l'ordre des colonnes
**Problème** : lire des colonnes inutiles (y compris des LOB) alourdit le transfert et le décodage.
**Règle** : projeter les seules colonnes utiles. L'ordre des colonnes dans la table ne garantit pas d'éviter les lectures de blocs ni le chargement d'un LOB : distinguer projection, stockage in-row/out-of-row et effet des NULL terminaux. Séparer une table seulement sur preuve de bénéfice, avec le coût des jointures évalué.
**GAIN** : octets réseau et décodage client réduits. **Non mesuré** sur les lectures physiques.
**Source** : DBA I 9-11/11-12 (block contents).

## 3. PL/SQL avancé

### RC-6 — `%TYPE` / `%ROWTYPE` pour rester aligné sur le schéma
**Problème** : types en dur = conversion implicite si le type colonne change.
**Règle** : `v_id emp.empno%TYPE; v_emp emp%ROWTYPE;`
**GAIN** : évite les erreurs de type et les conversions implicites. **Non mesuré**.
**Source** : PL/SQL Avancé ch.3.

### RC-7 — Filtrer côté serveur (curseurs paramétrés, requêtes ensemblistes)
**Problème** : charger toute une table côté client = transfert réseau et mémoire inutiles.
**Règle** : `CURSOR c(p_dept NUMBER) IS SELECT ... FROM emp WHERE deptno = p_dept;` ou mieux, un traitement SQL ensembliste quand il préserve le métier. Distinguer appels client/serveur et appels PL/SQL internes : un package ne réduit pas à lui seul les round-trips, et un curseur PL/SQL serveur ne transfère pas automatiquement les données au client.
**GAIN** : seules les lignes utiles quittent le serveur. **Estimé avec hypothèses**.
**Source** : PL/SQL Avancé ch.6.6.

## 4. Hiérarchies et agrégats

### RC-8 — `CONNECT BY` pour les hiérarchies (Oracle)
**Problème** : une auto-jointure récursive peut multiplier les lectures.
**Règle** : `START WITH ... CONNECT BY PRIOR ...` ; ne pas interdire les jointures dans une requête hiérarchique. Documenter racines, cycles et version. Pas de nombre de scans garanti.
**GAIN** : **non mesuré** ; dépend du plan.
**Source** : Oracle, Hierarchical Queries.

### RC-9 — Vues matérialisées : éligibilité et coûts à vérifier (Oracle)
**Problème** : recalculer une agrégation sur un gros volume à chaque requête peut coûter cher.
**Règle** : vérifier l'éligibilité `REFRESH FAST`, les logs, la fraîcheur et le query rewrite. Comptabiliser le refresh, le stockage et les écritures. Pas de gain « ÷ nombre de lectures » garanti.
**GAIN** : calcul fait au refresh plutôt qu'à chaque requête — **estimé avec hypothèses**, à mesurer.
**Source** : b10736 ch.18.

## 5. Anti-patterns de structure

| ❌ | ✅ |
|---|---|
| Table 500 colonnes | Normaliser (Merise), préserver les instantanés métier |
| `LONG` pour texte long | `CLOB` (locator + stockage séparé) |
| `SELECT *` systématique dans vue fréquente | colonnes utiles |
| PCTFREE inadapté | PCTFREE selon la croissance réelle (Oracle) |
| Curseur sans WHERE | curseur paramétré ou traitement ensembliste |
