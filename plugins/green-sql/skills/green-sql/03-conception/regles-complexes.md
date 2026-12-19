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
**Source** : b10736 ch.24 (join methods, 24-66 à 24-77) ; Oracle 19c, Joins — https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/joins.html

### RC-2 — La forme textuelle ne fixe pas l'ordre des jointures
**Problème** : une sous-requête dans le FROM n'impose pas la driving table à l'optimiseur.
**Règle** : étudier cardinalités, sélectivité, statistiques et **plan réellement choisi** ; la forme textuelle ne détermine pas l'ordre d'exécution.
**Exemple** :
```sql
-- Le filtre sur ol réduira les lignes, mais c'est le plan qui décide de l'ordre réel :
FROM (SELECT * FROM order_line WHERE product_id = 42) ol JOIN orders o ON ...
```
**GAIN** : **non mesuré** ; un plan identique avant/après est un résultat acceptable.
**Source** : b10736 (driving table, join order) ; Oracle, query transformations ; Oracle 19c, Query Optimizer Concepts — https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/query-optimizer-concepts.html

### RC-3 — Rendre les filtres sargables, sans compter sur l'ordre d'écriture
**Problème** : une fonction appliquée à la colonne (`TO_CHAR(created_at,'YYYY') = '2026'`) ou un joker en tête (`LIKE '%gmail%'`) empêche l'accès par plage à un index B-tree : full scan probable. L'ordre d'écriture des prédicats et les parenthèses ne fixent pas l'ordre d'évaluation : ils définissent l'expression logique et peuvent changer le résultat.
**Règle** : écrire les conditions pour qu'un index puisse servir (égalité ou plage directement sur la colonne). Pour les plages de dates, utiliser un intervalle semi-ouvert. Sur une colonne avec fuseau horaire, les bornes suivent le fuseau de la session : l'écrire dans le littéral si le métier vise un fuseau précis. Un joker en tête ne devient pas sargable avec un index fonctionnel : il relève d'un index trigramme pour une sous-chaîne quelconque (`pg_trgm` sur PostgreSQL), d'un index plein texte (Oracle Text, FULLTEXT MySQL) si le métier cherche des mots entiers, ou d'un besoin revu avec le métier ; ne pas le réécrire en égalité sans accord métier. Ne pas utiliser l'ordre des `AND` pour empêcher une conversion dangereuse. Étudier le plan.
**Exemple** :
```sql
-- ❌ WHERE TO_CHAR(created_at,'YYYY') = '2026'   -- full scan
-- ✅ WHERE created_at >= DATE '2026-01-01' AND created_at < DATE '2027-01-01'
```
**GAIN** : full scan → index range scan possible, qui ne lit qu'une fraction de la table si le prédicat est sélectif. **Estimé avec hypothèses** : dépend de la sélectivité et de l'index choisi par l'optimiseur. Ne pas annoncer l'utilisation garantie d'un index.
**Source** : b10736 ch.22 ; SQL Avancé 4.5.1 ; Oracle, query transformations ; Oracle 19c, Optimizer Access Paths — https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/optimizer-access-paths.html

## 2. Structure physique des lignes

### RC-4 — PCTFREE adapté à la croissance réelle : éviter row migration et row chaining (Oracle)
**Problème** : un PCTFREE trop faible sur une table dont les UPDATE agrandissent les lignes provoque des migrations ; un PCTFREE trop élevé gaspille du stockage. Une ligne plus grande qu'un bloc est chaînée sur N blocs.
**Règle** : adapter PCTFREE au profil réel de croissance ; `CLOB` plutôt que `LONG`. Changer PCTFREE ne récupère pas instantanément de l'espace et ne garantit pas zéro migration. Distinguer row migration et row chaining. Sous ASSM, `PCTUSED` n'a pas le même rôle (SGBD-1).
**GAIN** : **non mesuré**. Un PCTFREE adapté réduit les migrations observées ; mesurer migrations et chaînages avant/après.
**Source** : DBA I 9-13/9-14, 11-12 ; Oracle, physical attributes clause ; Oracle 19c, Logical Storage Structures — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/logical-storage-structures.html ; Oracle 19c, physical_attributes_clause — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/physical_attributes_clause.html

## 3. PL/SQL avancé (Oracle)

### RC-6 — `%TYPE` / `%ROWTYPE` pour rester aligné sur le schéma (Oracle)
**Problème** : types en dur = conversion implicite si le type colonne change.
**Règle** : `v_id emp.empno%TYPE; v_emp emp%ROWTYPE;`
**GAIN** : évite les erreurs de type et les conversions implicites. **Non mesuré**.
**Source** : PL/SQL Avancé ch.3 ; Oracle 19c, %TYPE Attribute — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/TYPE-attribute.html ; Oracle 19c, %ROWTYPE Attribute — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/ROWTYPE-attribute.html

### RC-7 — Filtrer côté serveur (curseurs paramétrés, requêtes ensemblistes) (Oracle)
**Problème** : charger toute une table côté client = transfert réseau et mémoire inutiles.
**Règle** : `CURSOR c(p_dept NUMBER) IS SELECT ... FROM emp WHERE deptno = p_dept;` ou mieux, un traitement SQL ensembliste quand il préserve le métier. Distinguer appels client/serveur et appels PL/SQL internes : un package ne réduit pas à lui seul les round-trips, et un curseur PL/SQL serveur ne transfère pas automatiquement les données au client.
**GAIN** : seules les lignes utiles quittent le serveur. **Estimé avec hypothèses**.
**Source** : PL/SQL Avancé ch.6.6 ; Oracle 19c, Cursors Overview — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/cursors-overview.html ; Oracle 19c, Advantages of PL/SQL — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/advantages-pl-sql.html

## 4. Anti-patterns de structure

| ❌ | ✅ |
|---|---|
| Table 500 colonnes | Normaliser (Merise), préserver les instantanés métier |
| `LONG` pour texte long | `CLOB` (locator + stockage séparé) |
| `SELECT *` systématique dans vue fréquente | colonnes utiles |
| PCTFREE inadapté | PCTFREE selon la croissance réelle (Oracle) |
| Curseur sans WHERE | curseur paramétré ou traitement ensembliste |
