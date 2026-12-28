<!--
green-sql — Copyright (c) 2026 Guillaume Gallon (gridboy)
Distribué sous licence CeCILL v2.1 (voir LICENSE). Citation de l'auteur requise.
-->

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Institut-du-Numerique-Responsable/.github/main/profile/assets/inr-logo-horizontal-blanc.svg">
    <img src="https://raw.githubusercontent.com/Institut-du-Numerique-Responsable/.github/main/profile/assets/inr-logo-horizontal-couleur.svg" alt="Institut du Numérique Responsable" width="300">
  </picture>
</p>

# green-sql 🌱

🇬🇧 [English version](README.en.md)

> **Du SQL sobre.** green-sql est un skill pour agents IA (Claude Code, application Claude, Codex,
> Mistral Vibe et tout hôte compatible Agent Skills). Il audite des requêtes SQL,
> du PL/SQL, du SQL embarqué COBOL et des schémas, classe chaque problème par
> impact réel et propose des corrections qui préservent le résultat métier.

<!-- Stickers / Badges -->
<p align="center">
  <a href="https://github.com/Institut-du-Numerique-Responsable/green-sql/releases/latest"><img src="https://img.shields.io/github/v/release/Institut-du-Numerique-Responsable/green-sql?style=for-the-badge" alt="Dernière version"></a>
  <a href="https://github.com/Institut-du-Numerique-Responsable/green-sql/actions/workflows/validate.yml"><img src="https://img.shields.io/github/actions/workflow/status/Institut-du-Numerique-Responsable/green-sql/validate.yml?style=for-the-badge&label=validation" alt="Validation de la structure"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/licence-CeCILL%20v2.1-blue.svg?style=for-the-badge" alt="Licence CeCILL v2.1"></a>
  <img src="https://img.shields.io/badge/type-Agent%20Skill-8A2BE2.svg?style=for-the-badge" alt="Agent Skill">
  <img src="https://img.shields.io/badge/Green%20IT-Sobriété%20SQL-00C853.svg?style=for-the-badge" alt="Green IT">
  <img src="https://img.shields.io/badge/langue-Français%20%7C%20English-0055D4.svg?style=for-the-badge" alt="Français et anglais">
  <img src="https://img.shields.io/badge/SGBD-Oracle%20%7C%20PostgreSQL%20%7C%20MySQL%20%7C%20Db2%20z%2FOS-orange.svg?style=for-the-badge" alt="SGBD couverts">
  <img src="https://img.shields.io/badge/agents-Vibe%20%7C%20Claude%20%7C%20Codex-black.svg?style=for-the-badge" alt="Agents compatibles">
  <a href="#auteur--licence"><img src="https://img.shields.io/badge/auteur-Guillaume%20Gallon%20(gridboy)-green.svg?style=for-the-badge" alt="Auteur"></a>
</p>

<p align="center"><strong>Site de présentation</strong> : <a href="https://institut-du-numerique-responsable.github.io/green-sql/">institut-du-numerique-responsable.github.io/green-sql</a></p>

---

## Ce que fait le skill

Tu donnes à ton agent une requête, un fichier PL/SQL, un programme COBOL ou du
code applicatif qui interroge une base. L'agent :

1. identifie le SGBD, sa version, la fréquence d'exécution et les volumes ;
2. charge seulement les règles utiles (Oracle, PostgreSQL, MySQL/MariaDB, SQLite, Db2 for z/OS) ;
3. classe chaque problème **Haut**, **Moyen** ou **Bas** selon
   `fréquence × volume × coût évitable` ;
4. propose une correction sémantiquement équivalente (mêmes lignes, NULL, ordre, atomicité) ;
5. classe chaque gain **mesuré**, **estimé avec hypothèses** ou **non mesuré**, et donne le protocole de mesure.

L'audit reste en lecture seule. L'agent n'exécute ni DML, ni DDL, ni `TRUNCATE`,
ni benchmark mutateur, et n'invente aucun chiffre.

## Exemple de constat

```markdown
### [Haut] orders_api.py:42 : requête N+1 sur customer
- Problème : une requête customer par commande ouverte (~500 par appel, ~20 000 appels/jour).
- SGBD / préconditions : PostgreSQL 16 ; customer.id clé primaire ; orders.customer_id NOT NULL.
- Règle : GEN-1, supprimer les requêtes N+1.
- Correction :
  SELECT o.id, c.name FROM orders o JOIN customer c ON c.id = o.customer_id WHERE o.status = 'open';
- Vérification sémantique : jointure sur clé unique et FK NOT NULL, donc mêmes lignes.
- Gain : ~10 M requêtes/jour évitées, estimé avec hypothèses ; mesurer avec pg_stat_statements.
- Compromis / risques : aucun index ajouté ; vérifier le plan de la jointure.
```

Le rapport se termine par un tableau récapitulatif trié par impact, les
hypothèses, le protocole de mesure et la liste de ce qui n'a pas été vérifié.

## Pourquoi la couche données ?

Une requête exécutée sur chaque écran, une écriture répercutée dans plusieurs
index ou un batch relancé chaque nuit consomment CPU, mémoire, I/O et stockage à
chaque exécution. Un petit surcoût répété un million de fois par jour pèse plus
qu'un gros surcoût mensuel : green-sql priorise donc par fréquence.

Les données conservées sans limite occupent aussi stockage, sauvegardes et
maintenance. Le [RGESN 2024](https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/)
inclut la gestion des durées de conservation.

Sur mainframe, les applications COBOL/Db2 traitent de gros volumes
transactionnels et batch. Un appel SQL ligne par ligne ou une reprise complète
de batch s'y répète des millions de fois. Mesure la fréquence, les GETPAGE, le
temps CPU et les volumes écrits, pas seulement la durée d'une requête.

La dette technique entretient ces coûts : une requête écrite pour une petite
table, un index dont personne ne connaît l'usage, un batch sans reprise fiable.
Une remédiation ciblée, mesurée et réversible coûte souvent moins qu'une refonte,
car la migration et le double fonctionnement ont aussi un coût.

Une baisse du temps de réponse, des GETPAGE ou des MSU ne mesure pas des kWh
économisés. Compare les ressources par service rendu et au total.

→ [Guide : enjeux SQL, mainframe et dette technique](skills/green-sql/references/pourquoi-ecoconcevoir-les-donnees.md)

## Périmètre

| Famille | Dossier | Contenu |
|---|---|---|
| Tous moteurs | `01-essentiel/`, `02-requetes/` | règles essentielles par impact, N+1, pagination par clé, écritures par lots, rétention, pool de connexions, cache, sargabilité, EXISTS, CTE, UNION ALL |
| Conception | `03-conception/` | normalisation Merise, index, types, clés primaires, jointures |
| Oracle | `04-plsql/`, `05-sgbd-oracle/`, `06-avance/` | PL/SQL (`BULK COLLECT`, `FORALL`), plans `DBMS_XPLAN`, statistiques, NOLOGGING, partitionnement |
| Open source | `07-open/` | PostgreSQL (`EXPLAIN ANALYZE`, index partiels), MySQL/MariaDB (`ANALYZE TABLE`, `EXPLAIN ANALYZE`), SQLite |
| SQL Server | `09-sqlserver/` | plan réel et lectures, Query Store, conversions implicites, `sp_executesql`, `NOLOCK`, fonctions scalaires, index filtrés |
| Mainframe | `08-mainframe/` | Db2 for z/OS (RUNSTATS, PLAN_TABLE, APPLCOMPAT, isolation, packages) et SQL embarqué COBOL/CICS/IMS (rowsets, SQLCA, syncpoint, reprise batch) |

L'agent ne transpose aucune règle d'un moteur à l'autre. Le skill
contient des instructions, sans moteur SQL ni connexion automatique à une base.

## Installation

**Claude Code, en une commande** (plugin) :

```
/plugin install green-sql --marketplace Institut-du-Numerique-Responsable/green-sql
```

Ou copie le dossier, depuis la racine du clone :

```bash
# Claude Code
mkdir -p ~/.claude/skills && cp -r skills/green-sql ~/.claude/skills/

# Codex (OpenAI)
mkdir -p ~/.agents/skills && cp -r skills/green-sql ~/.agents/skills/

# Mistral Vibe
mkdir -p ~/.vibe/skills && cp -r skills/green-sql ~/.vibe/skills/
```

**Application Claude (claude.ai, Claude Desktop)** : construis l'archive, puis
importe-la dans *Paramètres > Fonctionnalités > Skills* (l'exécution de code doit
être activée).

```bash
bash scripts/package-skill.sh   # produit dist/green-sql.zip
```

La même archive sert à l'API Claude (point d'accès `/v1/skills`).

- **Mise à jour** : supprime l'ancien dossier `green-sql` avant de copier. Ne l'écrase pas sans vérifier.
- **Désinstallation** : supprime le dossier `green-sql` du dossier `skills` de l'hôte.
- **Niveau projet** : certains hôtes acceptent un dossier de skills par projet ; consulte leur documentation.

## Utilisation

Invoque le skill (`/green-sql` sur Claude Code et Vibe, `$green-sql` sur Codex),
ou décris simplement ta demande : l'hôte le charge quand elle porte sur la
performance ou la sobriété SQL.

Exemples de demandes :

> « Audite cette requête Oracle 19c. Préserve les résultats et les transactions.
> Elle tourne 50 000 fois par jour. N'exécute rien sur la base. »

> « Ce service Python fait-il des requêtes N+1 sur PostgreSQL 16 ? Classe les problèmes par impact. »

> « Revois ce programme COBOL batch Db2 12 : appels SQL, commits, reprise. »

Donne la fréquence d'exécution et les volumes quand tu les connais : l'agent
classe l'impact plus juste.

## Revue automatique des pull requests

`examples/github-action/sql-review.yml` est un workflow GitHub à copier dans ton
dépôt : à chaque pull request qui touche du SQL, un agent charge green-sql, lit
le diff et poste un commentaire. Chaque exécution appelle un modèle, donc coûte.
Le workflow n'a pas encore tourné en CI. Voir [docs/ci-review.md](docs/ci-review.md).

## Contenu du package

```
skills/green-sql/
├── SKILL.md            ← point d'entrée : routage, procédure, grille d'impact, format du rapport
├── 01-essentiel/       ← index des règles essentielles par impact + checklist d'audit
├── 02-requetes/        ← règles génériques (GEN), SQL de base (SQL) et avancé (SA)
├── 03-conception/      ← schéma (SCH), index (IDX), structure physique (RC)
├── 04-plsql/           ← PL/SQL (PLSQL, PL-A)
├── 05-sgbd-oracle/     ← administration (SGBD) et optimisation Oracle (OR)
├── 06-avance/          ← pratiques avancées (PA)
├── 07-open/            ← PostgreSQL, MySQL/MariaDB, SQLite (OPEN)
├── 08-mainframe/       ← Db2 for z/OS (MF, DB2) et COBOL/CICS/IMS (COBOL)
├── 09-sqlserver/       ← SQL Server et Azure SQL (MSSQL)
├── references/         ← guide des enjeux et de la dette technique
└── en/                 ← traduction anglaise, mêmes identifiants de règles
```

Chaque règle suit le même format :

```
### GEN-2 — Pagination par clé plutôt qu'OFFSET profond
**Problème** → **Règle** (préconditions) → **Exemple** ❌/✅ → **GAIN** + statut de preuve → **Source**
```

### Règles à fort impact

| Règle | Impact typique |
|---|---|
| GEN-1 : supprimer les requêtes N+1 | N+1 allers-retours ramenés à 1 ou quelques lots |
| GEN-2 : pagination par clé | lignes lues par page indépendantes de la profondeur |
| GEN-6 et PLSQL-1 : écritures par lots | moins d'allers-retours et d'exécutions |
| RC-3 : filtres sargables | accès par index possible au lieu d'un full scan |
| SQL-5 : projeter les colonnes utiles | moins d'octets transférés, surtout avec des LOB |
| GEN-7 : frontière de commit selon le contrat métier | moins d'attentes de journalisation, sans casser l'atomicité |
| GEN-3 : rétention et purge | stockage, sauvegardes et maintenance réduits |

Aucun gain n'est garanti : l'agent le mesure ou donne le protocole pour le faire.

## Documentation

Commence par le [guide](https://institut-du-numerique-responsable.github.io/green-sql/guide/fr/) : prise en main, exemples SQL, mesure d'un gain, contribution. Ses pages vivent dans [`site/guide/`](site/guide/).

| Document | Contenu |
|---|---|
| [`docs/audit-contract.md`](docs/audit-contract.md) | ce qu'un audit peut et ne peut pas faire, invariants, priorisation |
| [`docs/measurement.md`](docs/measurement.md) | plans estimés et exécutés, protocole avant/après, métriques par moteur |
| [`docs/architecture.md`](docs/architecture.md) | organisation du package, miroir Vibe, découverte par les hôtes |
| [`docs/validation.md`](docs/validation.md) | contrôles structurels, scénarios d'évaluation, matrice d'essais |
| [`docs/sources.md`](docs/sources.md) | sources historiques et références officielles datées |

Contrôle structurel : `bash scripts/validate-structure.sh`.

## Compatibilité

| Hôte | Structure Agent Skills | Essai réel |
|---|---|---|
| Claude Code | validée par le script | voir `docs/validation.md` |
| Application Claude, API Claude | archive `dist/green-sql.zip` validée par le script | voir `docs/validation.md` |
| Codex | validée par le script | voir `docs/validation.md` |
| Mistral Vibe | validée par le script | voir `docs/validation.md` |

L'hôte charge les fichiers du skill. Sans import du skill (archive ou dossier),
un appel API direct à un modèle ne le découvre pas.

## Sources

Cours Oracle 9i (Introduction to SQL, Advanced SQL, PL/SQL Avancé, DBA
Fundamentals I & II, Performance Tuning Guide) et Merise (Supinfo), cités sans
être redistribués, complétés par les documentations officielles Oracle,
PostgreSQL, MySQL, MariaDB et IBM. Liste datée : [`docs/sources.md`](docs/sources.md).

## Contribuer

Une règle fausse, une règle qui manque, un essai sur une vraie base : voir
[CONTRIBUTING.md](CONTRIBUTING.md). Le retour le plus utile est un audit
comparé à tes mesures.

## Auteur & Licence

**Guillaume Gallon (gridboy)** — ✉️ guillaume.gallon@gmail.com

Distribué sous **licence CeCILL v2.1** (licence libre française, CEA/CNRS/Inria).
Voir [`LICENSE`](LICENSE) pour le texte de la licence et les mentions de droits.
