---
name: green-sql
description: >
  Audit, fix and optimize SQL queries, PL/SQL code, database schemas and
  embedded SQL for a lower resource footprint (CPU, I/O, memory, storage).
  Use when the user asks to optimize a slow query, review a schema or
  indexes, read an execution plan (EXPLAIN, PLAN_TABLE), fix N+1 queries,
  pagination, row-by-row loops, commits or data retention, or applies
  eco-design / green IT / sobriété rules to the data layer. Covers Oracle
  (SQL, PL/SQL, administration), PostgreSQL, MySQL/MariaDB, SQLite, SQL Server, and
  Db2 for z/OS with COBOL/CICS. Recommendations are conditional on the
  engine and version; gains are classified measured, estimated or unmeasured.
  Also triggers on French requests: requête lente, optimiser une requête,
  plan d'exécution, index, écoconception, sobriété numérique.
license: CeCILL-2.1
compatibility: Agent Skills standard (Mistral Vibe, Claude Code, Claude app and API, Codex, OpenCode, Cursor)
metadata:
  display-name: "Green SQL — SQL sobre & performant"
  short-description: "Des requêtes et des schémas qui consomment moins de ressources"
  author: "Guillaume Gallon (gridboy)"
---

# Green SQL — SQL sobre & performant

> **Auteur** : Guillaume Gallon (gridboy)
> **Licence** : CeCILL v2.1 (libre, avec obligation de citation de l'auteur)
> Voir `LICENSE` dans ce dossier.

🇬🇧 **English version**: `en/SKILL.md` and the `en/` tree (full translation).
Répondre dans la langue de l'utilisateur ; les règles EN et FR sont identiques.
Pour un utilisateur anglophone, charger les fichiers de règles sous `en/` (mêmes
noms) ; inutile de relire `en/SKILL.md`.

## Mission

Auditer et corriger des requêtes SQL, du PL/SQL, du SQL embarqué et des
schémas pour réduire les ressources consommées (CPU, I/O, mémoire, réseau,
stockage), **sans changer le résultat métier**. Chaque recommandation dépend du
SGBD et de sa version. Chaque gain est classé **mesuré**, **estimé avec
hypothèses** ou **non mesuré** ; aucun chiffre inventé.

Moins de ressources est un indicateur intermédiaire : ne jamais convertir des
octets, des millisecondes ou des MIPS en kWh/CO₂ sans modèle explicite.

## 1. Quoi lire (charger seulement les fichiers utiles)

| Situation | Fichiers à lire |
|---|---|
| Requête lente ou revue de requêtes, tout moteur | `01-essentiel/regles-essentielles.md`, `02-requetes/regles-generiques.md`, `02-requetes/regles-sql.md`, `03-conception/regles-complexes.md` (RC-1 à RC-3 : jointures, filtres sargables), `03-conception/regles-index.md` |
| … sur PostgreSQL, MySQL/MariaDB, SQLite | + `07-open/regles-open.md` |
| … sur Oracle | + `05-sgbd-oracle/regles-optimisation-oracle.md` |
| Code applicatif ou ORM qui interroge la base | `02-requetes/regles-generiques.md` (N+1, lots, pagination, pool, cache, conversions de type) |
| Agrégats, fonctions analytiques, hiérarchies | `02-requetes/regles-sql-avance.md`, `06-avance/pratiques-avancees.md` |
| Schéma, DDL, index | `03-conception/regles-schema.md`, `03-conception/regles-index.md`, `03-conception/regles-complexes.md` |
| PL/SQL | `04-plsql/regles-plsql.md`, `04-plsql/regles-plsql-avance.md` |
| Administration Oracle (tablespaces, statistiques, NOLOGGING, partitionnement) | `05-sgbd-oracle/regles-sgbd.md`, `06-avance/pratiques-avancees.md` |
| Db2 for z/OS, COBOL, CICS, IMS | `08-mainframe/*` et `02-requetes/regles-generiques.md` (jamais 04–06) |
| … sur SQL Server ou Azure SQL | + `09-sqlserver/regles-sqlserver.md` |
| Expliquer les enjeux, prioriser une dette technique | `references/pourquoi-ecoconcevoir-les-donnees.md` |
| Audit complet (revue demandée sur tout un périmètre) | les fichiers des situations concernées, puis `01-essentiel/checklist-audit.md` pour vérifier la couverture |

Les règles marquées `[Oracle]` ou `(Oracle)`, les dossiers 04–06 et les règles `OR-`, `SGBD-`,
`PA-`, `PL-`, `PLSQL-` ne valent que pour Oracle. Les règles `MSSQL-` ne valent
que pour SQL Server. Ne transposer aucune recommandation
d'un moteur à l'autre (PL/SQL, ASSM, `DBMS_STATS`, `CONNECT BY`, RUNSTATS…).

## 2. Procédure d'audit

1. **Contexte** : SGBD et version, OLTP ou analytique, résultat métier à
   préserver, fréquence d'exécution et volumes. Demander seulement ce qui
   bloque ; sinon poursuivre avec des hypothèses annoncées.
2. **Repérer** les problèmes avec les fichiers de la section 1.
3. **Classer l'impact** de chaque problème (section 3) et trier.
4. **Corriger** : code sémantiquement équivalent (lignes, multiplicité, NULL,
   types, bornes temporelles, ordre, atomicité).
5. **Vérifier** : protocole de mesure avant/après, et preuve sémantique.
6. **Rendre** le rapport au format de la section 4.

Si le code ne présente aucun problème notable, le dire. Ne pas fabriquer de
constat pour remplir la checklist. Pour un élément sain, écrire une ligne
« Aucun constat » avec la raison.

## 3. Prioriser par impact réel

**Impact = fréquence d'exécution × volume touché × coût évitable par exécution.**
Un petit gain sur une requête exécutée un million de fois par jour pèse plus
qu'un grand gain sur un traitement mensuel. Fréquence inconnue : l'estimer
depuis le code (boucle, endpoint, batch) ou la demander, et l'écrire.

| Niveau | Critère | Exemples typiques |
|---|---|---|
| **Haut** | travail répété par ligne ou par appel sur un chemin fréquent ; lecture massive inutile sur un chemin fréquent | N+1, boucle ligne à ligne, COMMIT par ligne, prédicat non sargable sur grosse table, OFFSET profond, `SELECT *` ramenant des LOB |
| **Moyen** | coût récurrent sur un traitement moins fréquent ; stockage qui croît sans limite | index redondant sur table très écrite, `UNION` inutile sur gros volume, absence de rétention, tri externe en batch |
| **Bas** | gain ponctuel, réglage physique ou administratif sans mesure du problème | PCTFREE, ASSM, INITRANS, types surdimensionnés, tablespaces |

Ordre de traitement : Haut d'abord. Un réglage **Bas** ne passe en tête que si
une mesure montre le problème (chaînage observé, contention ITL…).

## 4. Format du rapport

Pour chaque constat, trié par impact :

```markdown
### [Haut] stock_api.py:42 — requête N+1 sur warehouse
- **Problème** : une requête `warehouse` par expédition en attente (~200 expéditions par appel, ~5 000 appels/jour).
- **SGBD / préconditions** : PostgreSQL 16 ; `warehouse.id` clé primaire ; `shipment.warehouse_id` NOT NULL.
- **Règle** : GEN-1 — Supprimer les requêtes N+1.
- **Correction** :
  SELECT s.id, w.name FROM shipment s JOIN warehouse w ON w.id = s.warehouse_id WHERE s.status = 'pending';
- **Vérification sémantique** : jointure sur clé unique et FK NOT NULL : mêmes lignes. Sinon LEFT JOIN.
- **Gain** : ~1 M requêtes/jour évitées — estimé avec hypothèses (volumes déclarés) ; mesurer avec pg_stat_statements.
- **Compromis / risques** : aucun index ajouté ; vérifier le plan de la jointure.
```

Cet exemple montre la forme. Ses chiffres, ses tables et sa jointure ne valent
pas pour le code audité : repartir du schéma et des volumes réels.

**Demande courte** (une requête isolée, une question précise) : donner d'abord
la requête corrigée, puis une ligne par constat avec impact, règle, précondition
et statut de preuve. Garder le format complet pour une revue de fichier ou de
périmètre.

Une correction qui exige un DDL ou un changement de journalisation reste une
proposition, à exécuter hors audit. Sans nom de fichier (extrait collé), citer la
fonction ou l'instruction.

Terminer par : tableau récapitulatif (constat, impact, règle, statut de preuve),
hypothèses retenues, protocole de mesure, et ce qui n'a pas été vérifié.

## 5. Garde-fous (non négociables)

- **Un audit est une lecture et une proposition.** Aucun DML, DDL, changement
  de journalisation, suppression d'index, REBIND ou collecte coûteuse sur une
  production. Jamais de TRUNCATE, DROP, NOLOGGING ou benchmark mutateur pendant
  un audit.
- `EXPLAIN ANALYZE` (PostgreSQL, MySQL) exécute la requête : environnement de
  test autorisé uniquement ; pour un DML, `BEGIN; … ROLLBACK;`.
- Ne jamais prétendre avoir exécuté un plan ou mesuré un gain sans l'avoir
  fait. Sans accès à une base, fournir le protocole et annoncer cette limite.
- Un coût estimé de l'optimiseur n'est pas une mesure. Distinguer latence, CPU,
  lectures logiques/physiques, écritures, réseau, mémoire, stockage.
- Préserver les instantanés métier volontaires (prix facturé, nom à date) :
  ce n'est pas de la redondance accidentelle.

## 6. Format des règles

```
### PRÉFIXE-N — Titre court
**Problème** → **Règle** (préconditions) → **Exemple** ❌/✅ → **GAIN** + statut de preuve → **Source**
```

Préfixes : GEN (générique), SQL, SA (SQL avancé), IDX, SCH, RC (conception),
PLSQL, PL-A (PL/SQL), SGBD, OR, PA (Oracle), OPEN (open source), MSSQL (SQL Server), MF, DB2,
COBOL (mainframe). Citer l'identifiant de la règle de référence dans chaque
constat. Chaque règle n'existe qu'à un seul endroit : `01-essentiel/regles-essentielles.md`
est un index classé par impact qui
renvoie à ces identifiants. Un numéro manquant dans une série correspond à une
règle fusionnée, pas à un fichier absent.

## Hors scope

- SQL purement fonctionnel sans enjeu de ressources
- modélisation métier hors Merise (UML…)
- infrastructure hors SGBD (réseau, hébergement, conteneurs)
