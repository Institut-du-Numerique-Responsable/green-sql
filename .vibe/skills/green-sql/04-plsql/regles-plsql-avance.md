# Règles PL/SQL avancé

Format : **Problème → Règle → Exemple (❌→✅) → GAIN → Source** (PL/SQL Avancé Supinfo).

---

### PL-A1 — Curseurs explicites : `EXIT WHEN` + `%ROWCOUNT` + `CLOSE`
**Problème** : boucle infinie ou sur toute la table sans contrôle.
**Règle** : `EXIT WHEN c%ROWCOUNT > 1000` ou `EXIT WHEN c%NOTFOUND`; toujours `CLOSE`.
**GAIN** : sortir tôt = moins de lignes traitées = moins de CPU/mémoire.
**Source** : PL/SQL Avancé ch.6.6.

### PL-A2 — Collections `TABLE OF %ROWTYPE` en package
**Problème** : re-requêter la même donnée plusieurs fois.
**Règle** : charger 1× en collection (`BULK COLLECT`), parcourir N× en mémoire.
**GAIN** : N requêtes SQL → 1. ⚠️ ne pas charger 10M de lignes en mémoire.
**Source** : PL/SQL Avancé ch.6.6.3.

### PL-A3 — `BULK COLLECT` + `FORALL`
**Problème** : 1 context switch SQL↔PL/SQL par ligne.
**Règle** : lecture par lots + écriture par lots.
**GAIN** : N switches → 2. Sur 100k lignes : 100 000 → 2.
**Source** : principe PL/SQL.

### PL-A4 — `SAVEPOINT` + `ROLLBACK TO`
**Problème** : tout annuler et tout refaire après une erreur partielle.
**Règle** : `SAVEPOINT sp; ... ROLLBACK TO sp;` pour annuler seulement la partie en erreur.
**GAIN** : évite de retraiter les lignes déjà faites = CPU/undo économisés.
**Source** : PL/SQL Avancé ch.3.5.

### PL-A5 — `PRAGMA AUTONOMOUS_TRANSACTION` pour audit/log
**Problème** : logger dans la transaction principale la ralentit (verrous, undo).
**Règle** : transaction autonome pour le log (ex: triggers LOGON/LOGOFF).
**GAIN** : log validé indépendamment = transaction principale plus courte = moins de verrous/undo.
**Source** : PL/SQL Avancé ch.9.2 : *"transaction indépendante qui peut être validée sans affecter les autres."*

### PL-A6 — Trigger Statement vs Row
**Problème** : Row trigger sur UPDATE de 1M de lignes = 1M exécutions du corps.
**Règle** : Statement si l'action ne dépend pas des lignes ; Row sinon. `UPDATE OF col` pour cibler.
**GAIN** : 1 exécution (Statement) vs N (Row). Sur 1M lignes : CPU ÷ 1 000 000.
**Source** : PL/SQL Avancé 8.2.3 : *"Un trigger Statement ne s'exécute qu'une fois même si aucune ligne n'est concernée."*

### PL-A7 — `EXECUTE IMMEDIATE` plutôt que `DBMS_SQL`
**Problème** : DBMS_SQL verbeux = plus de code à parser/maintenir.
**Règle** : `EXECUTE IMMEDIATE '...' USING bind_var;` (bind obligatoire, anti-injection).
**GAIN** : natif = moins de parsing. Bind = 1 curseur parsé réutilisable.
**Source** : PL/SQL Avancé ch.7.3.

### PL-A8 — Packages : surcharge, forward, état persistant
**Problème** : procédures autonomes appelées en boucle = rechargement du code à chaque appel.
**Règle** : regrouper dans un package (chargé 1× en mémoire, état persistant entre appels).
**GAIN** : N chargements → 1. État persistant = pas de recalcul.
**Source** : PL/SQL Avancé ch.5-6.

### PL-A9 — Exceptions : cumuler et logger par lot
**Problème** : 1 INSERT de log par exception dans une boucle de 1M = 1M d'I/O redo.
**Règle** : compter les erreurs en mémoire, 1 seul INSERT de log à la fin.
**GAIN** : 1M INSERT de log → 1 = I/O redo ÷ 1 000 000.
**Source** : PL/SQL Avancé ch.3.5.

### PL-A10 — Anti-patterns à bannir
| ❌ | ✅ | GAIN |
|---|---|---|
| Curseur+DML boucle (N switches) | BULK+FORALL (2 switches) | CPU ÷ N |
| COMMIT dans boucle (N redo) | COMMIT par lots | I/O ÷ N |
| Tout charger en collection | curseur par lots | mémoire PGA stable |
| Row trigger sur update massif | Statement trigger | CPU ÷ nombre de lignes |
| EXECUTE IMMEDIATE concaténé | USING bind | anti-injection + soft parse |
| Log par exception | log par lot | I/O ÷ N |
| Procédure autonome en boucle | package | chargement code ÷ N |
