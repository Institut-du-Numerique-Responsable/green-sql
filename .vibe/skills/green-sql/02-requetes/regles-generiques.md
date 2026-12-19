# Règles génériques — Tous moteurs relationnels

Format : **Problème → Règle → Exemple (❌→✅) → GAIN (avec statut de preuve) → Source**.
Ces règles valent pour Oracle, PostgreSQL, MySQL/MariaDB, SQLite, SQL Server et Db2.
La syntaxe des exemples suit le standard SQL ; vérifier le dialecte du moteur cible.

---

### GEN-1 — Supprimer les requêtes N+1 (une requête par ligne)
**Problème** : l'application lit une liste, puis exécute une requête par élément (boucle applicative, chargement paresseux d'un ORM). N éléments = N+1 allers-retours réseau, N analyses et N exécutions.
**Règle** : charger les données liées en une requête ensembliste (jointure, `IN` sur la liste des clés, chargement groupé de l'ORM), ou appeler une procédure serveur qui traite le lot. Préserver la multiplicité : une jointure 1-N duplique les lignes parentes. Borner la liste des clés et le volume chargé.
**Exemple** :
```sql
-- ❌ SELECT id, customer_id FROM orders WHERE status = 'open';
--    puis, pour chaque commande : SELECT name FROM customer WHERE id = ?;
-- ✅ SELECT o.id, c.name
--    FROM orders o JOIN customer c ON c.id = o.customer_id
--    WHERE o.status = 'open';
```
**GAIN** : N+1 allers-retours → 1 ou quelques lots. **Estimé avec hypothèses** : dépend de N, de la latence réseau et du plan de la jointure. Compter les requêtes émises avant/après (journal de l'ORM, statistiques du SGBD).
**Source** : principe ; DBA II ch.5 ; documentation de l'ORM (fetch join, batch fetching).

### GEN-2 — Pagination par clé plutôt qu'OFFSET profond
**Problème** : `OFFSET k` lit, trie et écarte les k premières lignes à chaque page. Le coût croît avec la profondeur de page.
**Règle** : reprendre après la dernière clé lue, avec un ordre stable et unique (clé unique en dernier). Pour une clé composée, comparer toutes les composantes avec les mêmes directions et règles NULL. Garder `OFFSET` pour des pages peu profondes ou un accès direct à la page n exigé par le métier. Envisager un index sur la clé de tri sans le créer pendant un audit.
**Exemple** :
```sql
-- ❌ SELECT id, created_at FROM orders ORDER BY created_at, id
--    OFFSET 100000 ROWS FETCH FIRST 20 ROWS ONLY;
-- ✅ SELECT id, created_at FROM orders
--    WHERE (created_at, id) > (:last_created_at, :last_id)   -- comparaison de lignes : PostgreSQL, SQLite ≥ 3.15
--    ORDER BY created_at, id
--    FETCH FIRST 20 ROWS ONLY;
-- Oracle, Db2, SQL Server, MySQL : forme développée
-- (MySQL accepte la comparaison de lignes, mais peut n'utiliser qu'une partie de l'index :
--  comparer key_len dans EXPLAIN entre les deux formes)
-- (Oracle sans FETCH FIRST : borner avec ROWNUM sur une sous-requête triée)
--    WHERE created_at > :d OR (created_at = :d AND id > :i)
```
**GAIN** : lignes lues par page indépendantes de la profondeur, si un index sert l'ordre. **Estimé avec hypothèses** ; mesurer lignes lues et temps sur une page profonde.
**Source** : PostgreSQL, LIMIT and OFFSET — https://www.postgresql.org/docs/current/queries-limit.html ; MySQL, Row Constructor Expression Optimization — https://dev.mysql.com/doc/refman/8.4/en/row-constructor-optimization.html ; voir DB2-05 pour Db2 for z/OS.

### GEN-3 — Définir la rétention et purger les données sans usage
**Problème** : des données conservées sans limite occupent stockage, sauvegardes, index et maintenance (statistiques, réorganisations), à chaque cycle.
**Règle** : fixer avec le métier et le juridique une durée de conservation par catégorie de données. Archiver ou supprimer à l'échéance, par lots ou par partition, avec sauvegarde vérifiée. Ne jamais purger pendant un audit : proposer la politique et le protocole.
**Exemple** :
```sql
-- ✅ Proposition, à valider puis exécuter hors audit :
--    DELETE FROM audit_log WHERE logged_at < :date_limite_validee;  -- par lots
--    ou suppression d'une partition échue (Oracle, PostgreSQL, MySQL)
```
**GAIN** : stockage, volume de sauvegarde et maintenance réduits. **Non mesuré** par défaut ; mesurer la taille des segments et des sauvegardes avant/après. Une suppression ne rend pas toujours l'espace au système de fichiers.
**Source** : RGPD, art. 5.1.e (limitation de la conservation) — https://eur-lex.europa.eu/eli/reg/2016/679/oj ; CNIL, Les durées de conservation des données — https://www.cnil.fr/fr/les-durees-de-conservation-des-donnees ; documentation du moteur (partitionnement, purge).

### GEN-4 — Réutiliser les connexions via un pool
**Problème** : ouvrir une connexion par requête coûte authentification, création de processus ou de thread côté serveur et mémoire de session.
**Règle** : utiliser un pool de connexions dimensionné sur la concurrence réelle, pas sur un maximum arbitraire. Un pool trop grand dégrade le serveur (contention, mémoire). Réinitialiser l'état de session au retour dans le pool (tables temporaires, variables, transactions ouvertes).
**GAIN** : connexions créées → réutilisées. **Estimé avec hypothèses** ; mesurer connexions ouvertes par seconde et mémoire serveur.
**Source** : principe ; documentation du pool (HikariCP, PgBouncer) et du SGBD (connexions, mémoire de session).

### GEN-5 — Mettre en cache les résultats stables, avec une règle d'invalidation
**Problème** : relire à chaque appel une donnée qui change rarement (référentiel, paramétrage) répète le même travail.
**Règle** : mettre en cache côté application les résultats stables, avec une durée de vie ou une invalidation explicite. Ne pas mettre en cache une donnée dont la fraîcheur est exigée (solde, stock). Le cache consomme lui aussi mémoire et réseau : mesurer son taux de succès.
**GAIN** : requêtes répétées évitées. **Non mesuré** par défaut ; mesurer taux de succès et requêtes évitées.
**Source** : principe.

### GEN-6 — Écrire par lots plutôt que ligne à ligne
**Problème** : un `INSERT` par ligne depuis l'application = un aller-retour et une exécution par ligne.
**Règle** : utiliser l'`INSERT ... SELECT` ensembliste quand les données sont déjà en base. Sinon, regrouper les écritures : `INSERT` multi-lignes, lot du pilote (JDBC `addBatch`), `COPY` (PostgreSQL), `LOAD DATA` (MySQL). Borner la taille des lots ; la frontière de commit suit le contrat métier (GEN-7).
**Exemple** :
```sql
-- ❌ INSERT INTO t (a, b) VALUES (1, 'x');  -- répété N fois
-- ✅ INSERT INTO t (a, b) VALUES (1, 'x'), (2, 'y'), (3, 'z');  -- PostgreSQL, MySQL, SQLite, Db2, SQL Server
```
**GAIN** : N allers-retours → N / taille du lot. **Estimé avec hypothèses**.
**Source** : MySQL, Optimizing INSERT Statements — https://dev.mysql.com/doc/refman/8.0/en/insert-optimization.html ; PostgreSQL, Populating a Database — https://www.postgresql.org/docs/current/populate.html

### GEN-7 — Frontière de transaction selon le contrat métier
**Problème** : un COMMIT par ligne = une écriture synchrone du journal (redo, WAL, log) à chaque itération. Une transaction géante = journal et undo volumineux, verrous longs et reprise coûteuse ; un simple ROLLBACK ne la récupère pas sans coût.
**Règle** : choisir la frontière de commit d'après le **contrat métier** (atomicité, reprise, idempotence, acceptation d'une validation partielle), pas d'après un nombre fixe. Ne jamais imposer « COMMIT tous les N enregistrements » comme règle universelle. Un COMMIT final unique peut être correct. En PostgreSQL, une transaction longue retarde aussi le nettoyage par VACUUM. Sur Db2 z/OS, voir MF-5 pour les curseurs `WITH HOLD`. Sous Oracle, lire un curseur à travers des COMMIT sur la table qu'il parcourt expose à l'erreur ORA-01555.
**Exemple** :
```sql
-- ❌ FOR r IN (SELECT ...) LOOP UPDATE ...; COMMIT; END LOOP;  -- un commit par ligne
-- ✅ UPDATE ... WHERE ...; COMMIT;  -- une unité de travail métier, puis un commit
```
**GAIN** : moins de commits peut réduire les attentes de synchronisation du journal ; cela ne divise pas le volume de journal des DML par le même facteur. **Non mesuré** ; dépend du contrat transactionnel et du moteur.
**Source** : PL/SQL Avancé ch.3.5 ; Oracle, PL/SQL error handling ; PostgreSQL, VACUUM — https://www.postgresql.org/docs/current/sql-vacuum.html

### GEN-8 — Éviter les conversions implicites de type
**Problème** : comparer une colonne à une valeur d'un autre type peut empêcher l'usage de l'index. Le moteur choisit l'opérande qu'il convertit : Oracle et MySQL convertissent la colonne texte quand on la compare à un nombre, et l'index de cette colonne ne sert plus. PostgreSQL, depuis la version 8.3, refuse la comparaison `texte = entier` au lieu de convertir.
**Règle** : employer des paramètres liés du type de la colonne, y compris depuis un ORM ou un pilote. Inspecter les prédicats du plan pour repérer une conversion appliquée à la colonne. Traiter explicitement les conversions nécessaires et les erreurs de données. La correction peut changer le résultat : la comparaison numérique accepte aussi `'04471902'` ou `' 4471902'`, pas la comparaison de chaînes ; vérifier les données avant de corriger. Une valeur non numérique dans la colonne fait échouer la conversion (ORA-01722 sous Oracle).
**Exemple** :
```sql
-- ❌ WHERE phone_txt = 0612345678     -- colonne texte convertie : index ignoré (Oracle, MySQL)
-- ✅ WHERE phone_txt = '0612345678'
```
**GAIN** : index utilisable = I/O potentiellement réduit. **Non mesuré** par défaut.
**Source** : Oracle, Data Types ; MySQL, Type Conversion in Expression Evaluation — https://dev.mysql.com/doc/refman/8.4/en/type-conversion.html ; PostgreSQL, notes de version 8.3 — https://www.postgresql.org/docs/release/8.3.0/
