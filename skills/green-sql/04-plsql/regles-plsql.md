# Règles PL/SQL — Procédures sobres

Format : **Problème → Règle → Exemple (❌→✅) → GAIN → Source**.

---

### Règle PLSQL-1 — `BULK COLLECT` + `FORALL` plutôt que boucle ligne à ligne
**Problème** : chaque FETCH/INSERT individuel = 1 context switch SQL↔PL/SQL (coûteux en CPU).
**Règle** : lire par lots (`BULK COLLECT INTO`) et écrire par lots (`FORALL`).
**Exemple** :
```sql
-- ❌ FOR r IN (SELECT * FROM emp) LOOP INSERT INTO arch VALUES r; END LOOP;  -- N switches
-- ✅ SELECT * BULK COLLECT INTO t FROM emp;
--    FORALL i IN t.FIRST..t.LAST INSERT INTO arch VALUES t(i);  -- 2 switches
```
**GAIN** : N context switches → 2. Sur 100k lignes : 100 000 → 2 (CPU de switching ÷ 50 000).
**Source** : principe PL/SQL Avancé.

### Règle PLSQL-2 — COMMIT par lots, ni par ligne ni jamais
**Problème** : COMMIT par ligne = I/O redo/undo disque × N. Transaction géante = undo énorme + verrous longs.
**Règle** : COMMIT tous les N enregistrements (ex: 1000).
**Exemple** :
```sql
-- ❌ COMMIT; dans la boucle  → 100k I/O redo
-- ❌ un seul COMMIT à la fin → undo de 100k lignes
-- ✅ COMMIT tous les 1000  → 100 I/O redo
```
**GAIN** : 100 000 COMMIT → 100 = 1000× moins d'I/O redo/undo disque.
**Source** : PL/SQL Avancé ch.3.5 : *"Une transaction regroupe l'ensemble des ordres DML depuis le dernier COMMIT."*

### Règle PLSQL-3 — Gérer les exceptions sans annuler inutilement
**Problème** : une exception non traitée annule toute la transaction en cours.
**Règle** : bloc imbriqué avec `EXCEPTION` pour ne valider que ce qui a réussi.
**GAIN** : évite de retraiter les lignes déjà faites = CPU et I/O économisés.
**Source** : PL/SQL Avancé ch.3.5.

### Règle PLSQL-4 — Packages pour réduire les allers-retours réseau
**Problème** : chaque appel de procédure autonome = 1 aller-retour client↔serveur (réseau + parsing).
**Règle** : regrouper les traitements dans un package appelé une fois.
**GAIN** : N appels réseau → 1. Sur 1000 appels : 1000 round-trips → 1 (latence réseau ÷ 1000).
**Source** : PL/SQL Avancé ch.5-6.

### Règle PLSQL-5 — Éviter le pattern curseur + procédure appelée dans la boucle
**Problème** : `FOR r IN (curseur) LOOP ma_proc(r.id); END LOOP` = N appels de procédure + N context switches.
**Règle** : remplacer par une opération set-based (UPDATE/INSERT...SELECT).
**Exemple** :
```sql
-- ❌ boucle curseur qui appelle RAISE_SALARY(empno) pour chaque ligne (PL/SQL Avancé p.22)
-- ✅ UPDATE emp SET sal = sal * 1.1;  -- une seule requête
```
**GAIN** : N appels PL/SQL + N switches → 1 requête SQL. CPU divisé par N.
**Source** : PL/SQL Avancé p.22 (anti-pattern PROCESS_EMPS).

### Règle PLSQL-6 — DDL hors des transactions longues
**Problème** : `CREATE`/`DROP`/`ALTER` sont auto-commit → cassent la transaction en cours.
**Règle** : ne pas intercaler de DDL dans une grosse transaction DML.
**GAIN** : évite les réservations de ressources inutiles et les rollbacks partiels.
**Source** : PL/SQL Avancé : *"DROP FUNCTION est un ordre DDL, auto-commité, non annulable par ROLLBACK."*
