# Pratiques avancées — Cours Oracle 9i / Merise / Supinfo

Format : **Problème → Règle → Exemple → GAIN → Source**.

---

### PA-1 — `GROUPING SETS` plutôt que `CUBE` quand tous les groupements ne servent pas
**Problème** : `CUBE(a,b,c)` calcule 2^3=8 groupements ; `UNION ALL` de 3 requêtes = 3 scans.
**Règle** : `GROUP BY GROUPING SETS ((a,b,c),(a,b),(a))` — une seule passe, seuls les niveaux utiles.
**GAIN** : 1 scan au lieu de 2^N agrégats ou N scans. CUBE 5 colonnes = 32 calculs ; GROUPING SETS ciblé = 3.
**Source** : Advanced SQL V1 3-13 : *"Only one pass over the base table is required."*

### PA-2 — Colonnes composites `(b,c)` dans ROLLUP/CUBE
**Problème** : ROLLUP classique calcule des agrégats intermédiaires inutiles sur chaque sous-niveau.
**Règle** : `ROLLUP(a, (b,c), d)` traite (b,c) comme unité → saute les niveaux entre b et c.
**GAIN** : moins de lignes agrégées produites = moins de calcul et de transfert.
**Source** : Advanced SQL V1 3-17.

### PA-3 — PCTFREE/PCTUSED/ASSM : gestion intelligente de l'espace bloc
**Problème** : espace réservé inutile (PCTFREE=10% sur table read-only) ou row migration (PCTFREE trop faible).
**Règle** : PCTFREE=0 en lecture seule ; 20-30% si UPDATE fréquents ; ASSM partout.
**GAIN** : PCTFREE=0 sur 10 Go = ~1 Go économisé. Pas de row migration = zéro I/O de déplacement.
**Source** : DBA I 9-13 à 9-18.

### PA-4 — `INITRANS`/`MAXTRANS` pour la concurrence par bloc
**Problème** : INITRANS=1 par défaut → allocation dynamique de slots si >1 transaction concurrente sur le bloc.
**Règle** : augmenter INITRANS (ex: 3-8) sur les tables à forte concurrence en écriture.
**GAIN** : moins de réallocation dynamique = blocs plus denses = moins d'I/O.
**Source** : DBA I 9-13.

### PA-5 — Tables externes (External Tables)
**Problème** : charger un fichier plat en table = double stockage + I/O de chargement.
**Règle** : `ORGANIZATION EXTERNAL` pour lire le fichier directement.
**GAIN** : zéro copie en base, zéro I/O de chargement pour un traitement ponctuel.
**Source** : Advanced SQL V1 6-18 à 6-23.

### PA-6 — Database Resource Manager
**Problème** : un utilisateur/batch peut monopoliser tout le CPU.
**Règle** : créer un plan de ressources avec `CPU_P1` (ex: 30%) par consumer group.
**GAIN** : consommation CPU plafonnée = pas besoin de surdimensionner le serveur.
**Source** : DBA I 14-28 à 14-30.

### PA-7 — Oracle Shared Server
**Problème** : N connexions = N processus dédiés = N × PGA en mémoire.
**Règle** : mode Shared Server (pool de processus partagés) pour connexions courtes nombreuses.
**GAIN** : mémoire totale = pool partagé au lieu de N × PGA. Sur 1000 connexions : économie de ~90% de PGA.
**Source** : DBA II ch.5.

### PA-8 — GTT (Global Temporary Tables)
**Problème** : recalculer un résultat intermédiaire à chaque requête = re-scan de la grosse table.
**Règle** : `CREATE GLOBAL TEMPORARY TABLE ... ON COMMIT PRESERVE ROWS` pour stocker le résultat intermédiaire par session.
**GAIN** : 1 scan de la source → N lectures de la GTT (beaucoup plus petite).
**Source** : DBA I 11-17.

### PA-9 — Sargabilité (tableau anti-patterns)
**Problème** : fonction/wildcard leading sur colonne indexée = index inutilisable = full scan.
**Règle** : voir tableau dans regles-complexes.md #9.
**GAIN** : full scan (100% table) → index scan (<1% table). Sur 10M lignes : ~10 Go → Mo d'I/O.
**Source** : transversal.

### PA-10 — Pas de conversion implicite de type
**Problème** : `WHERE id = '123'` (id NUMBER) → Oracle convertit la colonne → index inutilisable.
**Règle** : toujours comparer avec le bon type (`id = 123`).
**GAIN** : index utilisable = I/O minimal.
**Source** : Intro SQL I/II.

### PA-11 — Tablespace read-only pour archives
**Problème** : données froides dans tables actives = backups plus gros + I/O inutiles.
**Règle** : `ALTER TABLESPACE archive READ ONLY;` + backup exclu.
**GAIN** : zéro redo, stockage backup réduit, tables actives allégées.
**Source** : DBA I 8-26.

### PA-12 — `TRUNCATE` plutôt que `DELETE`
**Problème** : `DELETE FROM t` = redo/undo par ligne + espace non libéré.
**Règle** : `TRUNCATE TABLE t;` (DDL, libère l'espace immédiatement).
**GAIN** : I/O minimal + espace disque libéré = réutilisable sans extension de fichier.
**Source** : DBA I 11-24.
