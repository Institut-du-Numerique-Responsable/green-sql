# Règles essentielles — Top 25 de l'écoconception SQL/SGBD

25 règles à impact environnemental maximal, classées par priorité.
Format de chaque règle : **Problème → Règle → Exemple → GAIN → Source**.

---

## TIER 1 — Impact 🔥 (appliquer systématiquement)

### Règle 1 — Ne jamais faire `SELECT *`
**Problème** : lire toutes les colonnes, y compris BLOB/CLOB/JSON inutiles, augmente les I/O disque et le transfert réseau.
**Règle** : lister explicitement seules les colonnes utilisées par l'application.
**Exemple** :
```sql
-- ❌ SELECT * FROM orders;  -- charge aussi raw_payload, internal_notes...
-- ✅ SELECT id, status, total_amount, created_at FROM orders;
```
**GAIN** : I/O disque et bande passante réduits de 10× à 1000× selon la largeur de la table (une colonne BLOB de 1 Mo × 1000 lignes = 1 Go transféré inutilement).
**Source** : principe fondamental, DBA I ch.9 (block contents).

### Règle 2 — Rendre les filtres sargables (pas de fonction sur les colonnes indexées)
**Problème** : `WHERE UPPER(email) LIKE '%gmail%'` empêche tout index → full table scan.
**Règle** : écrire les conditions pour qu'un index puisse être utilisé (égalité/plage directement sur la colonne).
**Exemple** :
```sql
-- ❌ WHERE TO_CHAR(created_at,'YYYY') = '2026'   -- full scan
-- ✅ WHERE created_at >= DATE '2026-01-01' AND created_at < DATE '2027-01-01'
```
**GAIN** : full scan (100% de la table lue) → index range scan (<1% de la table). Sur 10M de lignes : ~10 Go d'I/O → quelques Mo.
**Source** : pratiques-avancees.md #9 (sargabilité), b10736 ch.22.

### Règle 3 — `EXISTS (SELECT 1 ...)` plutôt que `IN` ou sous-requête corrélée
**Problème** : `IN` évalue toute la sous-requête ; une sous-requête corrélée s'exécute une fois PAR ligne externe.
**Règle** : utiliser `EXISTS` avec une constante (`SELECT 1`) pour les tests d'existence.
**Exemple** :
```sql
-- ❌ WHERE dept_id IN (SELECT id FROM dept)  -- évalue tout
-- ❌ WHERE EXISTS (SELECT e.id FROM dept ...)  -- lit une colonne inutile
-- ✅ WHERE EXISTS (SELECT 1 FROM dept d WHERE d.id = e.dept_id)  -- arrêt au 1er match
```
**GAIN** : N exécutions de sous-requête → arrêt précoce. Sur 100k lignes externes : 100k exécutions → ~1 exécution par match.
**Source** : Advanced SQL V1 4-19 : *"it is faster to select a constant than a column"*.

### Règle 4 — Schéma normalisé (Merise), pas de redondance
**Problème** : données dupliquées = stockage supplémentaire + écritures multiples + risque d'incohérence.
**Règle** : appliquer les règles de normalisation Merise (clé primaire, pas de dépendance partielle/transitive).
**Exemple** : ne pas stocker `customer_name` dans `orders` si on a déjà la table `customer`.
**GAIN** : volume de données stockées réduit directement ; chaque écriture ne met à jour qu'une seule ligne.
**Source** : Merise ch.3.2 (règles de normalisation).

### Règle 5 — Indexer uniquement ce qui sert, supprimer les index inutilisés
**Problème** : chaque index ralentit les INSERT/UPDATE/DELETE (maintenance = I/O redo) et occupe du disque.
**Règle** : indexer les colonnes de WHERE/JOIN/ORDER BY fréquentes et les clés étrangères ; auditer et supprimer les index jamais utilisés.
**Exemple** :
```sql
-- ✅ CREATE INDEX idx_emp_dept ON emp(deptno);  -- si WHERE deptno = ? fréquent
-- ✅ DROP INDEX idx_inutilise;  -- audit régulier (DBA I 12-30)
```
**GAIN** : chaque index supprimé = écritures plus rapides + espace disque libéré. Un index sur colonne jamais filtrée = 100% de coût, 0% de bénéfice.
**Source** : DBA I ch.12-14 (guidelines), 12-30 (unused indexes).

---

## TIER 2 — Impact ⚡ (fort)

### Règle 6 — `WITH` clause pour factoriser les blocs coûteux répétés
**Problème** : une sous-requête coûteuse répétée 2× dans la même requête est recalculée 2×.
**Règle** : utiliser `WITH nom AS (...)` pour définir une fois et réutiliser.
**Exemple** :
```sql
-- ✅ WITH agg AS (SELECT deptno, SUM(sal) s FROM emp GROUP BY deptno)
--    SELECT * FROM agg WHERE s > (SELECT AVG(s) FROM agg);
```
**GAIN** : 2 évaluations du bloc → 1. CPU et I/O temporaire divisés par 2 (ou plus).
**Source** : Advanced SQL V1 4-26 : *"The WITH clause... stores it in the user's temporary tablespace... improves performance."*

### Règle 7 — `UNION ALL` plutôt que `UNION` si pas de doublons à éliminer
**Problème** : `UNION` fait un tri + dédoublonnage même quand inutile.
**Règle** : utiliser `UNION ALL` quand les doublons sont impossibles ou acceptables.
**GAIN** : suppression d'un tri complet sur le résultat (CPU + I/O temporaire).
**Source** : SQL Avancé ch.4.2 : *"Les lignes doublons sont automatiquement retirées excepté avec UNION ALL."*

### Règle 8 — `GROUPING SETS` plutôt que `CUBE` quand tous les groupements ne servent pas
**Problème** : `CUBE(a,b,c)` calcule 2^3 = 8 groupements même si 3 seulement sont utiles.
**Règle** : utiliser `GROUPING SETS ((a,b),(a),(b))` pour ne calculer que les niveaux demandés, en une seule passe.
**GAIN** : 1 scan de la table au lieu de 2^N groupements calculés. CUBE sur 5 colonnes = 32 agrégats ; GROUPING SETS ciblé = 3.
**Source** : Advanced SQL V1 3-13 : *"Only one pass over the base table is required."*

### Règle 9 — ASSM (Automatic Segment-Space Management) sur tous les tablespaces
**Problème** : la gestion manuelle (free lists) gaspille de l'espace et génère de la contention.
**Règle** : créer les tablespaces avec `SEGMENT SPACE MANAGEMENT AUTO`.
**Exemple** :
```sql
CREATE TABLESPACE app DATAFILE 'app.dbf' SIZE 1G
  EXTENT MANAGEMENT LOCAL AUTOALLOCATE
  SEGMENT SPACE MANAGEMENT AUTO;
```
**GAIN** : meilleure densité des blocs (moins d'espace vide) = moins de blocs lus pour la même donnée. Meilleures perfs en INSERT concurrents.
**Source** : DBA I 9-16 à 9-18 : *"Better space utilization... Better performance for concurrent INSERT."*

### Règle 10 — PCTFREE adapté au profil de la table
**Problème** : PCTFREE=10% par défaut réserve de l'espace même sur les tables en lecture seule (gaspillage) ; trop faible = row migration (I/O).
**Règle** : PCTFREE=0 sur les tables en lecture seule ; augmenter (20-30%) si beaucoup d'UPDATE agrandissent les lignes.
**GAIN** : PCTFREE=0 sur une table de 10 Go = ~1 Go d'espace économisé. PCTFREE adapté = zéro row migration = zéro I/O de déplacement de ligne.
**Source** : DBA I 9-13/9-14.

### Règle 11 — `BULK COLLECT` + `FORALL` en PL/SQL
**Problème** : un FETCH ou INSERT individuel par ligne = 1 context switch SQL↔PL/SQL par ligne (coûteux en CPU).
**Règle** : lire par lots (`BULK COLLECT INTO`) et écrire par lots (`FORALL`).
**GAIN** : N context switches → 2. Sur 100k lignes : 100 000 → 2 (réduction de 99,998% du CPU de switching).
**Source** : principe PL/SQL, regles-plsql.md #1.

### Règle 12 — COMMIT par lots en PL/SQL
**Problème** : un COMMIT par ligne = I/O redo/undo disque à chaque itération. Une transaction géante = undo énorme.
**Règle** : COMMIT tous les N enregistrements (ex: 1000), ni ligne par ligne ni jamais.
**GAIN** : 100k COMMIT → 100 COMMIT = 1000× moins d'I/O redo/undo.
**Source** : PL/SQL Avancé ch.3.5.

### Règle 13 — Tables externes pour les traitements ponctuels de fichiers
**Problème** : charger un CSV en table = double stockage + phase de chargement gourmande.
**Règle** : utiliser `ORGANIZATION EXTERNAL` pour lire le fichier directement sans le charger.
**GAIN** : zéro copie en base, zéro I/O de chargement pour un traitement ponctuel.
**Source** : Advanced SQL V1 ch.6-18 à 6-23.

### Règle 14 — `TRUNCATE` plutôt que `DELETE FROM` pour vider une table
**Problème** : `DELETE` supprime ligne par ligne (redo/undo par ligne) et conserve le high-water mark (espace non libéré).
**Règle** : `TRUNCATE TABLE t;` pour vider complètement.
**GAIN** : I/O minimal (DDL), espace disque libéré immédiatement.
**Source** : DBA I ch.11-24.

### Règle 15 — Types de données au plus juste + `NOT NULL`
**Problème** : `VARCHAR2(4000)` pour un nom, `NUMBER` pour un âge → lignes plus longues = moins de lignes par bloc.
**Règle** : `VARCHAR2(50)`, `NUMBER(3)`, `DATE` (7 octets) plutôt que chaîne. `NOT NULL` quand toujours renseigné.
**GAIN** : lignes 2× plus courtes = 2× plus de lignes par bloc = 2× moins d'I/O pour lire la même quantité.
**Source** : regles-schema.md #4.

---

## TIER 3 — Impact ✅ (selon contexte)

### Règle 16 — Tablespace read-only pour les archives
**GAIN** : exclu des backups (moins de stockage backup), zéro redo/undo (pas d'écriture).
**Source** : DBA I 8-26.

### Règle 17 — Resource Manager pour plafonner le CPU par groupe
**GAIN** : évite qu'un batch monopolise le serveur ; pas besoin de surdimensionner le matériel.
**Source** : DBA I ch.14-28.

### Règle 18 — Shared Server pour nombreuses connexions courtes
**GAIN** : mémoire PGA partagée (pool) au lieu de N processus dédiés.
**Source** : DBA II ch.5.

### Règle 19 — GTT (Global Temporary Tables) pour résultats intermédiaires
**GAIN** : évite de re-scanner la grosse table source à chaque requête sur le résultat intermédiaire.
**Source** : DBA I ch.11-17.

### Règle 20 — Multitable INSERT pour l'ETL
**GAIN** : la source est lue 1 fois au lieu de N (vs N INSERT...SELECT séparés).
**Source** : Advanced SQL V1 6-4 : *"significant performance improvement over multiple INSERT...SELECT"*.

### Règle 21 — `NOLOGGING` pour opérations massives sur données reconstructibles
**GAIN** : zéro redo log = I/O disque économisé sur les gros volumes.
**Source** : DBA II ch.6/19.

### Règle 22 — Partitionnement des grosses tables
**GAIN** : partition pruning = seules les partitions utiles sont lues (voir regles-optimisation-oracle #1).
**Source** : b10736 ch.5 : *"dramatically reduces the amount of data retrieved from disk"*.

### Règle 23 — Pas de conversion implicite de type
**Problème** : `WHERE id = '123'` (id NUMBER) → conversion sur la colonne → index inutilisable.
**GAIN** : index utilisable = I/O minimal vs full scan.
**Source** : Intro SQL I/II.

### Règle 24 — Statistiques à jour (`DBMS_STATS`)
**GAIN** : bon plan d'exécution dès le départ = pas de full scan évitable. *"tables are not analyzed"* = mauvais plans (b10736).
**Source** : b10736 ch.13/17.

### Règle 25 — Tablespaces en `EXTENT MANAGEMENT LOCAL`
**GAIN** : les bitmaps ne génèrent pas d'undo (vs DICTIONARY) = moins d'I/O undo.
**Source** : DBA I 8-12 à 8-14.

---

## Anti-règles à bannir

| ❌ | ✅ |
|---|---|
| `SELECT *` | colonnes utiles uniquement |
| `WHERE UPPER(col) LIKE '%x%'` | condition sargable ou index fonctionnel |
| Sous-requête corrélée | jointure ou EXISTS |
| COMMIT dans une boucle | COMMIT par lots |
| Curseur + DML ligne à ligne | BULK COLLECT + FORALL |
| Index sur chaque colonne | index ciblé + audit |
| `UNION` quand `UNION ALL` suffit | `UNION ALL` |
| `CUBE` quand 3/8 groupements utiles | `GROUPING SETS` |
| `DELETE FROM t` pour vider | `TRUNCATE TABLE t` |
| Schéma dénormalisé sans justification | normaliser |
