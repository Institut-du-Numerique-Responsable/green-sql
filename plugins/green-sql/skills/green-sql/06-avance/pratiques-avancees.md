# Pratiques avancées (Oracle)

Format : **Problème → Règle → Exemple → GAIN (avec statut de preuve) → Source**.

---

### PA-2 — Colonnes composites `(b,c)` dans ROLLUP/CUBE
**Problème** : ROLLUP classique calcule des agrégats intermédiaires inutiles sur chaque sous-niveau.
**Règle** : `ROLLUP(a, (b,c), d)` traite (b,c) comme unité.
**GAIN** : moins de lignes agrégées produites. **Estimé avec hypothèses**.
**Source** : Advanced SQL V1 3-17.

### PA-4 — `INITRANS` selon la concurrence réelle (Oracle)
**Problème** : INITRANS réserve de l'espace pour la concurrence dans le bloc et peut réduire la place disponible pour les données ; il ne densifie pas automatiquement les blocs.
**Règle** : augmenter INITRANS sur les tables à forte concurrence en écriture, en documentant les attentes ITL. `MAXTRANS` est un héritage dont le réglage est ignoré dans les versions modernes concernées.
**GAIN** : moins de réallocation dynamique d'ITL. **Non mesuré** par défaut.
**Source** : DBA I 9-13 ; Oracle, physical attributes clause.

### PA-5 — Tables externes : lectures réelles, pas de copie gratuite (Oracle)
**Problème** : charger un CSV en table pour une lecture ponctuelle = double stockage + phase de chargement.
**Règle** : `ORGANIZATION EXTERNAL` évite la copie persistante mais génère des **lectures réelles** sur le fichier à chaque accès : ce n'est pas gratuit. Charger en table si le fichier est lu souvent.
**GAIN** : zéro copie en base pour un traitement ponctuel ; coût en lectures externes à mesurer. **Non mesuré** par défaut.
**Source** : Advanced SQL V1 6-18 à 6-23.

### PA-6 — Database Resource Manager : décrire le mécanisme de la version cible (Oracle)
**Problème** : un utilisateur ou un batch peut monopoliser le CPU.
**Règle** : créer un plan de ressources avec une directive de partage CPU par consumer group (paramètre `MGMT_P1`, ou `CPU_P1` selon la version). Une part de CPU allouée n'est pas automatiquement un plafond strict : décrire le mécanisme de partage ou de limitation de la version cible.
**GAIN** : consommation CPU mieux répartie ; évite qu'un batch monopolise le serveur. **Non mesuré**.
**Source** : DBA I 14-28 à 14-30.

### PA-7 — Shared Server : distinguer PGA/UGA/SGA (Oracle)
**Problème** : N connexions en serveur dédié = N processus = N × PGA en mémoire.
**Règle** : envisager Shared Server pour de nombreuses connexions courtes, en distinguant PGA, UGA et SGA. Ne pas annoncer de pourcentage universel (ex. « 90 % de mémoire économisé »). Comparer avec le pooling applicatif (GEN-4) et les contraintes de charge.
**GAIN** : mémoire processus remplacée par un pool partagé. **Estimé avec hypothèses** selon la charge.
**Source** : DBA II ch.5.

### PA-8 — GTT : coût de population et nettoyage (Oracle)
**Problème** : recalculer un résultat intermédiaire à chaque requête relit la source.
**Règle** : `CREATE GLOBAL TEMPORARY TABLE ... ON COMMIT PRESERVE ROWS` (ou `DELETE ROWS`) pour réutiliser un résultat intermédiaire. Comptabiliser le coût de population, de temp/undo, la durée (session ou transaction) et le nettoyage avec le pooling. Réutiliser un résultat n'est pas gratuit.
**GAIN** : potentiellement moins de re-scans de la source, coût de la GTT à déduire. **Non mesuré**.
**Source** : DBA I 11-17.

### PA-10 — Éviter les conversions implicites de type
**Problème** : comparer une colonne à une valeur d'un autre type (`NUMBER` à une chaîne, chaîne à un nombre) peut empêcher l'usage de l'index. Le moteur ne convertit pas toujours la même opérande : Oracle convertit en général la chaîne vers NUMBER, donc une colonne texte comparée à un nombre perd son index.
**Règle** : employer des binds du bon type, inspecter les prédicats du plan, traiter explicitement les conversions des colonnes texte vers NUMBER et les erreurs de données.
**Exemple** :
```sql
-- ❌ WHERE phone_txt = 0612345678     -- colonne texte convertie : index ignoré
-- ✅ WHERE phone_txt = '0612345678'
```
**GAIN** : index utilisable = I/O potentiellement réduit. **Non mesuré** par défaut.
**Source** : Intro SQL I/II ; Oracle, Data Types.

### PA-12 — `TRUNCATE` : DDL avec effets transactionnels, autorisation requise (Oracle)
**Problème** : `DELETE FROM t` supprime ligne par ligne (redo/undo par ligne). Mais `TRUNCATE` sur table ordinaire est une opération **DDL** : effets transactionnels différents, pas de rollback simple, pas les mêmes triggers et contraintes qu'un DELETE.
**Règle** : ne pas remplacer automatiquement DELETE par TRUNCATE. Vérifier FK, droits, besoin de rollback, portée de suppression et **autorisation explicite** avant toute exécution. Distinguer espace réutilisable dans le tablespace et taille de fichier rendue au système. Ne pas généraliser à PostgreSQL.
**GAIN** : I/O minimal sur le volume supprimé. **Non mesuré** ; ne jamais garantir « espace disque libéré immédiatement » au niveau fichier.
**Source** : DBA I 11-24 ; Oracle, TRUNCATE TABLE.

