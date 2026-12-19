# Règles PL/SQL — Procédures sobres

Format : **Problème → Règle → Exemple (❌→✅) → GAIN (avec statut de preuve) → Source**.

---

### Règle PLSQL-1 — `BULK COLLECT` + `FORALL` bornés, mémoire sous contrôle
**Problème** : chaque FETCH/INSERT individuel = 1 échange SQL↔PL/SQL par ligne.
**Règle** : lire par lots (`FETCH ... BULK COLLECT ... LIMIT`) et écrire par lots (`FORALL`) — avec collection déclarée, traitement du **dernier lot partiel**, arrêt propre sur collection vide, FORALL sur collection dense non vide et fermeture du curseur. Ne **jamais** charger une table entière en mémoire (`SELECT * BULK COLLECT` sans LIMIT peut saturer la PGA) : préférer un SQL ensembliste quand il préserve les règles métier.
**Exemple** :
```sql
-- ❌ FOR r IN (SELECT * FROM emp) LOOP INSERT INTO arch VALUES r; END LOOP;
-- ✅ Si aucun traitement par ligne : INSERT INTO arch SELECT * FROM emp;
-- ✅ Si un traitement PL/SQL par ligne est requis :
--    DECLARE
--      CURSOR c IS SELECT * FROM emp;
--      TYPE t_tab IS TABLE OF emp%ROWTYPE;
--      t t_tab;
--    BEGIN
--      OPEN c;
--      LOOP
--        FETCH c BULK COLLECT INTO t LIMIT 1000;
--        EXIT WHEN t.COUNT = 0;
--        FORALL i IN 1..t.COUNT INSERT INTO arch VALUES t(i);
--        -- le dernier lot partiel (t.COUNT < 1000) passe ici avant l'arrêt
--      END LOOP;
--      CLOSE c;
--    END;
```
Avec `PLSQL_OPTIMIZE_LEVEL` ≥ 2 (vérifier le paramètre de la base cible), l'optimiseur PL/SQL peut déjà lire une boucle `FOR` de curseur par paquets (comportement connu, absent de la documentation 19c : le confirmer par une trace) : le gain principal vient alors de `FORALL` côté écriture.
**GAIN** : réduction des échanges selon le nombre de lots et les instructions. **Non mesuré** : un ratio « N switches → 2 » n'est pas une mesure du CPU total.
**Source** : Oracle, Bulk SQL and bulk binding ; Oracle 19c, Bulk SQL and Bulk Binding — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/bulk-sql-and-bulk-binding.html

### Règle PLSQL-3 — Gérer les exceptions sans masquer les erreurs
**Problème** : une exception non gérée n'implique pas systématiquement le rollback de **toute** la transaction — cela dépend de la propagation, de l'appelant et des frontières transactionnelles.
**Règle** : documenter propagation et frontières ; ne pas valider silencieusement les réussites ni masquer les erreurs. Utiliser des savepoints uniquement si la reprise partielle est prévue ; conserver les informations d'erreur nécessaires.
**GAIN** : reprise ciblée quand prévue. **Non mesuré**.
**Source** : PL/SQL Avancé ch.3.5 ; Oracle, PL/SQL error handling ; Oracle 19c, Transaction Processing and Control — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/transaction-processing-and-control.html ; Oracle 19c, Exception Propagation — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/exception-propagation.html

### Règle PLSQL-4 — Regrouper les appels pour réduire les allers-retours client/serveur
**Problème** : chaque appel de procédure autonome depuis le client = 1 aller-retour réseau.
**Règle** : regrouper les traitements dans un package appelé une fois. Distinguer appels **client/serveur** et appels PL/SQL **internes** : un package ne réduit pas à lui seul les round-trips, et une procédure indépendante n'est pas rechargée à chaque appel. C'est l'interface en lot qui peut réduire les appels.
**GAIN** : N appels réseau → potentiellement 1. **Estimé avec hypothèses**.
**Source** : PL/SQL Avancé ch.5-6 ; Oracle 19c, Advantages of PL/SQL — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/advantages-pl-sql.html ; Oracle 19c, Reasons to Use Packages — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/reasons-use-packages.html

### Règle PLSQL-5 — Éviter le pattern curseur + procédure appelée dans la boucle
**Problème** : `FOR r IN (curseur) LOOP ma_proc(r.id); END LOOP` = N appels de procédure + N échanges.
**Règle** : remplacer par une opération ensembliste (UPDATE/INSERT...SELECT) quand elle préserve le métier.
**Exemple** :
```sql
-- ❌ boucle curseur qui appelle une procédure pour chaque ligne
-- ✅ UPDATE emp SET sal = sal * 1.1 WHERE ...;  -- une seule requête
```
**GAIN** : potentiellement 1 requête au lieu de N appels. **Non mesuré** par défaut.
**Source** : PL/SQL Avancé p.22 (anti-pattern PROCESS_EMPS) ; Oracle 19c, Minimizing CPU Overhead — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/minimizing-cpu-overhead.html

### Règle PLSQL-6 — DDL hors des transactions longues
**Problème** : `CREATE`/`DROP`/`ALTER` valident implicitement (auto-commit) et rompent la transaction en cours.
**Règle** : ne pas intercaler de DDL dans une grosse transaction DML.
**GAIN** : évite les réservations de ressources inutiles et les rollbacks partiels. **Non mesuré**.
**Source** : PL/SQL Avancé : un ordre DDL est auto-commit et non annulable par ROLLBACK ; Oracle 19c, Types of SQL Statements — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/Types-of-SQL-Statements.html
