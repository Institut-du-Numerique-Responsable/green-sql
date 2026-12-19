# Règles PL/SQL avancé

Format : **Problème → Règle → Exemple (❌→✅) → GAIN (avec statut de preuve) → Source** (PL/SQL Avancé Supinfo).

---

### PL-A1 — Curseurs explicites : fermeture et limites métier (pas de limite arbitraire)
**Problème** : boucle sans contrôle de fin ou abandon de lignes non traitées.
**Règle** : `EXIT WHEN c%NOTFOUND` ; toujours `CLOSE`. Ne **pas** utiliser `EXIT WHEN c%ROWCOUNT > 1000` comme mécanisme générique : il abandonne des lignes si le contrat exige de tout traiter. Distinguer **limite métier** et **taille d'un lot**.
**GAIN** : traitement complet garanti quand le contrat l'exige. **Non mesuré**.
**Source** : PL/SQL Avancé ch.6.6 ; Oracle 19c, Cursors Overview — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/cursors-overview.html

### PL-A2 — Collections en package, chargées par lots
**Problème** : re-requêter la même donnée plusieurs fois.
**Règle** : charger par lots en collection (`BULK COLLECT ... LIMIT`), parcourir en mémoire. Ne pas charger 10M de lignes d'un coup : borner la mémoire.
**GAIN** : N requêtes SQL → potentiellement 1 (ou quelques lots). **Estimé avec hypothèses**.
**Source** : PL/SQL Avancé ch.6.6.3 ; Oracle 19c, Bulk SQL and Bulk Binding — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/bulk-sql-and-bulk-binding.html

### PL-A5 — `PRAGMA AUTONOMOUS_TRANSACTION` réservé à un besoin explicite
**Problème** : une transaction autonome n'est pas une optimisation par défaut.
**Règle** : la réserver au besoin explicite de persister un audit indépendamment de la transaction appelante ; signaler les commits supplémentaires, la visibilité des données et le risque d'interblocage avec la transaction appelante.
**GAIN** : log indépendant quand justifié. **Non mesuré**.
**Source** : PL/SQL Avancé ch.9.2 ; Oracle 19c, Autonomous Transactions — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/autonomous-transactions.html

### PL-A6 — Trigger Statement vs Row selon le contrat
**Problème** : un trigger row sur un UPDATE massif s'exécute par ligne.
**Règle** : un trigger statement ne remplace un trigger row que si le contrat ne dépend pas de chaque ligne. Ne pas annoncer de gain « CPU ÷ nombre de lignes ».
**GAIN** : 1 exécution vs N quand le contrat le permet. **Non mesuré** par défaut.
**Source** : PL/SQL Avancé 8.2.3 ; Oracle 19c, DML Triggers — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/dml-triggers.html

### PL-A7 — SQL dynamique : lier les valeurs, valider les noms d'objets
**Problème** : concaténation de chaînes = risque d'injection et de re-parse.
**Règle** : `EXECUTE IMMEDIATE '...' USING bind_var;` — les binds portent sur les **valeurs** ; les noms d'objets ne sont pas des binds : les valider et les citer selon le dialecte. `DBMS_SQL` reste utile quand la structure n'est connue qu'à l'exécution ; le nombre de lignes de code ne prouve pas un coût de parsing.
**GAIN** : anti-injection + réutilisation de curseur quand les binds sont utilisés. **Non mesuré**.
**Source** : PL/SQL Avancé ch.7.3 ; Oracle 19c, SQL Injection — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/sql-injection.html ; Oracle 19c, Native Dynamic SQL — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/native-dynamic-sql.html

### PL-A9 — Logger par lot uniquement si le détail d'audit reste complet
**Problème** : 1 INSERT de log par exception dans une boucle = I/O redo massif.
**Règle** : cumuler les erreurs en mémoire et logger par lot — uniquement si les détails d'audit nécessaires, la mémoire et le comportement en cas d'échec restent corrects.
**GAIN** : potentiellement 1 INSERT de log au lieu de N. **Estimé avec hypothèses**.
**Source** : PL/SQL Avancé ch.3.5 ; Oracle 19c, Bulk SQL and Bulk Binding — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/bulk-sql-and-bulk-binding.html

### PL-A10 — Anti-patterns à bannir

| ❌ | ✅ |
|---|---|
| Curseur + DML ligne à ligne | `BULK COLLECT` borné + `FORALL` |
| COMMIT toutes les N lignes imposé | frontière de commit selon le contrat métier |
| Tout charger en collection sans limite | curseur par lots, mémoire bornée |
| Row trigger sur UPDATE massif sans vérification du contrat | statement trigger si le contrat ne dépend pas de chaque ligne |
| EXECUTE IMMEDIATE concaténé | `USING` bind pour les valeurs, validation des noms d'objets |
| Log par exception | log par lot si le détail d'audit reste complet |
| Procédure autonome appelée en boucle depuis le client | package appelé en lot |
