# Pratiques avancées — Cours Oracle 9i / Merise / Supinfo

Format : **Problème → Règle → Exemple → GAIN (avec statut de preuve) → Source**.

---

### PA-1 — `GROUPING SETS` ciblé plutôt que `CUBE` systématique
**Problème** : `CUBE(a,b,c)` calcule 2^3=8 **ensembles de groupement** ; ce n'est pas obligatoirement 2^3 scans.
**Règle** : `GROUP BY GROUPING SETS ((a,b,c),(a,b),(a))` — une seule passe, seuls les niveaux utiles. Préserver les niveaux métier et utiliser `GROUPING()` pour distinguer NULL réel et sous-total.
**GAIN** : moins d'agrégats calculés. **Non mesuré** par défaut.
**Source** : Advanced SQL V1 3-13.

### PA-2 — Colonnes composites `(b,c)` dans ROLLUP/CUBE
**Problème** : ROLLUP classique calcule des agrégats intermédiaires inutiles sur chaque sous-niveau.
**Règle** : `ROLLUP(a, (b,c), d)` traite (b,c) comme unité.
**GAIN** : moins de lignes agrégées produites. **Estimé avec hypothèses**.
**Source** : Advanced SQL V1 3-17.

### PA-3 — PCTFREE/PCTUSED/ASSM : adapter au réel (Oracle)
**Problème** : espace réservé inutile ou row migration selon le profil.
**Règle** : PCTFREE adapté à la croissance réelle (voir règle essentielle 10) ; ASSM sur tablespaces compatibles uniquement. Sous ASSM, `PCTUSED` n'a pas le même rôle.
**GAIN** : **non mesuré** ; mesurer migrations/chaînages avant/après.
**Source** : DBA I 9-13 à 9-18.

### PA-4 — `INITRANS` selon la concurrence réelle (Oracle)
**Problème** : INITRANS réserve de l'espace pour la concurrence dans le bloc et peut réduire la place disponible pour les données ; il ne densifie pas automatiquement les blocs.
**Règle** : augmenter INITRANS sur les tables à forte concurrence en écriture, en documentant les attentes ITL. `MAXTRANS` est un héritage dont le réglage est ignoré dans les versions modernes concernées.
**GAIN** : moins de réallocation dynamique d'ITL. **Non mesuré** par défaut.
**Source** : DBA I 9-13 ; Oracle, physical attributes clause.

### PA-5 — Tables externes : lectures réelles, pas de copie gratuite (Oracle)
**Problème** : lire un fichier plat sans le charger en base.
**Règle** : `ORGANIZATION EXTERNAL` évite la copie persistante mais génère des **lectures réelles** sur le fichier à chaque accès.
**GAIN** : zéro copie en base ; coût en lectures externes à mesurer. **Non mesuré**.
**Source** : Advanced SQL V1 6-18 à 6-23.

### PA-6 — Database Resource Manager : décrire le mécanisme de la version cible (Oracle)
**Problème** : un utilisateur/batch peut monopoliser le CPU.
**Règle** : créer un plan de ressources avec `CPU_P1` par consumer group — une part de CPU allouée n'est pas automatiquement un plafond strict : décrire le mécanisme de partage/limitation de la version cible.
**GAIN** : consommation CPU mieux répartie. **Non mesuré**.
**Source** : DBA I 14-28 à 14-30.

### PA-7 — Shared Server : distinguer PGA/UGA/SGA (Oracle)
**Problème** : N connexions = N processus dédiés = N × PGA en mémoire.
**Règle** : mode Shared Server pour connexions courtes nombreuses — distinguer PGA, UGA et SGA ; supprimer tout pourcentage universel (ex. « 90 % de PGA économisé »). Comparer aussi avec le pooling applicatif et les contraintes de charge.
**GAIN** : mémoire processus remplacée par un pool partagé. **Estimé avec hypothèses**.
**Source** : DBA II ch.5.

### PA-8 — GTT : coût de population et nettoyage (Oracle)
**Problème** : recalculer un résultat intermédiaire à chaque requête.
**Règle** : `CREATE GLOBAL TEMPORARY TABLE ... ON COMMIT PRESERVE ROWS` — comptabiliser le coût de population, de temp/undo, la durée (session ou transaction) et le nettoyage avec le pooling. Réutiliser un résultat n'est pas gratuit.
**GAIN** : potentiellement moins de re-scans de la source. **Non mesuré**.
**Source** : DBA I 11-17.

### PA-9 — Sargabilité (anti-patterns)
**Problème** : fonction/wildcard leading sur colonne indexée = index B-tree inutilisable = full scan.
**Règle** : écrire des prédicats sargables ; pour `LIKE '%paid%'` ne pas réécrire en égalité sans accord métier. Voir regles-complexes.md.
**GAIN** : full scan → index range scan possible. **Estimé avec hypothèses**.
**Source** : transversal.

### PA-10 — Comparaisons NUMBER vs chaîne : inspecter le plan (Oracle)
**Problème** : une conversion implicite peut empêcher l'index — mais Oracle ne convertit pas systématiquement la colonne numérique.
**Règle** : employer des binds du bon type, inspecter les prédicats du plan, traiter explicitement les conversions des colonnes texte vers NUMBER et les erreurs de données.
**GAIN** : index potentiellement utilisable. **Non mesuré** par défaut.
**Source** : Intro SQL I/II ; Oracle, Data Types.

### PA-11 — Archives : sauvegarde initiale requise (Oracle)
**Problème** : données froides dans les tables actives.
**Règle** : `ALTER TABLESPACE archive READ ONLY` ne dispense pas d'une sauvegarde initiale et d'une stratégie de restauration vérifiée ; ne pas annoncer « backup exclu » comme effet automatique. Le READ ONLY ne déplace ni ne purge les données d'une table active.
**GAIN** : **non mesuré** ; dépend de la politique de sauvegarde.
**Source** : DBA I 8-26.

### PA-12 — `TRUNCATE` : DDL avec effets transactionnels, autorisation requise (Oracle)
**Problème** : `DELETE FROM t` = redo/undo par ligne. Mais `TRUNCATE` est une DDL : pas les mêmes triggers/contraintes qu'un DELETE, pas de ROLLBACK simple.
**Règle** : ne pas remplacer automatiquement DELETE par TRUNCATE. Vérifier FK, droits, besoin de rollback, portée et **autorisation**. Distinguer espace réutilisable dans le tablespace et taille de fichier rendue au système. Ne pas généraliser à PostgreSQL.
**GAIN** : I/O minimal sur le volume supprimé. **Non mesuré** ; ne pas garantir « espace libéré immédiatement » au niveau fichier.
**Source** : DBA I 11-24 ; Oracle, TRUNCATE TABLE.
