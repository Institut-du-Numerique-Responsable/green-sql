# Règles PL/SQL avancé

Format : **Problème → Règle → Exemple (❌→✅) → GAIN (avec statut de preuve) → Source** (PL/SQL Avancé Supinfo).

---

### PL-A1 — Curseurs explicites : fermeture et limites métier (pas de limite arbitraire)
**Problème** : boucle sans contrôle de fin ou abandon de lignes non traitées.
**Règle** : `EXIT WHEN c%NOTFOUND` ; toujours `CLOSE`. Ne **pas** utiliser `EXIT WHEN c%ROWCOUNT > 1000` comme mécanisme générique : il abandonne des lignes si le contrat exige de tout traiter. Distinguer **limite métier** et **taille d'un lot**.
**GAIN** : traitement complet garanti quand le contrat l'exige. **Non mesuré**.
**Source** : PL/SQL Avancé ch.6.6.

### PL-A2 — Collections en package, chargées par lots
**Problème** : re-requêter la même donnée plusieurs fois.
**Règle** : charger par lots en collection (`BULK COLLECT ... LIMIT`), parcourir en mémoire. Ne pas charger 10M de lignes d'un coup : borner la mémoire.
**GAIN** : N requêtes SQL → potentiellement 1 (ou quelques lots). **Estimé avec hypothèses**.
**Source** : PL/SQL Avancé ch.6.6.3.

### PL-A3 — `BULK COLLECT` + `FORALL`
**Problème** : 1 échange SQL↔PL/SQL par ligne.
**Règle** : lecture par lots + écriture par lots, dernier lot partiel traité, arrêt sur collection vide.
**GAIN** : réduction des échanges selon le nombre de lots. **Non mesuré** : « N switches → 2 » n'est pas une mesure du CPU total.
**Source** : Oracle, Bulk SQL and bulk binding.

### PL-A4 — `SAVEPOINT` + `ROLLBACK TO` uniquement si reprise partielle prévue
**Problème** : annuler toute une transaction après une erreur partielle peut faire perdre des traitements déjà validés.
**Règle** : `SAVEPOINT sp; ... ROLLBACK TO sp;` uniquement si la reprise partielle est prévue par le contrat ; sinon documenter la frontière transactionnelle. Conserver les informations d'erreur.
**GAIN** : reprise ciblée quand prévue. **Non mesuré**.
**Source** : PL/SQL Avancé ch.3.5.

### PL-A5 — `PRAGMA AUTONOMOUS_TRANSACTION` réservé à un besoin explicite
**Problème** : une transaction autonome n'est pas une optimisation par défaut.
**Règle** : la réserver au besoin explicite de persister un audit indépendamment de la transaction appelante ; signaler les commits supplémentaires, la visibilité des données et le risque de blocage avec la transaction appelante.
**GAIN** : log indépendant quand justifié. **Non mesuré**.
**Source** : PL/SQL Avancé ch.9.2.

### PL-A6 — Trigger Statement vs Row selon le contrat
**Problème** : un trigger row sur un UPDATE massif s'exécute par ligne.
**Règle** : un trigger statement ne remplace un trigger row que si le contrat ne dépend pas de chaque ligne. Ne pas annoncer de gain « CPU ÷ nombre de lignes ».
**GAIN** : 1 exécution vs N quand le contrat le permet. **Non mesuré** par défaut.
**Source** : PL/SQL Avancé 8.2.3.

### PL-A7 — SQL dynamique : lier les valeurs, valider les noms d'objets
**Problème** : concaténation de chaînes = risque d'injection et de re-parse.
**Règle** : `EXECUTE IMMEDIATE '...' USING bind_var;` — les binds portent sur les **valeurs** ; les noms d'objets ne sont pas des binds : les valider et les citer selon le dialecte. `DBMS_SQL` reste utile quand la structure n'est connue qu'à l'exécution ; le nombre de lignes de code ne prouve pas un coût de parsing.
**GAIN** : anti-injection + réutilisation de curseur quand les binds sont utilisés. **Non mesuré**.
**Source** : PL/SQL Avancé ch.7.3.

### PL-A8 — Packages : surcharge, forward, état persistant
**Problème** : des procédures autonomes appelées en boucle depuis le client multiplient les allers-retours.
**Règle** : regrouper dans un package. Un package ne réduit pas à lui seul les round-trips client/serveur ; c'est l'appel en lot qui compte.
**GAIN** : état persistant, chargement du code mutualisé. **Estimé avec hypothèses**.
**Source** : PL/SQL Avancé ch.5-6.

### PL-A9 — Logger par lot uniquement si le détail d'audit reste complet
**Problème** : 1 INSERT de log par exception dans une boucle = I/O redo massif.
**Règle** : cumuler les erreurs en mémoire et logger par lot — uniquement si les détails d'audit nécessaires, la mémoire et le comportement en cas d'échec restent corrects.
**GAIN** : potentiellement 1 INSERT de log au lieu de N. **Estimé avec hypothèses**.
**Source** : PL/SQL Avancé ch.3.5.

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
