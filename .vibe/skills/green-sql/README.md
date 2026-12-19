# green-sql 🌱

Skill d'écoconception de la couche données : moins de CPU, d'I/O, de mémoire et
de stockage, à résultat métier identique. Les recommandations dépendent du SGBD
et de sa version ; chaque gain est classé mesuré, estimé avec hypothèses ou non
mesuré.

🇬🇧 English: [`en/README.md`](en/README.md)

## Utilisation

L'hôte (Claude Code, Codex, Mistral Vibe) charge `SKILL.md`. Ce fichier indique à
l'agent quels fichiers de règles lire selon la situation, comment classer chaque
problème par impact (`fréquence × volume × coût évitable`) et quel rapport rendre.

Exemple de demande :

> « Audite cette requête PostgreSQL 16, exécutée 50 000 fois par jour.
> Classe les problèmes par impact. N'exécute rien sur la base. »

L'audit reste en lecture seule : aucun DML, DDL ou benchmark mutateur.

## Pourquoi la couche données ?

Les requêtes répétées, les copies conservées et les batchs consomment CPU,
mémoire, I/O et stockage à chaque exécution. La dette technique peut amplifier
ces coûts ou empêcher de les corriger en sécurité, y compris dans les
applications COBOL/Db2. Mesure les ressources par service rendu et au total :
une accélération ne prouve pas une économie d'énergie.

→ [Guide SQL, mainframe et dette technique](references/pourquoi-ecoconcevoir-les-donnees.md)

## Arborescence

```
green-sql/
├── SKILL.md            ← point d'entrée : routage, procédure, grille d'impact, format du rapport
├── README.md           ← ce fichier
├── 01-essentiel/       ← index des règles essentielles par impact + checklist d'audit
├── 02-requetes/        ← règles génériques tous moteurs (GEN), SQL de base et avancé
├── 03-conception/      ← schéma Merise, index, structure physique
├── 04-plsql/           ← PL/SQL de base et avancé
├── 05-sgbd-oracle/     ← administration et optimisation Oracle
├── 06-avance/          ← pratiques avancées
├── 07-open/            ← PostgreSQL, MySQL/MariaDB, SQLite
├── 08-mainframe/       ← Db2 for z/OS, COBOL/CICS/IMS
├── 09-sqlserver/       ← SQL Server et Azure SQL (MSSQL)
├── references/         ← guide des enjeux et de la dette technique
└── en/                 ← version anglaise (mêmes règles, guide en/SKILL.md)
```

Chaque règle : **Problème → Règle → Exemple ❌/✅ → GAIN et statut de preuve → Source**.

## Installation

Depuis la racine du dépôt :

```bash
# Claude Code
mkdir -p ~/.claude/skills && cp -r skills/green-sql ~/.claude/skills/

# Codex (OpenAI)
mkdir -p ~/.agents/skills && cp -r skills/green-sql ~/.agents/skills/

# Mistral Vibe
mkdir -p ~/.vibe/skills && cp -r skills/green-sql ~/.vibe/skills/
```

N'écrase pas une installation existante sans vérifier. Pour désinstaller,
supprime le dossier `green-sql` du dossier `skills` de l'hôte.

## Auteur et licence

**Guillaume Gallon (gridboy)** — guillaume.gallon@gmail.com

Licence **CeCILL v2.1**. Les fichiers `LICENSE` et `NOTICE` de ce dossier
contiennent le texte de la licence et les mentions de droits.
