# Règles essentielles — Top 25 de l'écoconception SQL/SGBD

25 règles à fort impact, classées par priorité. Chaque gain est classé :
**mesuré**, **estimé avec hypothèses**, ou **non mesuré**.
Format de chaque règle : **Problème → Règle → Exemple → GAIN → Source**.

---

## TIER 1 — Impact 🔥 (appliquer systématiquement, avec précautions)

### Règle 1 — Projeter uniquement les colonnes utiles
**Problème** : lire toutes les colonnes, y compris BLOB/CLOB/JSON inutiles, augmente le transfert réseau et le décodage client.
**Règle** : lister explicitement les colonnes utilisées par l'application. `SELECT *` peut rester intentionnel dans certains cas (ex. `EXISTS (SELECT * ...)`) : ne pas l'interdire par principe.
**Exemple** :
```sql
-- ❌ SELECT * FROM orders;  -- charge aussi raw_payload, internal_notes...
-- ✅ SELECT id, status, total_amount, created_at FROM orders;
```
**GAIN** : **non mesuré par défaut**. La projection réduit les octets transmis si l'application ne lit pas les colonnes retirées ; le nombre de blocs lus peut rester identique. Mesurer octets réseau et lectures logiques avant/après.
**Source** : principe fondamental, DBA I ch.9 (block contents).

### Règle 2 — Rendre les filtres sargables (pas de fonction sur les colonnes indexées)
**Problème** : `WHERE UPPER(email) LIKE '%gmail%'` empêche tout index B-tree → full table scan.
**Règle** : écrire les conditions pour qu'un index puisse être utilisé (égalité/plage directement sur la colonne). Pour les plages de dates Oracle `DATE`, utiliser un intervalle semi-ouvert.
**Exemple** :
```sql
-- ❌ WHERE TO_CHAR(created_at,'YYYY') = '2026'   -- full scan
-- ✅ WHERE created_at >= DATE '2026-01-01' AND created_at < DATE '2027-01-01'
```
**GAIN** : full scan (100% de la table lue) → index range scan possible (<1% de la table si sélectif). **Estimé avec hypothèses** : dépend de la sélectivité et de l'index réellement choisi par l'optimiseur. Ne pas annoncer l'utilisation garantie d'un index.
**Source** : pratiques-avancees.md #9 (sargabilité), b10736 ch.22.

### Règle 3 — Tester l'existence avec `EXISTS`, en comparant les plans
**Problème** : le choix entre `IN`, `EXISTS` et sous-requête corrélée dépend de la sémantique (NULL) et du plan choisi, pas d'une hiérarchie universelle.
**Règle** : préférer `EXISTS (SELECT 1 ...)` pour un test d'existence pur, mais comparer les plans ; `IN` et `EXISTS` peuvent devenir le même semi-join. `SELECT 1` exprime une intention, pas un gain garanti.
**Exemple** :
```sql
-- ✅ WHERE EXISTS (SELECT 1 FROM dept d WHERE d.id = e.dept_id)
```
**GAIN** : **non mesuré**. `EXISTS` peut s'arrêter au premier match ; vérifier le plan réel.
**Source** : Oracle, transformations de requêtes (query transformations).

### Règle 4 — Schéma normalisé (Merise), sans détruire les instantanés métier
**Problème** : données dupliquées = stockage supplémentaire + écritures multiples + risque d'incohérence.
**Règle** : appliquer les règles de normalisation Merise pour la redondance accidentelle — mais conserver les copies métier volontaires (prix facturé au moment de la commande, nom du client à date). Ne pas fusionner des tables fréquemment jointes sans preuve de bénéfice.
**Exemple** : ne pas stocker `customer_name` dans `orders` si on a déjà la table `customer` — sauf si l'instantané à date de commande est un besoin métier.
**GAIN** : volume de données stockées réduit directement pour la redondance accidentelle. **Non mesuré** par défaut.
**Source** : Merise ch.3.2 (règles de normalisation).

### Règle 5 — Index ciblés, décisions vérifiables (pas de prescription automatique)
**Problème** : chaque index ralentit les INSERT/UPDATE/DELETE (maintenance = redo) et occupe du disque — mais un index justifié (valeur rare, composite, contrainte, requête couvrante) peut être bénéfique même sur une petite table ou une colonne peu cardinale.
**Règle** : indexer selon la sélectivité du prédicat, pas seulement la cardinalité de la colonne. L'absence d'utilisation observée ne prouve pas l'inutilité : vérifier la période d'observation, les traitements rares, les contraintes PK/UNIQUE et les dépendances FK avant toute suppression. Ne jamais exécuter un DROP INDEX pendant un audit.
**Exemple** :
```sql
-- ✅ CREATE INDEX idx_emp_dept ON emp(deptno);  -- si WHERE deptno = ? fréquent et sélectif
```
**GAIN** : un index supprimé après preuve = écritures plus rapides + espace disque libéré. **Non mesuré** : retirer un ratio fictif (ex. « 20 % d'I/O économisé »).
**Source** : DBA I ch.12-14 (guidelines), 12-30 (unused indexes).

---

## TIER 2 — Impact ⚡ (fort)

### Règle 6 — `WITH` (CTE) pour factoriser, sans garantie de calcul unique
**Problème** : un bloc coûteux peut être recalculé à chaque occurrence s'il est inliné.
**Règle** : utiliser `WITH nom AS (...)` pour factoriser — mais une CTE peut être fusionnée/inlinée ou matérialisée selon le moteur, sa version et le plan. Vérifier les recalculs effectifs.
**Exemple** :
```sql
-- ✅ WITH agg AS (SELECT deptno, SUM(sal) s FROM emp GROUP BY deptno)
--    SELECT * FROM agg WHERE s > (SELECT AVG(s) FROM agg);
```
**GAIN** : **non mesuré**. Peut diviser les évaluations par le nombre d'occurrences si la CTE est matérialisée ; aucun gain garanti sinon.
**Source** : Advanced SQL V1 4-26 ; Oracle, query transformations.

### Règle 7 — `UNION ALL` quand la multiplicité est acceptable
**Problème** : `UNION` déclenche un dédoublonnage (tri ou hash) même quand inutile.
**Règle** : utiliser `UNION ALL` quand les doublons sont impossibles ou acceptables. `UNION`, `UNION ALL`, `INTERSECT` et `MINUS` n'ont pas la même sémantique : ne changer que si la multiplicité demandée l'autorise.
**GAIN** : suppression d'un dédoublonnage complet. **Estimé avec hypothèses** : dépend du volume et de l'algorithme choisi.
**Source** : SQL Avancé ch.4.2.

### Règle 8 — `GROUPING SETS` ciblé plutôt que `CUBE` systématique
**Problème** : `CUBE(a,b,c)` calcule 2^3 = 8 ensembles de groupement même si seuls certains servent.
**Règle** : utiliser `GROUPING SETS ((a,b),(a),(b))` pour ne calculer que les niveaux demandés. Attention : CUBE à n colonnes produit 2^n **ensembles de groupement**, pas obligatoirement 2^n scans. Utiliser `GROUPING()` pour distinguer un NULL de sous-total d'un NULL réel.
**GAIN** : moins d'agrégats calculés, potentiellement moins de travail. **Non mesuré** par défaut.
**Source** : Advanced SQL V1 3-13.

### Règle 9 — ASSM sur les tablespaces compatibles (Oracle)
**Problème** : la gestion manuelle (free lists) génère de la contention en INSERT concurrents.
**Règle** : créer les tablespaces concernés avec `SEGMENT SPACE MANAGEMENT AUTO`. ASSM concerne les objets/tablespaces compatibles — ne pas le prescrire « partout » ni le transposer à d'autres moteurs. Sous ASSM, `PCTUSED` n'a pas le même rôle.
**Exemple** :
```sql
CREATE TABLESPACE app DATAFILE 'app.dbf' SIZE 1G
  EXTENT MANAGEMENT LOCAL AUTOALLOCATE
  SEGMENT SPACE MANAGEMENT AUTO;
```
**GAIN** : meilleure densité et concurrence en INSERT. **Estimé avec hypothèses** : dépend de la charge concurrente.
**Source** : DBA I 9-16 à 9-18.

### Règle 10 — PCTFREE adapté à la croissance réelle (Oracle)
**Problème** : PCTFREE trop faible sur une table soumise à des UPDATE agrandissant les lignes provoque migrations/chaining ; trop élevé gaspille du stockage.
**Règle** : adapter PCTFREE au profil réel de croissance. Changer PCTFREE ne récupère pas instantanément de l'espace et ne garantit pas zéro migration. Distinguer row migration et row chaining.
**GAIN** : **non mesuré**. Un PCTFREE adapté réduit les migrations observées ; mesurer les chaînages avant/après.
**Source** : DBA I 9-13/9-14.

### Règle 11 — `BULK COLLECT` + `FORALL` bornés en PL/SQL
**Problème** : un FETCH ou INSERT individuel par ligne = un échange SQL↔PL/SQL par ligne.
**Règle** : lire par lots (`FETCH ... BULK COLLECT ... LIMIT`) et écrire par lots (`FORALL`), avec traitement du dernier lot partiel et arrêt propre sur collection vide. Ne jamais charger une table entière en mémoire sans limite (`SELECT * BULK COLLECT` sans LIMIT peut saturer la PGA) : préférer un SQL ensembliste quand il préserve le métier.
**GAIN** : réduction des échanges selon le nombre de lots. **Non mesuré** : un ratio « N switches → 2 » n'est pas une mesure du CPU total.
**Source** : Oracle, Bulk SQL and bulk binding.

### Règle 12 — Frontière de transaction selon le besoin métier (PL/SQL)
**Problème** : un COMMIT par ligne = I/O redo/undo à chaque itération ; une transaction géante = undo énorme et non récupérable par simple ROLLBACK.
**Règle** : choisir la frontière de commit d'après le **contrat métier** (atomicité, reprise, idempotence), pas d'après un nombre fixe. Ne jamais imposer « COMMIT tous les 1000 enregistrements » comme règle universelle. Un COMMIT final unique peut être correct.
**GAIN** : moins de commits peut réduire les attentes de synchronisation du redo ; cela ne divise pas le volume redo/undo des DML par le même facteur. **Non mesuré** par défaut.
**Source** : PL/SQL Avancé ch.3.5 ; Oracle, PL/SQL error handling.

### Règle 13 — Tables externes pour les lectures ponctuelles de fichiers (Oracle)
**Problème** : charger un CSV en table = double stockage + phase de chargement.
**Règle** : `ORGANIZATION EXTERNAL` évite la copie persistante mais génère des **lectures réelles** sur le fichier à chaque accès — ce n'est pas gratuit.
**GAIN** : zéro copie en base pour un traitement ponctuel ; coût en lectures externes à mesurer. **Non mesuré** par défaut.
**Source** : Advanced SQL V1 ch.6-18 à 6-23.

### Règle 14 — `TRUNCATE` : opération DDL à manier avec précaution (Oracle)
**Problème** : `DELETE` supprime ligne par ligne (redo/undo par ligne). Mais `TRUNCATE` sur table ordinaire est une opération **DDL** : effets transactionnels différents, pas de rollback simple, pas les mêmes triggers/contraintes qu'un DELETE.
**Règle** : ne pas remplacer automatiquement DELETE par TRUNCATE. Vérifier FK, droits, besoin de rollback, portée de suppression et **autorisation explicite** avant toute exécution. Distinguer espace réutilisable dans le tablespace et taille de fichier rendue au système. Ne pas généraliser à PostgreSQL.
**GAIN** : I/O minimal sur le volume supprimé. **Non mesuré** ; ne jamais garantir « espace disque libéré immédiatement » au niveau fichier.
**Source** : DBA I ch.11-24 ; Oracle, TRUNCATE TABLE.

### Règle 15 — Types de données au plus juste (sans affirmation physique universelle)
**Problème** : des types surdimensionnés alourdissent le domaine et peuvent impacter certains buffers/estimations.
**Règle** : choisir `VARCHAR2(50)`, `NUMBER(3)`, `DATE` plutôt que chaîne quand le domaine le permet. Oracle `VARCHAR2` stocke une valeur de **longueur variable** : déclarer 4000 au lieu de 50 ne réserve pas 4000 octets par ligne. `NOT NULL` exprime une contrainte métier ; son effet physique dépend du moteur. Vérifier les données avant toute réduction de domaine.
**GAIN** : **non mesuré** — aucune réduction de taille déclarée n'est une économie physique automatique.
**Source** : regles-schema.md ; Oracle, Data Types.

---

## TIER 3 — Impact ✅ (selon contexte)

### Règle 16 — Tablespace read-only pour les archives (avec sauvegarde initiale)
**Règle** : une archive exige une **sauvegarde initiale** et une stratégie de restauration vérifiée. Le passage READ ONLY ne déplace ni ne purge les données d'une table active, et ne dispense pas des backups. Les économies ultérieures dépendent de la stratégie retenue.
**GAIN** : **non mesuré** ; dépend de la politique de sauvegarde.
**Source** : DBA I 8-26.

### Règle 17 — Resource Manager pour partager le CPU par groupe (Oracle)
**Règle** : une part de CPU allouée n'est pas automatiquement un plafond strict — décrire le mécanisme de la version cible.
**GAIN** : évite qu'un batch monopolise le serveur. **Non mesuré**.
**Source** : DBA I ch.14-28.

### Règle 18 — Shared Server pour nombreuses connexions courtes (Oracle)
**Règle** : distinguer PGA, UGA et SGA avec Shared Server — ne pas annoncer de pourcentage universel (ex. « 90 % de mémoire économisé »). Comparer avec le pooling applicatif.
**GAIN** : mémoire processus remplacée par un pool partagé. **Estimé avec hypothèses** selon la charge.
**Source** : DBA II ch.5.

### Règle 19 — GTT pour résultats intermédiaires (Oracle)
**Règle** : une GTT a un coût de population, de temp/undo, une durée (session ou transaction) et un nettoyage à prévoir avec le pooling. Réutiliser un résultat n'est pas gratuit.
**GAIN** : évite de re-scanner la source à chaque requête — coût de la GTT à comptabiliser. **Non mesuré**.
**Source** : DBA I ch.11-17.

### Règle 20 — Multitable INSERT pour l'ETL (Oracle)
**GAIN** : la source peut être lue une fois au lieu de N. **Estimé avec hypothèses** selon le plan.
**Source** : Advanced SQL V1 6-4.

### Règle 21 — `NOLOGGING` : propriété de table + chargement direct-path, scénario autorisé uniquement (Oracle)
**Règle** : `INSERT /*+ APPEND */ INTO t NOLOGGING` n'active pas le mode NOLOGGING par cette position. Opérations distinctes : poser la propriété de table (`ALTER TABLE staging NOLOGGING`), puis charger en direct-path (`INSERT /*+ APPEND */`), puis restaurer la politique de journalisation convenue. Le COMMIT appartient au contrat du chargement. Repasser en LOGGING ne recrée pas le redo manquant. Prévoir sauvegarde ou reconstruction selon la politique de reprise. Ne jamais garantir « zéro redo ».
**GAIN** : redo réduit sur les opérations éligibles, redo résiduel existe. **Non mesuré** ; ne pas employer l'absence de criticité comme seule condition.
**Source** : DBA II ch.6/19 ; Oracle, logging_clause.

### Règle 22 — Partitionnement justifié par des mesures (Oracle)
**Règle** : une grosse table n'exige pas automatiquement un partitionnement. Justifier par pruning observé, maintenance et contraintes de version/édition.
**GAIN** : partition pruning = seules les partitions utiles lues. **Estimé avec hypothèses** ; mesurer avant/après.
**Source** : b10736 ch.5.

### Règle 23 — Éviter les conversions implicites de type
**Problème** : comparer une colonne `NUMBER` à une chaîne peut empêcher l'index — mais Oracle ne convertit pas systématiquement la colonne numérique ; inspecter les prédicats du plan.
**Règle** : employer des binds du bon type, traiter explicitement les conversions des colonnes texte vers NUMBER et les erreurs de données.
**GAIN** : index utilisable = I/O potentiellement réduit. **Non mesuré** par défaut.
**Source** : Intro SQL I/II ; Oracle, Data Types.

### Règle 24 — Statistiques à jour (`DBMS_STATS`, Oracle)
**Règle** : des statistiques à jour aident l'optimiseur — elles ne garantissent pas qu'un index sera choisi. Un full scan n'est pas nécessairement mauvais. Examiner estimation vs réalité, distribution et coût de collecte ; éviter les collectes globales aveugles.
**GAIN** : meilleurs plans dès le départ, sans garantie. **Non mesuré**.
**Source** : b10736 ch.13/17.

### Règle 25 — Tablespaces en `EXTENT MANAGEMENT LOCAL` (Oracle)
**GAIN** : les bitmaps ne génèrent pas d'undo (vs DICTIONARY) = moins d'I/O undo. **Estimé avec hypothèses**.
**Source** : DBA I 8-12 à 8-14.

---

## Anti-patterns à bannir

| ❌ | ✅ |
|---|---|
| `SELECT *` systématique | colonnes utiles uniquement |
| `WHERE UPPER(col) LIKE '%x%'` | condition sargable ou index fonctionnel |
| Sous-requête corrélée systématique | `EXISTS` ou jointure selon sémantique et plan |
| COMMIT toutes les N lignes imposé | frontière de commit selon le contrat métier |
| Curseur + DML ligne à ligne | `BULK COLLECT` borné + `FORALL` |
| Index sur chaque colonne | index ciblé, décisions vérifiables |
| `UNION` quand `UNION ALL` suffit | `UNION ALL` si la multiplicité le permet |
| `CUBE` quand quelques groupements suffisent | `GROUPING SETS` ciblé |
| `DELETE FROM t` pour vider sans vérification | `TRUNCATE` uniquement après vérification FK/droits/autorisation |
| Schéma dénormalisé sans justification | normaliser la redondance accidentelle, préserver les instantanés métier |
