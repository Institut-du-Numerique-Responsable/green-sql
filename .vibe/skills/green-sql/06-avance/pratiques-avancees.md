# Pratiques avancées (Oracle)

Format : **Problème → Règle → Exemple → GAIN (avec statut de preuve) → Source**.

---

### PA-2 — Colonnes composites `(b,c)` dans ROLLUP/CUBE
**Problème** : ROLLUP classique calcule des agrégats intermédiaires inutiles sur chaque sous-niveau.
**Règle** : `ROLLUP(a, (b,c), d)` traite (b,c) comme unité.
**GAIN** : moins de lignes agrégées produites. **Estimé avec hypothèses**.
**Source** : Advanced SQL V1 3-17 ; Oracle 19c, SQL for Aggregation in Data Warehouses — https://docs.oracle.com/en/database/oracle/oracle-database/19/dwhsg/sql-aggregation-data-warehouses.html

### PA-4 — `INITRANS` selon la concurrence réelle (Oracle)
**Problème** : INITRANS réserve de l'espace pour la concurrence dans le bloc et peut réduire la place disponible pour les données ; il ne densifie pas automatiquement les blocs.
**Règle** : augmenter INITRANS sur les tables à forte concurrence en écriture, en documentant les attentes ITL. `MAXTRANS` est un héritage dont le réglage est ignoré dans les versions modernes concernées.
**GAIN** : moins de réallocation dynamique d'ITL. **Non mesuré** par défaut.
**Source** : DBA I 9-13 ; Oracle, physical attributes clause ; Oracle 19c, physical_attributes_clause — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/physical_attributes_clause.html

### PA-5 — Tables externes : lectures réelles, pas de copie gratuite (Oracle)
**Problème** : charger un CSV en table pour une lecture ponctuelle = double stockage + phase de chargement.
**Règle** : `ORGANIZATION EXTERNAL` évite la copie persistante mais génère des **lectures réelles** sur le fichier à chaque accès : ce n'est pas gratuit. Charger en table si le fichier est lu souvent.
**GAIN** : zéro copie en base pour un traitement ponctuel ; coût en lectures externes à mesurer. **Non mesuré** par défaut.
**Source** : Advanced SQL V1 6-18 à 6-23 ; Oracle 19c, External Tables Concepts — https://docs.oracle.com/en/database/oracle/oracle-database/19/sutil/oracle-external-tables-concepts.html ; Oracle 19c, Managing Tables — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-tables.html

### PA-6 — Database Resource Manager : décrire le mécanisme de la version cible (Oracle)
**Problème** : un utilisateur ou un batch peut monopoliser le CPU.
**Règle** : créer un plan de ressources avec une directive de partage CPU par consumer group (paramètre `MGMT_P1` ; `CPU_P1`, son ancien nom, est déprécié en 19c). Pour un plafond strict, la directive `UTILIZATION_LIMIT` existe. Une part de CPU allouée n'est pas automatiquement un plafond strict : décrire le mécanisme de partage ou de limitation de la version cible.
**GAIN** : consommation CPU mieux répartie ; évite qu'un batch monopolise le serveur. **Non mesuré**.
**Source** : DBA I 14-28 à 14-30 ; Oracle 19c, Managing Resources with Oracle Database Resource Manager — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-resources-with-oracle-database-resource-manager.html ; Oracle 19c, DBMS_RESOURCE_MANAGER — https://docs.oracle.com/en/database/oracle/oracle-database/19/arpls/DBMS_RESOURCE_MANAGER.html

### PA-7 — Shared Server : distinguer PGA/UGA/SGA (Oracle)
**Problème** : N connexions en serveur dédié = N processus = N × PGA en mémoire.
**Règle** : envisager Shared Server pour de nombreuses connexions courtes, en distinguant PGA, UGA et SGA. Mesurer la mémoire par session avant de chiffrer un gain. Comparer avec le pooling applicatif (GEN-4) et les contraintes de charge.
**GAIN** : mémoire processus remplacée par un pool partagé. **Estimé avec hypothèses** selon la charge.
**Source** : DBA II ch.5 ; Oracle 19c, Managing Processes — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-processes.html ; Oracle 19c, Memory Architecture — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/memory-architecture.html

### PA-8 — GTT : coût de population et nettoyage (Oracle)
**Problème** : recalculer un résultat intermédiaire à chaque requête relit la source.
**Règle** : `CREATE GLOBAL TEMPORARY TABLE ... ON COMMIT PRESERVE ROWS` (ou `DELETE ROWS`) pour réutiliser un résultat intermédiaire. Comptabiliser le coût de population, de temp/undo, la durée (session ou transaction) et le nettoyage avec le pooling. Réutiliser un résultat n'est pas gratuit.
**GAIN** : potentiellement moins de re-scans de la source, coût de la GTT à déduire. **Non mesuré**.
**Source** : DBA I 11-17 ; Oracle 19c, Tables and Table Clusters — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/tables-and-table-clusters.html ; Oracle 19c, Managing Tables — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-tables.html

### PA-12 — `TRUNCATE` : DDL avec effets transactionnels, autorisation requise (Oracle)
**Problème** : `DELETE FROM t` supprime ligne par ligne (redo/undo par ligne). Mais `TRUNCATE` sur table ordinaire est une opération **DDL** : effets transactionnels différents, pas de rollback simple, pas les mêmes triggers et contraintes qu'un DELETE.
**Règle** : ne pas remplacer automatiquement DELETE par TRUNCATE. Vérifier FK, droits, besoin de rollback, portée de suppression et **autorisation explicite** avant toute exécution. Distinguer espace réutilisable dans le tablespace et taille de fichier rendue au système. Ne pas généraliser à PostgreSQL.
**GAIN** : I/O minimal sur le volume supprimé. **Non mesuré** ; ne jamais garantir « espace disque libéré immédiatement » au niveau fichier.
**Source** : DBA I 11-24 ; Oracle, TRUNCATE TABLE ; Oracle 19c, TRUNCATE TABLE — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/TRUNCATE-TABLE.html

