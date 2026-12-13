# Règles Schéma — Conception sobre (Merise)

Format : **Problème → Règle → Exemple → GAIN → Source**.

---

### Règle SCH-1 — Normaliser pour éliminer la redondance
**Problème** : données dupliquées = plus de stockage, écritures multiples, risque d'incohérence.
**Règle** : appliquer les règles Merise (clé primaire, pas de dépendance partielle/transitive, cardinalités correctes).
**GAIN** : volume stocké réduit d'autant ; une modification = 1 écriture au lieu de N.
**Source** : Merise ch.3.2 (règles 1 à 5).

### Règle SCH-2 — Optimiser le MLD pour réduire encombrements et temps d'accès
**Problème** : un MLD non optimisé = accès disque plus nombreux.
**Règle** : lors du passage MCD→MLD→MPD, optimiser pour réduire les encombrements (regrouper les tables fréquemment jointes, dimensionner au juste).
**GAIN** : moins de blocs lus par requête = moins d'I/O.
**Source** : Merise ch.1.2 : *"Optimisation du MLD pour réduire les encombrements ou limiter les temps d'accès."*

### Règle SCH-3 — Types de données au plus juste
**Problème** : `VARCHAR2(4000)` pour un nom, `NUMBER(38)` pour un âge → lignes longues = moins de lignes par bloc.
**Règle** : utiliser le type le plus petit suffisant. `DATE` (7 octets) plutôt que `VARCHAR2` pour les dates.
**GAIN** : lignes 2× plus courtes = 2× plus de lignes par bloc disque = 2× moins d'I/O pour le même volume de données.
**Source** : DBA I ch.11 (Oracle data types).

### Règle SCH-4 — `NOT NULL` quand la colonne est toujours renseignée
**Problème** : les colonnes NULLables consomment 1 octet de plus et rendent les contraintes moins efficaces.
**Règle** : déclarer `NOT NULL` dès que la donnée est obligatoire.
**GAIN** : lignes plus courtes + contraintes d'intégrité moins coûteuses.
**Source** : DBA I ch.11.

### Règle SCH-5 — Clés primaires courtes
**Problème** : une longue clé primaire (ex: longue chaîne) alourdit tous les index secondaires qui la référencent.
**Règle** : préférer `NUMBER` ou UUID compact comme clé primaire.
**GAIN** : index secondaires plus petits = moins d'I/O pour les jointures.
**Source** : principe de conception.

### Règle SCH-6 — Dénormaliser avec discernement (lecture dominante uniquement)
**Problème** : les jointures fréquentes sur écran de consultation coûtent des I/O à chaque lecture.
**Règle** : dénormaliser (colonne calculée stockée, vue matérialisée) UNIQUEMENT si ratio lecture/écriture > 100:1. Documenter le choix.
**GAIN** : suppression de la jointure = 1 accès au lieu de 2 par ligne affichée. Compromis : coût en écriture accepté.
**Source** : b10736 (Data Warehousing), Merise ch.1.2.
