# Règles Mainframe — DB2 for z/OS

Format : **Problème → Règle → Exemple → GAIN (avec statut de preuve) → Source**.
Ces règles concernent **DB2 for z/OS (mainframe)** et des versions précises :
ne pas les transposer à Oracle, PostgreSQL ou MySQL.

---

### MF-1 — Statistiques à jour via RUNSTATS, collecte raisonnée (DB2 z/OS)
**Problème** : statistiques obsolètes → l'optimiseur DB2 choisit de mauvais chemins d'accès (table scan au lieu d'index).
**Règle** : `RUNSTATS` ciblé sur les tables modifiées significativement, avec `HISTOGRAM` quand la distribution est skewed. Examiner l'estimation vs la réalité et le coût de la collecte ; éviter les collectes globales aveugles.
**GAIN** : meilleurs chemins d'accès quand les stats sont pertinentes. **Non mesuré** par défaut.
**Source** : IBM, RUNSTATS — https://www.ibm.com/docs/en/db2-for-zos

### MF-2 — Lire le plan via EXPLAIN / PLAN_TABLE (DB2 z/OS)
**Problème** : optimiser sans plan DB2 peut aggraver les perfs.
**Règle** : `EXPLAIN PLAN FOR <requête>` puis interroger `PLAN_TABLE` (accès, méthode de jointure, cardinalités estimées). Distinguer le plan estimé des mesures réelles d'exécution (monitoring DB2). Ne pas promettre de mesures sans collecte.
**GAIN** : cibler la bonne correction. **Estimé** (plan) ou **mesuré** (monitoring) selon la collecte.
**Source** : IBM, EXPLAIN et PLAN_TABLE — https://www.ibm.com/docs/en/db2-for-zos

### MF-3 — BIND et variables hôtes : partager les plans (DB2 z/OS)
**Problème** : des littéraux différents dans le SQL font ré-optimiser la requête à chaque exécution (re-optimisation coûteuse sur z/OS).
**Règle** : utiliser des **variables hôtes** (bind variables) avec des types cohérents pour partager le plan entre exécutions. Sur DB2, le degree de parallélisme et les options de BIND influencent aussi le plan.
**GAIN** : potentiellement moins de ré-optimisations. **Non mesuré** par défaut.
**Source** : IBM, BIND et REOPT — https://www.ibm.com/docs/en/db2-for-zos

### MF-4 — Pagination sobre : `FETCH FIRST n ROWS ONLY` + ordre stable (DB2 z/OS)
**Problème** : récupérer toutes les lignes pour n'en afficher que 20 côté client gaspille CPU, mémoire et réseau (coûteux sur mainframe : MIPS et transferts réseau).
**Règle** : écrire la pagination explicitement (`OFFSET ... FETCH FIRST n ROWS ONLY`) avec un `ORDER BY` stable (clé unique en dernier) pour éviter les doublons/omissions entre pages. Ne pas compter sur un comportement implicite.
**GAIN** : volume transféré et tri côté serveur réduits. **Estimé avec hypothèses**.
**Source** : IBM, FETCH FIRST — https://www.ibm.com/docs/en/db2-for-zos

### MF-5 — Curseurs `WITH HOLD` et frontières de commit selon le contrat (DB2 z/OS)
**Problème** : un COMMIT par ligne = I/O de log à chaque itération sur z/OS (coûteux en MIPS) ; une transaction géante = undo/log énorme et verrous longs.
**Règle** : la frontière de commit vient du **contrat métier**. Sur DB2, choisir `WITH HOLD` ou non selon que le curseur doit survivre au COMMIT, et documenter l'impact sur les verrous.
**GAIN** : **non mesuré** ; dépend du contrat et de la politique de verrouillage.
**Source** : IBM, DECLARE CURSOR — https://www.ibm.com/docs/en/db2-for-zos

### MF-6 — Batch volumineux : tri externe et mémoire (DB2 z/OS)
**Problème** : un tri de gros volume peut déborder en externe (datasets temporaires sur disque) = I/O massif.
**Règle** : dimensionner le sort (options de tri, `SORTKEY`/index pré-trié quand possible) et préférer un parcours déjà ordonné par index plutôt qu'un tri explicite quand le métier le permet.
**GAIN** : potentiellement moins d'I/O de tri externe. **Non mesuré** par défaut.
**Source** : IBM, tri DB2 for z/OS — https://www.ibm.com/docs/en/db2-for-zos

### MF-7 — Ressources mainframe : coût réel en MIPS, pas seulement en secondes
**Problème** : sur z/OS, le coût d'une requête se mesure aussi en **MIPS** (CPU facturable), pas seulement en temps de réponse.
**Règle** : mesurer CPU (MIPS), I/O, et temps de réponse séparément ; un plan « plus rapide en wall-clock » peut coûter plus de CPU totale en parallèle. Ne pas convertir en kWh/CO₂ sans modèle documenté.
**GAIN** : indicateur intermédiaire uniquement. **Non mesuré** par défaut.
**Source** : IBM, monitoring et accounting DB2 for z/OS — https://www.ibm.com/docs/en/db2-for-zos
