<!--
green-sql — Copyright (c) 2026 Guillaume Gallon (gridboy)
Distribué sous licence CeCILL v2.1 (voir LICENSE). Citation de l'auteur requise.
-->

# green-sql 🌱

🇬🇧 [English version](README.en.md)

> **Du SQL sobre.** Moins de CPU, moins d'I/O disque, moins de mémoire, moins de stockage — donc moins d'énergie consommée.

Un **skill** (Vibe, Claude Code, et tout agent compatible Agent Skills) qui transforme
les bonnes pratiques Oracle 9i et Merise en **128 règles d'écoconception actionnables**,
chacune avec son **gain chiffré**.

<!-- Stickers / Badges -->
<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/licence-CeCILL%20v2.1-blue.svg?style=for-the-badge" alt="Licence CeCILL v2.1"></a>
  <img src="https://img.shields.io/badge/règles-128-2ea44f.svg?style=for-the-badge" alt="128 règles">
  <img src="https://img.shields.io/badge/type-Agent%20Skill-8A2BE2.svg?style=for-the-badge" alt="Agent Skill">
  <img src="https://img.shields.io/badge/Green%20IT-Sobriété%20SQL-00C853.svg?style=for-the-badge" alt="Green IT">
  <img src="https://img.shields.io/badge/langue-Français-0055D4.svg?style=for-the-badge" alt="Français">
  <img src="https://img.shields.io/badge/SQL-Oracle%20%2B%20Merise-orange.svg?style=for-the-badge" alt="SQL Oracle + Merise">
  <img src="https://img.shields.io/badge/agents-Vibe%20%7C%20Claude%20Code%20%7C%20Codex-black.svg?style=for-the-badge" alt="Agents compatibles">
  <a href="#auteur--licence"><img src="https://img.shields.io/badge/auteur-Guillaume%20Gallon%20(gridboy)-green.svg?style=for-the-badge" alt="Auteur"></a>
</p>

---

## Pourquoi ?

Une requête mal écrite peut consommer **10× à 1000× plus de ressources** qu'une
requête sobre. Un index inutile ralentit toutes les écritures. Un schéma
redondant gaspille du stockage et de l'énergie à chaque lecture.

**green-sql** donne à ton agent IA les règles pour détecter et corriger ces
problèmes automatiquement, avec pour chaque correction le **gain attendu**.

## Exemple concret

```sql
-- ❌ Avant : full scan + BLOB chargés + sous-requêtes corrélées × N
SELECT * FROM orders o
WHERE UPPER(o.status) LIKE '%paid%'
  AND EXISTS (SELECT o2.id FROM orders o2 WHERE o2.customer_id = o.customer_id);

-- ✅ Après green-sql :
-- GAIN : I/O disque ÷ 100, zéro BLOB inutile, 1 parcours au lieu de N
SELECT o.id, o.total_amount, o.created_at        -- colonnes utiles uniquement
FROM orders o
WHERE o.status = 'PAID'                          -- sargable → index utilisable
  AND o.created_at >= DATE '2026-01-01'
  AND EXISTS (SELECT 1 FROM customer c WHERE c.id = o.customer_id AND c.active = 1);
```

## Contenu — 128 règles avec GAIN chiffré

```
.vibe/skills/green-sql/
├── SKILL.md                  ← point d'entrée, procédure d'audit pas à pas
├── 01-essentiel/             ← ⭐ TOP 25 règles par impact (Tier 1/2/3) + checklist 41 points
├── 02-requetes/              ← SQL : EXISTS, WITH, UNION ALL, sargabilité, fonctions analytiques, CONNECT BY...
├── 03-conception/            ← schéma Merise, index (B-tree/bitmap/covering), jointures, row chaining, PCTFREE
├── 04-plsql/                 ← BULK COLLECT + FORALL, COMMIT par lots, curseurs, triggers, transactions
├── 05-sgbd-oracle/           ← tablespaces, statistiques, partition pruning, hints, direct-path, bind variables
└── 06-avance/                ← GROUPING SETS, ASSM, Resource Manager, Shared Server, GTT, vues matérialisées
```

### Format de chaque règle

```
### Règle SQL-2 — WITH clause pour factoriser
**Problème** : un bloc coûteux répété est recalculé à chaque occurrence.
**Règle** : déclarer le bloc dans un WITH pour qu'il ne soit évalué qu'une fois.
**Exemple** : ❌ ... → ✅ WITH agg AS (...) SELECT ...
**GAIN** : 2 évaluations → 1. CPU et I/O temporaire divisés par le nombre d'occurrences.
**Source** : Advanced SQL V1 4-26
```

### Quelques règles phares

| Règle | GAIN |
|---|---|
| Pas de `SELECT *` | I/O ÷ 10 à ÷ 1000 |
| Filtres sargables (pas de fonction sur colonne indexée) | full scan → <1% de la table lue |
| `EXISTS (SELECT 1)` plutôt que `IN`/corrélé | N exécutions → arrêt au 1er match |
| Schéma normalisé (Merise) | moins de redondance = moins de stockage et d'I/O |
| `BULK COLLECT` + `FORALL` en PL/SQL | 100 000 context switches → 2 |
| COMMIT par lots (pas par ligne) | 1000× moins d'I/O redo/undo |
| Partition pruning (filtrer sur la colonne de partition) | 90% d'I/O économisé sur 10 ans de données |
| Index ciblé + suppression des inutilisés | écritures accélérées + disque libéré |

## Installation

```bash
# Vibe (Mistral)
cp -r .vibe/skills/green-sql ~/.vibe/skills/
# puis dans Vibe : /reload puis /green-sql

# Claude Code
cp -r .vibe/skills/green-sql ~/.claude/skills/
# puis dans Claude : /green-sql
```

Le format SKILL.md est le standard **Agent Skills**, portable vers tout agent
compatible (Vibe, Claude Code, Codex, OpenCode, Cursor...).

## Utilisation

1. Charge le skill (`/green-sql`)
2. Montre-lui un fichier SQL / PL/SQL / un schéma à auditer
3. Il applique les règles et répond avec : **Problème → Correction → GAIN chiffré**

## Sources

Cours Oracle 9i (Introduction to SQL, Advanced SQL, PL/SQL Avancé,
DBA Fundamentals I & II, Performance Tuning Guide) et Merise (Supinfo).

## Auteur & Licence

**Guillaume Gallon (gridboy)** — ✉️ guillaume.gallon@gmail.com

Distribué sous **licence CeCILL v2.1** (licence libre française, CEA/CNRS/Inria).
Utilisation libre, y compris commerciale, **à condition de citer l'auteur** :

> « green-sql, Copyright (c) 2026 Guillaume Gallon (gridboy) — Institut du
> Numérique Responsable, diffusé sous licence CeCILL v2.1 »

Voir [`LICENSE`](LICENSE) pour le texte intégral.

---

*Parce qu'un octet non lu est un watt économisé.* ⚡
