# Règles Mainframe — Db2 for z/OS

Format : **Problème → Règle → Exemple → GAIN (avec statut de preuve) → Source**.
Ces règles concernent **Db2 for z/OS (mainframe)** et des versions précises :
ne pas les transposer à Oracle, PostgreSQL ou MySQL.

---

### MF-1 — Statistiques à jour via RUNSTATS, collecte raisonnée (Db2 z/OS)
**Problème** : statistiques obsolètes → l'optimiseur Db2 choisit de mauvais chemins d'accès (table scan au lieu d'index).
**Règle** : `RUNSTATS` ciblé sur les tables modifiées significativement, avec `HISTOGRAM` quand la distribution est skewed. Examiner l'estimation vs la réalité et le coût de la collecte ; éviter les collectes globales aveugles.
**GAIN** : meilleurs chemins d'accès quand les stats sont pertinentes. **Non mesuré** par défaut.
**Source** : IBM, maintaining data organization and statistics — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=performance-maintaining-data-organization-statistics

### MF-2 — Lire le plan via EXPLAIN / PLAN_TABLE (Db2 z/OS)
**Problème** : optimiser sans plan Db2 peut aggraver les perfs.
**Règle** : `EXPLAIN PLAN FOR <requête>` puis interroger `PLAN_TABLE` (accès, méthode de jointure, cardinalités estimées). Distinguer le plan estimé des mesures réelles d'exécution (monitoring Db2). Ne pas promettre de mesures sans collecte.
**GAIN** : cibler la bonne correction. **Estimé** (plan) ou **mesuré** (monitoring) selon la collecte.
**Source** : IBM, EXPLAIN — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-explain

### MF-5 — Curseurs `WITH HOLD` et frontières de commit selon le contrat (Db2 z/OS)
**Problème** : un COMMIT par ligne = I/O de log à chaque itération sur z/OS (coûteux en MIPS) ; une transaction géante = volume de log élevé, reprise longue et verrous longs.
**Règle** : la frontière de commit vient du **contrat métier**. Sur Db2, choisir `WITH HOLD` ou non selon que le curseur doit survivre au COMMIT, et documenter l'impact sur les verrous.
**GAIN** : **non mesuré** ; dépend du contrat et de la politique de verrouillage.
**Source** : IBM, DECLARE CURSOR — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-declare-cursor

### MF-6 — Batch volumineux : tri externe et mémoire (Db2 z/OS)
**Problème** : un tri de gros volume peut déborder en externe (datasets temporaires sur disque) = I/O massif.
**Règle** : préférer un parcours déjà ordonné par index à un tri explicite quand le métier le permet. Sinon, faire vérifier par le DBA le dimensionnement du tri (sort pool, base de workfiles) à partir des débordements observés.
**GAIN** : potentiellement moins d'I/O de tri externe. **Non mesuré** par défaut.
**Source** : IBM, tri Db2 for z/OS — https://www.ibm.com/docs/en/db2-for-zos

### MF-7 — Ressources mainframe : coût réel en CPU, pas seulement en secondes
**Problème** : sur z/OS, le coût d'une requête se mesure aussi en **temps CPU** (rapporté en MIPS pour la capacité, en MSU pour la facturation logicielle), pas seulement en temps de réponse.
**Règle** : mesurer temps CPU, GETPAGE, I/O et temps de réponse séparément (voir COBOL-09) ; un plan « plus rapide en wall-clock » peut coûter plus de CPU totale en parallèle. Ne pas convertir en kWh/CO₂ sans modèle documenté.
**GAIN** : indicateur intermédiaire uniquement. **Non mesuré** par défaut.
**Source** : IBM, accounting trace — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=traces-accounting-trace
