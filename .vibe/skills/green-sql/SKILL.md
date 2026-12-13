---
name: green-sql
description: >
  Auditer, corriger et optimiser le code SQL, PL/SQL et la conception SGBD pour
  réduire leur empreinte environnementale (sobriété numérique). Charger ce
  skill quand l'utilisateur demande d'optimiser des requêtes SQL, de concevoir
  ou reviewer un schéma de base de données, d'améliorer les performances d'un
  SGBD, ou d'appliquer des pratiques d'écoconception sur la couche données.
  Sources : cours Oracle 9i (SQL, Advanced SQL, PL/SQL, DBA Fundamentals,
  Performance Tuning) et Merise.
user-invocable: true
metadata:
  display-name: "Green SQL — SQL sobre & performant"
  short-description: "Des requêtes et des schémas qui consomment moins de ressources"
---

# Green SQL — SQL sobre & performant

## Mission

Transformer les bonnes pratiques Oracle/Merise en règles d'écoconception
applicables au code. Objectif : **moins de CPU, moins d'I/O disque, moins
de mémoire, moins de stockage = moins d'énergie consommée**.

## Format des règles (à respecter dans tous les fichiers)

Chaque règle suit ce format standard :

```
### Règle N — Titre court
**Problème** : ce qui consomme inutilement (1 phrase)
**Règle** : l'action à appliquer (impératif)
**Exemple** : ❌ code mauvais → ✅ code sobre
**GAIN** : ressource(s) économisée(s) + ordre de grandeur (ex: "I/O disque ÷ 100")
**Source** : cours/document d'où vient la règle
```

Quand tu appliques une règle, produis toujours cette structure dans ta
réponse : problème → correction → GAIN.

## Fichiers de règles (lire selon le domaine)

| Priorité | Fichier | Contenu |
|---|---|---|
| ⭐ 1 | `regles-essentielles.md` | Top 25 règles par impact éco, classées Tier 1/2/3 |
| 2 | `regles-sql.md` | Requêtes SQL de base (EXISTS, WITH, UNION ALL, sargabilité...) |
| 2 | `regles-sql-avance.md` | SQL avancé (fonctions analytiques, ROLLUP/CUBE, opérateurs d'ensemble, CONNECT BY) |
| 2 | `regles-complexes.md` | Jointures, ordre des jointures/WHERE, structure physique des lignes |
| 2 | `regles-optimisation-oracle.md` | Spécifique Oracle (partition pruning, hints, direct-path, MV, bind variables) |
| 3 | `regles-index.md` | Index (B-tree/bitmap, guidelines, index inutilisés, covering) |
| 3 | `regles-schema.md` | Conception Merise (normalisation, types compacts, clés) |
| 3 | `regles-plsql.md` | PL/SQL de base (BULK COLLECT, COMMIT par lots) |
| 3 | `regles-plsql-avance.md` | PL/SQL avancé (curseurs, collections, transactions, triggers, SQL dynamique) |
| 3 | `regles-sgbd.md` | Administration (tablespaces, undo, statistiques, NOLOGGING, partitionnement) |
| 4 | `pratiques-avancees.md` | Pratiques transversales avancées (GROUPING SETS, ASSM, Resource Manager...) |
| — | `checklist-audit.md` | Checklist 41 points pour auditer un code |

## Procédure d'audit (à suivre étape par étape)

1. **Identifier le SGBD cible** (Oracle, PostgreSQL, MySQL...). Les règles
   Oracle sont des exemples concrets ; les principes (sargabilité, pas de
   SELECT *, EXISTS, etc.) s'appliquent à tous les SGBD.
2. **Lire le code** SQL/PL/SQL ou le schéma à auditer.
3. **Appliquer les règles** des fichiers concernés (commencer par
   `regles-essentielles.md`).
4. **Pour chaque problème trouvé**, répondre dans ce format :
   - **Problème** : ce qui consomme des ressources inutilement
   - **Règle appliquée** : laquelle (avec son numéro/titre)
   - **Correction** : le code sobre (diff ou code alternatif)
   - **GAIN** : I/O / CPU / mémoire / stockage économisés, avec ordre de
     grandeur si possible
5. **Proposer les corrections** sous forme de diff quand c'est du code existant.
6. **Ne jamais** supprimer de données ni modifier un schéma en production
   sans autorisation explicite de l'utilisateur.

## Principes transversaux

- **Mesurer avant d'optimiser** : EXPLAIN PLAN / plans d'exécution pour
  identifier les opérations coûteuses (FULL TABLE SCAN, SORT externe,
  NESTED LOOPS sur grosses tables).
- **Sobriété > force brute** : une requête bien écrite sur un schéma propre
  consomme moins qu'une requête lourde compensée par du matériel surdimensionné.
- **Pas de redondance** : une donnée stockée une fois (normalisé), pas dupliquée.
- **Limiter les écritures** : chaque INSERT/UPDATE/DELETE = redo/undo = I/O disque.
- **Toujours chiffrer le GAIN** quand c'est possible, même approximatif
  (÷10, ÷100, ×1000 moins d'I/O).
