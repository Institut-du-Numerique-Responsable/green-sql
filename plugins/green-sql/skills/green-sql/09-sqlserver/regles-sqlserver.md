# Règles SQL Server

Format : **Problème → Règle → Exemple → GAIN (avec statut de preuve) → Source**.
Ces règles concernent **SQL Server** et Azure SQL. Plusieurs dépendent de la version
ou du niveau de compatibilité de la base : le vérifier avant de conclure. Ne pas y
transposer de conseil Oracle, PostgreSQL ou Db2. Les règles génériques (GEN) et les
règles SQL portables s'appliquent aussi.

---

### MSSQL-1 — Lire le plan réel et les lectures, pas seulement l'estimation
**Problème** : un plan estimé ne dit pas combien de pages la requête a lues.
**Règle** : sur un environnement de **test autorisé**, activer `SET STATISTICS IO ON` et `SET STATISTICS TIME ON`, puis lire le plan réel : lectures logiques et physiques par table, temps CPU, lignes estimées contre lignes réelles. Ces commandes exécutent la requête ; pour un DML, encadrer par `BEGIN TRAN` … `ROLLBACK`.
**GAIN** : **mesuré** si la requête tourne sur des données représentatives avec un protocole avant/après ; sinon non mesuré.
**Source** : Microsoft, SET STATISTICS IO — https://learn.microsoft.com/en-us/sql/t-sql/statements/set-statistics-io-transact-sql

### MSSQL-2 — Repérer les requêtes au coût cumulé le plus élevé avec le Query Store
**Problème** : sans historique d'exécution, l'audit vise la requête la plus lente à l'unité, pas celle qui coûte le plus au total.
**Règle** : lire, sans rien modifier, les vues du Query Store (`sys.query_store_runtime_stats`, `sys.query_store_query_text`) : nombre d'exécutions, durée, CPU et lectures par requête. Trier par coût total et noter la période couverte. Si le Query Store est désactivé, proposer son activation sans le faire pendant un audit.
**GAIN** : la fréquence d'exécution devient **mesurée** au lieu d'estimée, et le classement par impact (`SKILL.md`, section 3) repose sur des données.
**Source** : Microsoft, Monitor performance by using the Query Store — https://learn.microsoft.com/en-us/sql/relational-databases/performance/monitoring-performance-by-using-the-query-store

### MSSQL-3 — Conversions implicites : aligner le type du paramètre sur la colonne
**Problème** : quand deux types diffèrent, SQL Server convertit celui de précédence la plus basse. `nvarchar` passe avant `varchar` : un paramètre `nvarchar` comparé à une colonne `varchar` fait convertir la colonne. L'effet dépend de la collation de la colonne : avec une collation SQL (`SQL_...`), l'index ne sert plus à un accès direct ; avec une collation Windows, la recherche d'index reste possible, un peu moins efficace. Le cas est fréquent quand le pilote envoie ses chaînes en Unicode, comme le pilote JDBC par défaut.
**Règle** : déclarer le paramètre du type exact de la colonne. Chercher `CONVERT_IMPLICIT` dans les prédicats du plan, puis regarder si l'opérateur est un parcours ou une recherche d'index. Voir GEN-8 pour les effets sur le résultat.
**Exemple** :
```sql
-- ❌ colonne code varchar(20) ; paramètre envoyé en nvarchar
--    WHERE code = @p            -- CONVERT_IMPLICIT sur la colonne
-- ✅ déclarer @p varchar(20) côté appelant
```
**GAIN** : parcours d'index → recherche d'index avec une collation SQL ; gain faible avec une collation Windows. **Estimé avec hypothèses** ; comparer les lectures logiques avant/après.
**Source** : Microsoft, Data type precedence — https://learn.microsoft.com/en-us/sql/t-sql/data-types/data-type-precedence-transact-sql ; JDBC, `sendStringParametersAsUnicode` — https://learn.microsoft.com/en-us/sql/connect/jdbc/setting-the-connection-properties ; effet de la collation, réponses sur Microsoft Q&A — https://learn.microsoft.com/en-us/answers/questions/640059/nvarchar-convert-to-varchar-cause-index-scan

### MSSQL-4 — Paramétrer le SQL dynamique avec `sp_executesql`
**Problème** : un texte SQL construit avec ses valeurs change à chaque appel ; chaque variante se compile à part.
**Règle** : passer les valeurs en paramètres à `sp_executesql` : le texte reste constant et l'optimiseur peut réutiliser le plan. Un plan réutilisé a été compilé pour les premières valeurs reçues : si la distribution est très inégale, étudier le cas avant d'ajouter `OPTION (RECOMPILE)`, qui paie une compilation à chaque exécution. Les noms d'objets ne se paramètrent pas : les valider.
**GAIN** : potentiellement moins de compilations. **Non mesuré** par défaut.
**Source** : Microsoft, sp_executesql — https://learn.microsoft.com/en-us/sql/relational-databases/system-stored-procedures/sp-executesql-transact-sql ; Query processing architecture guide — https://learn.microsoft.com/en-us/sql/relational-databases/query-processing-architecture-guide

### MSSQL-5 — `SET NOCOUNT ON` dans les procédures et les boucles
**Problème** : après chaque instruction, SQL Server envoie au client le nombre de lignes touchées. Dans une procédure à boucle, ces messages s'accumulent sur le réseau.
**Règle** : placer `SET NOCOUNT ON` en tête des procédures qui n'ont pas besoin de ce compte. Vérifier que l'appelant ne le lit pas.
**GAIN** : trafic réseau réduit sur les procédures à nombreuses instructions. **Estimé avec hypothèses**.
**Source** : Microsoft, SET NOCOUNT — https://learn.microsoft.com/en-us/sql/t-sql/statements/set-nocount-transact-sql

### MSSQL-6 — Index filtrés et colonnes incluses
**Problème** : un index non clusterisé classique couvre toutes les lignes, et la requête retourne lire la table pour les colonnes absentes de l'index.
**Règle** : un index filtré (`CREATE INDEX ... WHERE <prédicat>`) n'indexe que le sous-ensemble interrogé ; il est plus petit et moins coûteux à maintenir. `INCLUDE (...)` ajoute des colonnes hors clé pour couvrir la requête. Proposer l'index avec son coût en écriture et en stockage ; ne pas le créer pendant un audit.
**GAIN** : index plus petit, lectures et maintenance réduites. **Estimé avec hypothèses**.
**Source** : Microsoft, Create filtered indexes — https://learn.microsoft.com/en-us/sql/relational-databases/indexes/create-filtered-indexes ; Create indexes with included columns — https://learn.microsoft.com/en-us/sql/relational-databases/indexes/create-indexes-with-included-columns

### MSSQL-7 — Index manquants et index inutilisés : des pistes, pas des ordres
**Problème** : créer chaque index suggéré, ou supprimer chaque index sans lecture, dégrade les écritures ou casse un traitement rare.
**Règle** : les suggestions d'index manquants reposent sur l'estimation d'une seule requête et ne sont pas testées : les regrouper, puis vérifier sur la charge réelle. Pour l'usage, lire `sys.dm_db_index_usage_stats` en notant la date de démarrage du moteur : ses compteurs repartent de zéro à chaque démarrage. Appliquer IDX-3 avant toute suppression.
**GAIN** : écritures et stockage évités sur les index sans bénéfice. **Non mesuré** par défaut.
**Source** : Microsoft, Tune nonclustered indexes with missing index suggestions — https://learn.microsoft.com/en-us/sql/relational-databases/indexes/tune-nonclustered-missing-index-suggestions ; sys.dm_db_index_usage_stats — https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-views/sys-dm-db-index-usage-stats-transact-sql

### MSSQL-8 — Ne jamais ajouter `NOLOCK` par défaut
**Problème** : `WITH (NOLOCK)` autorise les lectures sales : la requête peut renvoyer des données jamais validées.
**Règle** : ne pas poser `NOLOCK` pour accélérer une requête. Choisir le niveau d'isolation d'après la cohérence exigée par le métier, avec le DBA. Traiter la cause de l'attente : transaction longue, index absent, parcours trop large.
**GAIN** : cohérence conforme au contrat métier. **Non mesuré**.
**Source** : Microsoft, Table hints — https://learn.microsoft.com/en-us/sql/t-sql/queries/hints-transact-sql-table

### MSSQL-9 — Fonctions scalaires T-SQL appelées par ligne
**Problème** : sans intégration au plan, une fonction scalaire s'exécute une fois par ligne, avec un changement de contexte à chaque appel.
**Règle** : à partir de SQL Server 2019 et du niveau de compatibilité 150, le moteur peut intégrer certaines fonctions scalaires au plan : vérifier que la fonction y est éligible. Sinon, la remplacer par une expression en ligne ou une fonction table en ligne, à résultat identique.
**GAIN** : N appels de fonction → une opération ensembliste. **Estimé avec hypothèses**.
**Source** : Microsoft, Scalar UDF inlining — https://learn.microsoft.com/en-us/sql/relational-databases/user-defined-functions/scalar-udf-inlining

### MSSQL-10 — Variables de table : estimation de cardinalité selon la version
**Problème** : avant SQL Server 2019, le plan se compile en supposant une seule ligne dans une variable de table. Avec des milliers de lignes, les jointures sont mal choisies.
**Règle** : au niveau de compatibilité 150 ou plus, la compilation différée utilise le nombre réel de lignes. En dessous, préférer une table temporaire pour un jeu volumineux réutilisé dans une jointure, et comparer les plans.
**GAIN** : meilleur plan quand l'estimation reflète le volume. **Non mesuré** par défaut.
**Source** : Microsoft, Intelligent query processing — https://learn.microsoft.com/en-us/sql/relational-databases/performance/intelligent-query-processing-details

### MSSQL-11 — Reconstruire un index seulement sur mesure
**Problème** : une reconstruction planifiée de tous les index consomme CPU, E/S et journal, sans gain garanti.
**Règle** : mesurer l'effet d'une réorganisation ou d'une reconstruction sur la charge, par exemple avec le Query Store avant et après. Si elle améliore les temps, essayer d'abord une mise à jour des statistiques, qui peut donner un gain proche à moindre coût. Aucune opération de maintenance pendant un audit.
**GAIN** : maintenance évitée quand elle n'apporte rien. **Non mesuré** ; décider sur mesures.
**Source** : Microsoft, Optimize index maintenance — https://learn.microsoft.com/en-us/sql/relational-databases/indexes/reorganize-and-rebuild-indexes
