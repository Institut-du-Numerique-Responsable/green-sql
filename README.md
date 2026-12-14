<!--
green-sql — Copyright (c) 2026 Guillaume Gallon (gridboy)
Distribué sous licence CeCILL v2.1 (voir LICENSE). Citation de l'auteur requise.
-->

# green-sql 🌱

🇬🇧 [English version](README.en.md)

> **Du SQL sobre.** green-sql aide les agents IA à auditer des requêtes SQL, du
> PL/SQL et des schémas de bases de données pour réduire les ressources
> mobilisées. Le corpus provient de cours Oracle et Merise ; ses recommandations
> sont conditionnelles et doivent être adaptées au SGBD et à sa version. Le skill
> préserve les résultats métier et distingue les gains mesurés des gains à vérifier.

Un **skill** (Agent Skills standard : Vibe, Claude Code, Codex, et tout agent
compatible) avec des règles sourcées d'écoconception de la couche données.

<!-- Stickers / Badges -->
<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/licence-CeCILL%20v2.1-blue.svg?style=for-the-badge" alt="Licence CeCILL v2.1"></a>
  <img src="https://img.shields.io/badge/type-Agent%20Skill-8A2BE2.svg?style=for-the-badge" alt="Agent Skill">
  <img src="https://img.shields.io/badge/Green%20IT-Sobriété%20SQL-00C853.svg?style=for-the-badge" alt="Green IT">
  <img src="https://img.shields.io/badge/langue-Français-0055D4.svg?style=for-the-badge" alt="Français">
  <img src="https://img.shields.io/badge/SQL-Oracle%20%2B%20Merise-orange.svg?style=for-the-badge" alt="SQL Oracle + Merise">
  <img src="https://img.shields.io/badge/agents-Vibe%20%7C%20Claude%20Code%20%7C%20Codex-black.svg?style=for-the-badge" alt="Agents compatibles">
  <a href="#auteur--licence"><img src="https://img.shields.io/badge/auteur-Guillaume%20Gallon%20(gridboy)-green.svg?style=for-the-badge" alt="Auteur"></a>
</p>

---

## Pourquoi ?

Une requête mal écrite peut mobiliser bien plus de ressources qu'une requête
sobre. Un index inutile ralentit toutes les écritures. Un schéma avec de la
redondance accidentelle gaspille du stockage à chaque lecture.

**green-sql** donne à ton agent IA des règles sourcées pour détecter et corriger
ces problèmes, en préservant les résultats métier et en classant chaque gain :
**mesuré**, **estimé avec hypothèses**, ou **non mesuré**.

## Périmètre et limites

Le skill couvre trois familles de SGBD, **sans transposition d'un moteur à l'autre** :

| Famille | Dossier | Exemples |
|---|---|---|
| Oracle (socle documentaire historique) | `02`–`06` | PL/SQL, ASSM, tablespaces, `DBMS_STATS`, `CONNECT BY` |
| Open source | `07-open/` | PostgreSQL (`EXPLAIN ANALYZE`, index partiels), MySQL/MariaDB (`ANALYZE TABLE`), SQLite (propriétés relationnelles uniquement) |
| Mainframe | `08-mainframe/` | Db2 for z/OS (`RUNSTATS`, `PLAN_TABLE`, BIND/variables hôtes, `FETCH FIRST`, APPLCOMPAT, pagination par clé, isolation, packages) + SQL embarqué COBOL/CICS/IMS (rowsets bornés, SQLCA, indicateurs NULL, syncpoint CICS, reprise batch, métriques GETPAGE/MIPS) |

Le skill fournit des **instructions** : il n'embarque aucun moteur SQL ni connexion
automatique à une production. Moins de ressources mobilisées est un indicateur
intermédiaire, pas une mesure directe d'énergie économisée.

## Exemple concret

```sql
-- ❌ Avant : fonction sur la colonne -> pas d'index, full scan
--    (même projection, même besoin métier : commandes de l'année 2026)
SELECT id, total_amount, created_at
FROM orders
WHERE EXTRACT(YEAR FROM created_at) = 2026;

-- ✅ Après : intervalle semi-ouvert sargable sur la colonne DATE
SELECT id, total_amount, created_at
FROM orders
WHERE created_at >= DATE '2026-01-01'
  AND created_at <  DATE '2027-01-01';
```

**Problème** : `EXTRACT(YEAR FROM created_at)` empêche l'utilisation d'un index sur `created_at`.
**Correction** : intervalle semi-ouvert `>= début AND < début année suivante` (inclut tout le 31 décembre).
**GAIN** : non mesuré par défaut — réduction potentielle de la part de table lue, à mesurer (lectures logiques avant/après).
**Protocole** : mêmes données, mêmes binds, répétitions documentées, comparaison des résultats en multiensembles.

## Contenu

```
skills/green-sql/                  ← package source unique
├── SKILL.md                        ← point d'entrée, procédure d'audit
├── 01-essentiel/                   ← ⭐ top 25 règles + checklist d'audit
├── 02-requetes/                    ← SQL de base et avancé
├── 03-conception/                  ← schéma Merise, index, structure physique
├── 04-plsql/                       ← PL/SQL sobre et avancé
├── 05-sgbd-oracle/                 ← admin SGBD + optimisation Oracle
├── 06-avance/                      ← pratiques transversales avancées
├── 07-open/                        ← SGBD open source : PostgreSQL, MySQL/MariaDB, SQLite
├── 08-mainframe/                   ← mainframe : DB2 for z/OS (RUNSTATS, PLAN_TABLE, MIPS...)
└── en/                             ← traduction anglaise (mêmes règles)
```

### Format de chaque règle

```
### Règle SQL-2 — WITH (CTE) pour factoriser
**Problème** : un bloc coûteux peut être recalculé à chaque occurrence.
**Règle** : déclarer le bloc dans un WITH (peut être fusionné/matérialisé selon le plan).
**Exemple** : ❌ ... → ✅ WITH agg AS (...) SELECT ...
**GAIN** : non mesuré par défaut — statut de preuve précisé (mesuré / estimé / non mesuré).
**Source** : Advanced SQL V1 4-26 ; Oracle, query transformations
```

### Quelques règles phares

| Règle | Gain |
|---|---|
| Projeter les colonnes utiles | octets réseau réduits — **non mesuré** par défaut |
| Filtres sargables (intervalle semi-ouvert sur DATE) | part de table lue potentiellement réduite |
| `EXISTS` selon sémantique et plan | non mesuré — comparer les plans |
| Schéma normalisé (redondance accidentelle) | moins de stockage et d'écritures |
| `BULK COLLECT` borné + `FORALL` en PL/SQL | échanges réduits selon le nombre de lots |
| Frontière de commit selon le contrat métier | I/O redo/undo à évaluer, non garanti |
| Partition pruning (Oracle, justifié) | partitions utiles seules lues — à mesurer |
| Index ciblés, décisions vérifiables | coût en écriture intégré à l'audit |

## Installation rapide par hôte

Depuis la racine du clone, le package source unique est `skills/green-sql/`.

```bash
# Mistral Vibe
mkdir -p ~/.vibe/skills && cp -r skills/green-sql ~/.vibe/skills/
# puis dans Vibe : /green-sql

# Codex (OpenAI)
mkdir -p ~/.agents/skills && cp -r skills/green-sql ~/.agents/skills/
# puis dans Codex : $green-sql

# Claude Code
mkdir -p ~/.claude/skills && cp -r skills/green-sql ~/.claude/skills/
# puis dans Claude : /green-sql
```

- **Installation existante** : ne jamais écraser silencieusement — supprimer l'ancien
  répertoire ou copier explicitement après vérification.
- **Désinstallation** : supprimer le répertoire `green-sql` du dossier `skills` de l'hôte.
- **Variantes projet** : certains hôtes acceptent des skills au niveau projet — voir leur documentation.

## Utilisation

1. Charge le skill (`/green-sql` sur Vibe/Claude, `$green-sql` sur Codex)
2. Montre-lui un fichier SQL / PL/SQL / un schéma à auditer
3. Il répond avec : **Localisation → Problème → Préconditions/SGBD → Règle →
   Correction → Vérification sémantique → Gain et statut de preuve → Compromis/risques**

Prompt proposé pour une première demande :
> « Audite cette requête Oracle 19c. Préserve les résultats et les transactions.
> Donne les problèmes, les corrections proposées et les mesures nécessaires.
> N'exécute rien sur la base. »

## Validation et compatibilité

| Hôte | Structure | Essai réel |
|---|---|---|
| Mistral Vibe | frontmatter Agent Skills validé | voir docs de validation |
| Codex | frontmatter Agent Skills validé | voir docs de validation |
| Claude Code | frontmatter Agent Skills validé | voir docs de validation |

La compatibilité concerne **l'hôte** qui charge les fichiers ; un appel API nu à un
modèle ne découvre pas un dossier de skills. Inscrire « non testé » quand aucune
exécution réelle n'a été faite.

## Sources

Cours Oracle 9i (Introduction to SQL, Advanced SQL, PL/SQL Avancé,
DBA Fundamentals I & II, Performance Tuning Guide) et Merise (Supinfo) — sources
historiques, non redistribuées. Voir `docs/` pour les références officielles
versionnées.

## Auteur & Licence

**Guillaume Gallon (gridboy)** — ✉️ guillaume.gallon@gmail.com

Distribué sous **licence CeCILL v2.1** (licence libre française, CEA/CNRS/Inria).
Voir [`LICENSE`](LICENSE) pour le texte de la licence et les mentions de droits.
