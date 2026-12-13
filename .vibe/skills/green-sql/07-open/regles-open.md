# Règles SGBD open source — PostgreSQL, MySQL/MariaDB, SQLite

Format : **Problème → Règle → Exemple → GAIN (avec statut de preuve) → Source**.
Ces règles concernent des moteurs **open source** ; ne pas transposer de recommandations
Oracle (PL/SQL, ASSM, `DBMS_STATS`, `CONNECT BY`) vers ces moteurs, ni l'inverse.

---

### OPEN-1 — Lire le plan réellement exécuté, pas seulement estimé (PostgreSQL)
**Problème** : `EXPLAIN` seul donne des estimations ; optimiser sur des estimations peut aggraver les perfs.
**Règle** : utiliser `EXPLAIN (ANALYZE, BUFFERS)` sur un environnement de **test autorisé** — `ANALYZE` exécute réellement la requête (une SELECT peut appeler des fonctions à effets de bord). Comparer boucles, blocs lus (shared hit/read) et temps réel.
**GAIN** : **mesuré** si exécuté sur données réelles avec protocole avant/après ; sinon non mesuré.
**Source** : PostgreSQL, EXPLAIN — https://www.postgresql.org/docs/current/sql-explain.html

### OPEN-2 — Index partiels et couvrants (PostgreSQL)
**Problème** : un index classique couvre toute la table, y compris les lignes jamais filtrées.
**Règle** : créer un index **partiel** (`CREATE INDEX ... WHERE <prédicat fréquent>`) ou couvrant (`INCLUDE (...)`) quand le prédicat est stable. Vérifier que la requête correspond bien au prédicat partiel.
**Exemple** :
```sql
-- ✅ CREATE INDEX idx_orders_2026 ON orders (created_at) WHERE created_at >= DATE '2026-01-01';
```
**GAIN** : index plus petit = moins de stockage, écritures et lectures d'index. **Estimé avec hypothèses**.
**Source** : PostgreSQL, index partiels et INCLUDE — https://www.postgresql.org/docs/current/indexes-partial.html

### OPEN-3 — `EXPLAIN ANALYZE` et statistiques à jour (MySQL/MariaDB)
**Problème** : statistiques obsolètes → mauvais choix de plan (full scan au lieu d'index).
**Règle** : `ANALYZE TABLE t;` après des chargements massifs significatifs ; lire le plan avec `EXPLAIN FORMAT=JSON` (MySQL 8) ou `EXPLAIN` classique. Ne pas lancer de collecte globale aveugle.
**GAIN** : meilleur plan quand les stats reflètent la réalité. **Non mesuré** par défaut.
**Source** : MySQL/MariaDB, ANALYZE TABLE — https://dev.mysql.com/doc/refman/8.0/en/analyze-table.html

### OPEN-4 — Types et stockage : rester factuel (tous moteurs open source)
**Problème** : affirmer qu'un type "économise N octets" sans tenir compte du moteur est faux.
**Règle** : dimensionner les types au domaine métier (ex. `VARCHAR(50)` plutôt que `TEXT` quand 50 suffit), mais mesurer l'effet réel : selon le moteur, le stockage peut être variable, compressé, ou hors-ligne (TOAST côté PostgreSQL).
**GAIN** : **non mesuré** par défaut — aucune réduction déclarée n'est une économie physique automatique.
**Source** : documentation officielle de chaque moteur (PostgreSQL TOAST, MySQL storage engine).

### OPEN-5 — Transactions : frontière selon le contrat métier (tous moteurs)
**Problème** : un COMMIT par ligne = I/O de journalisation à chaque itération ; une transaction géante = journal/undo énorme.
**Règle** : choisir la frontière de commit d'après le besoin métier (atomicité, reprise, idempotence), jamais d'après un nombre fixe. En PostgreSQL, les transactions longues créent aussi du nettoyage de vacuum différé.
**GAIN** : **non mesuré** ; dépend du contrat transactionnel et du moteur.
**Source** : PostgreSQL, VACUUM et gestion des transactions — https://www.postgresql.org/docs/current/sql-vacuum.html

### OPEN-6 — Requêtes ensemblistes et CTE (tous moteurs open source)
**Problème** : traiter ligne par ligne côté applicatif multiplie les allers-retours.
**Règle** : préférer `INSERT ... SELECT`, `UPDATE ... FROM` (PostgreSQL) ou les CTE ; en MySQL 8, les CTE peuvent être matérialisées ou fusionnées selon le plan — vérifier avec `EXPLAIN`. Ne pas supposer qu'une CTE est toujours calculée une seule fois.
**GAIN** : potentiellement moins d'allers-retours et de re-scans. **Non mesuré** par défaut.
**Source** : PostgreSQL, MySQL — documentation officielle des CTE et du planificateur.

### OPEN-7 — SQLite : propriétés relationnelles seulement, jamais de plan Oracle/PLSQL
**Problème** : utiliser SQLite pour "valider" des recommandations Oracle ou du PL/SQL est une erreur de méthode.
**Règle** : SQLite peut illustrer une **propriété relationnelle** (perte de lignes d'un INNER JOIN, NULL et NOT IN, multiplicité d'un UNION). Il ne valide jamais un plan Oracle ni du PL/SQL. Toujours le dire explicitement.
**GAIN** : rigueur méthodologique, pas un gain chiffré.
**Source** : principe de validation (docs/measurement.md).
