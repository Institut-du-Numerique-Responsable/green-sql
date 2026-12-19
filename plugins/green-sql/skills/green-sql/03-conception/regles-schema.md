# Règles Schéma — Conception sobre (Merise)

Format : **Problème → Règle → Exemple → GAIN (avec statut de preuve) → Source**.

---

### Règle SCH-1 — Normaliser pour éliminer la redondance accidentelle
**Problème** : données dupliquées = plus de stockage, écritures multiples, risque d'incohérence.
**Règle** : appliquer les règles Merise (clé primaire, pas de dépendance partielle/transitive, cardinalités correctes), mais conserver les **instantanés métier volontaires** (prix facturé au moment de la commande, nom du client à date). Ne pas fusionner des tables fréquemment jointes sans preuve de bénéfice (SCH-6).
**Exemple** : ne pas stocker `customer_name` dans `orders` si la table `customer` le porte déjà, sauf si l'instantané à date de commande est un besoin métier.
**GAIN** : volume stocké réduit pour la redondance accidentelle. **Non mesuré** par défaut.
**Source** : Merise ch.3.2 (règles 1 à 5).

### Règle SCH-2 — Optimiser le MLD avec preuve de bénéfice
**Problème** : regrouper des tables fréquemment jointes n'est pas une règle universelle — chaque fusion a un coût en écritures et en cohérence.
**Règle** : lors du passage MCD→MLD→MPD, ne regrouper des tables fréquemment jointes que sur preuve de bénéfice, avec le coût des jointures évalué.
**GAIN** : **non mesuré** ; dépend de la charge réelle.
**Source** : Merise ch.1.2.

### Règle SCH-3 — Types de données au plus juste (sans affirmation physique universelle)
**Problème** : des types surdimensionnés précisent mal le domaine et peuvent affecter certains buffers et estimations. La taille déclarée ne dit pas la place occupée : celle-ci dépend du moteur.
**Règle** : utiliser le type le plus petit suffisant pour le domaine métier (`DATE` plutôt qu'une chaîne pour une date, `VARCHAR2(50)`/`VARCHAR(50)` plutôt que `VARCHAR2(4000)`/`TEXT` quand 50 suffit, `NUMBER(3)` pour un petit entier). Mesurer l'effet réel : selon le moteur, le stockage est variable, compressé ou hors ligne. Oracle `VARCHAR2` et `NUMBER` stockent des valeurs de **longueur variable** : déclarer 4000 au lieu de 50 ne réserve pas 4000 octets par ligne. PostgreSQL déplace les grandes valeurs hors ligne (TOAST). `NOT NULL` exprime une contrainte métier (SCH-4) ; son effet physique dépend du moteur. Vérifier les données avant toute réduction de domaine.
**GAIN** : **non mesuré** : aucune réduction de taille déclarée n'est une économie physique automatique.
**Source** : DBA I ch.11 ; Oracle, Data Types ; PostgreSQL, TOAST ; MySQL, storage requirements ; Oracle 19c, Tables and Table Clusters — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/tables-and-table-clusters.html ; Oracle 19c, Data Types — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/Data-Types.html

### Règle SCH-4 — `NOT NULL` comme contrainte métier
**Problème** : une colonne nullable autorise l'absence de valeur, ce qui peut fragiliser les contraintes d'intégrité.
**Règle** : déclarer `NOT NULL` dès que la donnée est obligatoire sur le plan métier. Son effet physique (longueur de ligne) dépend du moteur et de la disposition des NULL — ne pas promettre des lignes plus courtes. Ne pas affirmer « NULL consomme un octet de plus » comme règle universelle.
**GAIN** : contraintes d'intégrité plus fiables. **Non mesuré** sur le stockage.
**Source** : DBA I ch.11 ; Oracle 19c, Data Integrity — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/data-integrity.html

### Règle SCH-5 — Clés primaires compactes, selon l'organisation de la table
**Problème** : une longue clé primaire alourdit les index qui la référencent.
**Règle** : préférer une clé numérique (`NUMBER`, séquence/identity) comme clé primaire. Un UUID occupe 16 octets en binaire (36 en texte) : il n'est pas compact. Un UUID aléatoire (v4) disperse les insertions dans l'index ; un UUID ordonné dans le temps (v7) limite cet effet. Ne choisir un UUID que pour un besoin réel (génération distribuée, identifiant exposé). Les index secondaires Oracle sur table heap référencent un **ROWID**, pas automatiquement toute la clé primaire : distinguer Oracle heap, IOT et moteurs à index clusterisé avant de généraliser.
**GAIN** : clés compactes peuvent réduire les clés étrangères et leurs index — sans généralisation à tous les index secondaires. **Estimé avec hypothèses**.
**Source** : principe de conception ; Oracle, managing tables ; Oracle 19c, Indexes and Index-Organized Tables — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/indexes-and-index-organized-tables.html ; Oracle 19c, Managing Tables — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-tables.html

### Règle SCH-6 — Dénormaliser avec discernement (justifié par la charge, pas un seuil universel)
**Problème** : des jointures fréquentes coûtent des I/O à chaque lecture.
**Règle** : dénormaliser (colonne calculée stockée, vue matérialisée) en justifiant par la **charge**, les coûts de maintien, la fraîcheur et les contraintes de cohérence. Aucun ratio lecture/écriture ne suffit seul à la justifier. Documenter le choix.
**GAIN** : suppression possible d'une jointure = 1 accès au lieu de 2 par ligne affichée. Compromis : coût en écriture accepté. **Non mesuré** par défaut.
**Source** : b10736 (Data Warehousing), Merise ch.1.2 ; Oracle 19c, Basic Materialized Views — https://docs.oracle.com/en/database/oracle/oracle-database/19/dwhsg/basic-materialized-views.html
