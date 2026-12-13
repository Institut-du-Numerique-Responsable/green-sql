# green-sql 🌱

Skill d'écoconception pour la couche données : SQL, PL/SQL et SGBD sobres.

**Objectif** : moins de CPU, moins d'I/O disque, moins de mémoire, moins de stockage = moins d'énergie consommée.

## Auteur

**Guillaume Gallon (gridboy)** — Institut du Numérique Responsable
https://institutnr.org — guillaume.gallon@gmail.com

## Licence

**CeCILL v2.1** (licence libre française) — voir `LICENSE`.
Utilisation libre, y compris commerciale, **à condition de citer l'auteur** :

> « green-sql, Copyright (c) 2026 Guillaume Gallon (gridboy) — Institut du
> Numérique Responsable, diffusé sous licence CeCILL v2.1 »

## Arborescence du skill

```
.vibe/skills/green-sql/
├── SKILL.md                  ← point d'entrée, procédure d'audit
├── README.md
├── 01-essentiel/             ← ⭐ top 25 règles + checklist 41 points
├── 02-requetes/              ← SQL de base et avancé
├── 03-conception/            ← schéma Merise, index, structure physique
├── 04-plsql/                 ← PL/SQL sobre et avancé
├── 05-sgbd-oracle/           ← admin SGBD + optimisation Oracle
└── 06-avance/                ← pratiques transversales avancées
```

Chaque règle suit le format : **Problème → Règle → Exemple ❌→✅ → GAIN chiffré → Source** (128 règles).

## Installation

```bash
# Vibe
cp -r .vibe/skills/green-sql ~/.vibe/skills/

# Claude Code
cp -r .vibe/skills/green-sql ~/.claude/skills/
```

## Sources

Cours Oracle 9i (Introduction to SQL, Advanced SQL, PL/SQL, DBA Fundamentals I/II, Performance Tuning) et Merise (Supinfo).
