# Règles PL/SQL — Procédures sobres

Format : **Problème → Règle → Exemple (❌→✅) → GAIN (avec statut de preuve) → Source**.

---

### Règle PLSQL-1 — `BULK COLLECT` + `FORALL` bornés, mémoire sous contrôle
**Problème** : chaque FETCH/INSERT individuel = 1 échange SQL↔PL/SQL par ligne.
**Règle** : lire par lots (`FETCH ... BULK COLLECT ... LIMIT`) et écrire par lots (`FORALL`) — avec collection déclarée, traitement du **dernier lot partiel**, arrêt propre sur collection vide, FORALL sur collection dense non vide et fermeture du curseur. Ne **jamais** charger une table entière en mémoire (`SELECT * BULK COLLECT` sans LIMIT peut saturer la PGA) : préférer un SQL ensembliste quand il préserve les règles métier.
**Exemple** :
```sql
-- ❌ FOR r IN (SELECT * FROM emp) LOOP INSERT INTO arch VALUES r; END LOOP;
-- ✅ DECLARE
--      CURSOR c IS SELECT * FROM emp;
--      TYPE t_tab IS TABLE OF emp%ROWTYPE;
--      t t_tab;
--    BEGIN
--      OPEN c;
--      LOOP
--        FETCH c BULK COLLECT INTO t LIMIT 1000;
--        EXIT WHEN t.COUNT = 0;
--        FORALL i IN 1..t.COUNT INSERT INTO arch VALUES t(i);
--        -- traiter aussi le dernier lot partiel (t.COUNT < 1000)
--      END LOOP;
--      CLOSE c;
--    END;
```
**GAIN** : réduction des échanges selon le nombre de lots et les instructions. **Non mesuré** : un ratio « N switches → 2 » n'est pas une mesure du CPU total.
**Source** : Oracle, Bulk SQL and bulk binding.

### Règle PLSQL-2 — Frontière de commit selon le contrat métier (jamais imposée)
**Problème** : un COMMIT par ligne = I/O redo/undo à chaque itération ; une transaction géante = undo énorme et non récupérable par simple ROLLBACK.
**Règle** : la frontière de transaction vient du **besoin métier** (atomicité, reprise, idempotence, acceptation de validation partielle). Ne jamais imposer « COMMIT tous les N enregistrements » comme règle universelle. Un COMMIT final unique peut être correct. Moins de commits peut réduire les attentes de synchronisation du redo ; cela ne divise pas le volume redo/undo des DML par le même facteur.
**GAIN** : **non mesuré** ; dépend du contrat transactionnel.
**Source** : PL/SQL Avancé ch.3.5 ; Oracle, PL/SQL error handling.

### Règle PLSQL-3 — Gérer les exceptions sans masquer les erreurs
**Problème** : une exception non gérée n'implique pas systématiquement le rollback de **toute** la transaction — cela dépend de la propagation, de l'appelant et des frontières transactionnelles.
**Règle** : documenter propagation et frontières ; ne pas valider silencieusement les réussites ni masquer les erreurs. Utiliser des savepoints uniquement si la reprise partielle est prévue ; conserver les informations d'erreur nécessaires.
**GAIN** : reprise ciblée quand prévue. **Non mesuré**.
**Source** : PL/SQL Avancé ch.3.5 ; Oracle, PL/SQL error handling.

### Règle PLSQL-4 — Regrouper les appels pour réduire les allers-retours client/serveur
**Problème** : chaque appel de procédure autonome depuis le client = 1 aller-retour réseau.
**Règle** : regrouper les traitements dans un package appelé une fois. Distinguer appels **client/serveur** et appels PL/SQL **internes** : un package ne réduit pas à lui seul les round-trips, et une procédure indépendante n'est pas rechargée à chaque appel. C'est l'interface en lot qui peut réduire les appels.
**GAIN** : N appels réseau → potentiellement 1. **Estimé avec hypothèses**.
**Source** : PL/SQL Avancé ch.5-6.

### Règle PLSQL-5 — Éviter le pattern curseur + procédure appelée dans la boucle
**Problème** : `FOR r IN (curseur) LOOP ma_proc(r.id); END LOOP` = N appels de procédure + N échanges.
**Règle** : remplacer par une opération ensembliste (UPDATE/INSERT...SELECT) quand elle préserve le métier.
**Exemple** :
```sql
-- ❌ boucle curseur qui appelle une procédure pour chaque ligne
-- ✅ UPDATE emp SET sal = sal * 1.1 WHERE ...;  -- une seule requête
```
**GAIN** : potentiellement 1 requête au lieu de N appels. **Non mesuré** par défaut.
**Source** : PL/SQL Avancé p.22 (anti-pattern PROCESS_EMPS).

### Règle PLSQL-6 — DDL hors des transactions longues
**Problème** : `CREATE`/`DROP`/`ALTER` valident implicitement (auto-commit) et rompent la transaction en cours.
**Règle** : ne pas intercaler de DDL dans une grosse transaction DML.
**GAIN** : évite les réservations de ressources inutiles et les rollbacks partiels. **Non mesuré**.
**Source** : PL/SQL Avancé : un ordre DDL est auto-commit et non annulable par ROLLBACK.
