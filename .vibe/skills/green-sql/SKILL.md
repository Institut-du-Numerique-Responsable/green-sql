---
name: green-sql
description: >
  Load this skill to audit, fix and optimize SQL queries, PL/SQL code and
  database schemas for lower resource footprint (sobriety / green IT).
  Use it when the user asks to optimize SQL performance, review a database
  schema, reduce the resource footprint of a SGBD, apply eco-design rules to
  the data layer, or mentions green/sobriety concerns about SQL/PL/SQL/DB
  code. Sourced rules from Oracle 9i courses and Merise, with conditional
  recommendations and measured/estimated/unmeasured gains. Auteur :
  Guillaume Gallon (gridboy), licence CeCILL v2.1.
license: CeCILL-2.1
compatibility: Agent Skills standard (Vibe, Claude Code, Codex, OpenCode, Cursor)
metadata:
  display-name: "Green SQL — SQL sobre & performant"
  short-description: "Des requêtes et des schémas qui consomment moins de ressources"
  author: "Guillaume Gallon (gridboy)"
---

# Green SQL — SQL sobre & performant

> **Auteur** : Guillaume Gallon (gridboy)
> 
guillaume.gallon@gmail.com
> **Licence** : CeCILL v2.1 (libre, avec obligation de citation de l'auteur)
> Voir `LICENSE` à la racine du dépôt.

🇬🇧 **English version**: `en/SKILL.md` and `en/` folders (full translation).

## Mission

Aider les agents IA à auditer des requêtes SQL, du PL/SQL et des schémas de
bases de données pour réduire les ressources mobilisées. Le corpus provient
de cours Oracle et Merise ; ses recommandations sont **conditionnelles** et
doivent être adaptées au SGBD et à sa version. Le skill **préserve les
résultats métier** et distingue les gains **mesurés** des gains **à vérifier**.

Moins de ressources mobilisées est un indicateur intermédiaire, pas une
mesure directe d'énergie économisée : ne jamais convertir des octets ou des
millisecondes en kWh/CO₂ sans modèle et hypothèses explicités.

## Arborescence (ordre de lecture conseillé)

```
green-sql/
├── SKILL.md                          ← ce fichier
├── 01-essentiel/                     ← ⭐ COMMENCER ICI
│   ├── regles-essentielles.md         ← top 25 règles par impact (Tier 1/2/3)
│   └── checklist-audit.md            ← checklist d'audit pour un code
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
├── 06-avance/                        ← PRATIQUES TRANSVERSALES AVANCÉES
│   └── pratiques-avancees.md         ← GROUPING SETS, ASSM, Resource Manager, Shared Server, GTT, sargabilité
├── 07-open/                          ← SGBD OPEN SOURCE (PostgreSQL, MySQL/MariaDB, SQLite)
│   └── regles-open.md                ← EXPLAIN ANALYZE, index partiels/couvrants, ANALYZE TABLE, pagination
└── 08-mainframe/                     ← MAINFRAME (Db2 for z/OS, COBOL/CICS/IMS)
    ├── regles-mainframe-db2.md       ← RUNSTATS, PLAN_TABLE, BIND/variables hôtes, FETCH FIRST, coût en MIPS
    ├── regles-db2-zos.md             ← DB2-01..10 : APPLCOMPAT, prédicats/plan, bornes temporelles, pagination par clé, index, CTE/DGTT, isolation, packages, SQL dynamique
    └── regles-cobol-cics.md          ← COBOL-01..09 : rowsets bornés, SQLCA/SQLERRD(3), indicateurs NULL, curseurs, syncpoint CICS, reprise batch, deadlocks, utilitaires LOAD/REORG, métriques GETPAGE/MIPS
```

## Format des règles (identique dans tous les fichiers)

```
### Règle XX-N — Titre court
**Problème** : ce qui consomme inutilement (1 phrase)
**Règle** : l'action à appliquer, avec ses préconditions
**Exemple** : ❌ code mauvais → ✅ code sobre (sémantiquement équivalent)
**GAIN** : ressource(s) économisée(s) + **statut de preuve** (mesuré / estimé avec hypothèses / non mesuré)
**Source** : cours/document d'où vient la règle
```

Quand tu appliques une règle, produis toujours cette structure dans ta
réponse :
**Localisation → Problème → Préconditions/SGBD → Règle → Correction →
Vérification sémantique → Gain et statut de preuve → Compromis/risques**.

## Procédure d'audit

1. **Identifier** le SGBD, sa version, le contexte (OLTP/analytique), le
   résultat métier à préserver et les informations disponibles. Demander
   uniquement ce qui bloque ; poursuivre l'analyse statique avec des
   hypothèses signalées.
2. **Lire `01-essentiel/regles-essentielles.md`** pour le top des règles.
3. **Approfondir** dans le dossier concerné (02 à 08) selon le domaine du code :
   02–06 = Oracle, 07 = SGBD open source (PostgreSQL, MySQL/MariaDB, SQLite),
   08 = mainframe (Db2 for z/OS, SQL embarqué COBOL, CICS/IMS) — **charger le dossier 08
   uniquement si Db2/z/OS/COBOL/CICS est concerné**. Ne transposer aucune recommandation
   d'un moteur à l'autre (PL/SQL, ASSM, `DBMS_STATS`, `CONNECT BY`, RUNSTATS...). Ne pas
   transposer Oracle vers PostgreSQL/MySQL/SQL Server ni l'inverse.
4. **Vérifier** avec `01-essentiel/checklist-audit.md`.
5. Pour chaque problème trouvé :
   - **Problème** : ce qui consomme des ressources inutilement
   - **Règle appliquée** : laquelle (numéro + titre) et ses préconditions
   - **Correction** : code sobre, sémantiquement équivalent (lignes,
     multiplicité, NULL, types, bornes temporelles, ordre, atomicité)
   - **Vérification sémantique** : ce qui garantit que le résultat métier est préservé
   - **GAIN** : classé **mesuré**, **estimé avec hypothèses**, ou **non mesuré**.
     Sans données : « gain potentiel à mesurer », jamais un facteur inventé.
6. **Un audit est une lecture et une proposition.** Il n'autorise aucun DML,
   DDL, changement de journalisation, suppression d'index ou collecte coûteuse
   sur une production. Ne jamais exécuter TRUNCATE, DROP, NOLOGGING ou un
   benchmark mutateur pendant un audit. Ne jamais prétendre avoir exécuté un
   plan ou mesuré un gain sans l'avoir fait. Sans accès à une base, fournir
   un protocole de vérification et annoncer cette limite.

## Principes transversaux

- **Préserver la sémantique** : mêmes lignes, mêmes multiplicités, mêmes NULL,
  mêmes bornes temporelles. Comparer à charge, données, paramètres, cache et
  concurrence documentés.
- **Mesurer avant d'optimiser** : distinguer plan estimé et plan réellement
  exécuté (`EXPLAIN ANALYZE` exécute la requête ; choisir un environnement de
  test autorisé).
- **Classer chaque gain** : mesuré / estimé avec hypothèses / non mesuré.
  Distinguer latence, CPU, lectures logiques/physiques, écritures, volume
  réseau, mémoire maximale, stockage et temps de maintenance. Un coût estimé
  de l'optimiseur n'est pas une mesure d'exécution.
- **Sobriété > force brute** : requête bien écrite > matériel surdimensionné.
- **Pas de redondance accidentelle** : une donnée stockée une fois — mais
  préserver les instantanés métier volontaires (prix facturé, etc.).
- **Limiter les écritures** : chaque DML = redo/undo = I/O disque.

## Hors scope (ne pas charger ce skill pour)

- du SQL purement fonctionnel sans enjeu de performance/sobriété
- de la modélisation métier (UML, MCD hors Merise)
- de l'infrastructure hors SGBD (réseau, hébergement, conteneurs)
- des questions de licence/auteur du skill lui-même
