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

> **Auteur** : Guillaume Gallon (gridboy) — Institut du Numérique Responsable
> https://institutnr.org — guillaume.gallon@gmail.com
> **Licence** : CeCILL v2.1 (libre, avec obligation de citation de l'auteur)
> Voir `LICENSE` à la racine du dépôt.

## Mission

Transformer les bonnes pratiques Oracle/Merise en règles d'écoconception
applicables au code. Objectif : **moins de CPU, moins d'I/O disque, moins
de mémoire, moins de stockage = moins d'énergie consommée**.

## Arborescence (ordre de lecture conseillé)

```
green-sql/
├── SKILL.md                          ← ce fichier
├── 01-essentiel/                     ← ⭐ COMMENCER ICI
│   ├── regles-essentielles.md         ← top 25 règles par impact (Tier 1/2/3)
│   └── checklist-audit.md            ← checklist 41 points pour auditer un code
├── 02-requetes/                      ← REQUÊTES SQL
│   ├── regles-sql.md                 ← base (EXISTS, WITH, UNION ALL, sargabilité...)
│   └── regles-sql-avance.md          ← avancé (OVER, ROLLUP, opérateurs d'ensemble, CONNECT BY)
├── 03-conception/                    ← SCHÉMA & STRUCTURE PHYSIQUE
│   ├── regles-schema.md              ← Merise, normalisation, types compacts
│   ├── regles-index.md               ← B-tree/bitmap, guidelines, index inutilisés, covering
│   └── regles-complexes.md           ← jointures, ordre WHERE/jointures, row chaining, PCTFREE
├── 04-plsql/                         ← PL/SQL
│   ├── regles-plsql.md               ← base (BULK COLLECT, COMMIT par lots, anti-patterns)
│   └── regles-plsql-avance.md         ← avancé (curseurs, collections, SAVEPOINT, triggers, EXECUTE IMMEDIATE)
├── 05-sgbd-oracle/                   ← ADMINISTRATION & OPTIMISATION ORACLE
│   ├── regles-sgbd.md                ← tablespaces, undo, statistiques, NOLOGGING, partitionnement
│   └── regles-optimisation-oracle.md ← partition pruning, hints, direct-path, MV, bind variables, EXPLAIN PLAN
└── 06-avance/                        ← PRATIQUES TRANSVERSALES AVANCÉES
    └── pratiques-avancees.md         ← GROUPING SETS, ASSM, Resource Manager, Shared Server, GTT, sargabilité
```

## Format des règles (identique dans tous les fichiers)

```
### Règle XX-N — Titre court
**Problème** : ce qui consomme inutilement (1 phrase)
**Règle** : l'action à appliquer (impératif)
**Exemple** : ❌ code mauvais → ✅ code sobre
**GAIN** : ressource(s) économisée(s) + ordre de grandeur (ex: "I/O disque ÷ 100")
**Source** : cours/document d'où vient la règle
```

Quand tu appliques une règle, produis toujours cette structure dans ta
réponse : **Problème → Correction → GAIN**.

## Procédure d'audit

1. **Lire `01-essentiel/regles-essentielles.md`** pour le top 25.
2. **Approfondir** dans le dossier concerné (02 à 06) selon le domaine du code.
3. **Vérifier** avec `01-essentiel/checklist-audit.md` (41 points).
4. Pour chaque problème trouvé :
   - **Problème** : ce qui consomme des ressources inutilement
   - **Règle appliquée** : laquelle (numéro + titre)
   - **Correction** : code sobre (diff si code existant)
   - **GAIN** : I/O / CPU / mémoire / stockage économisés, chiffré si possible
5. Ne jamais supprimer de données ni modifier un schéma en production
   sans autorisation explicite.

## Principes transversaux

- **Mesurer avant d'optimiser** : EXPLAIN PLAN / plans d'exécution.
- **Sobriété > force brute** : requête bien écrite > matériel surdimensionné.
- **Pas de redondance** : une donnée stockée une fois.
- **Limiter les écritures** : chaque DML = redo/undo = I/O disque.
- **Toujours chiffrer le GAIN** (÷10, ÷100, ×1000 moins d'I/O).
