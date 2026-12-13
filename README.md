# green-sql 🌱

Skill d'écoconception pour la couche données : SQL, PL/SQL et SGBD sobres.

**Objectif** : moins de CPU, moins d'I/O disque, moins de mémoire, moins de stockage = moins d'énergie consommée.

## Contenu

| Fichier | Rôle |
|---|---|
| `SKILL.md` | Point d'entrée, format des règles, procédure d'audit |
| `.vibe/skills/green-sql/regles-essentielles.md` | ⭐ Top 25 règles par impact éco (Tier 1/2/3) |
| `regles-sql.md` / `regles-sql-avance.md` | Requêtes SQL de base et avancées |
| `regles-complexes.md` | Jointures, structure physique, ordre des filtres |
| `regles-optimisation-oracle.md` | Optimisations Oracle (partition pruning, hints, MV...) |
| `regles-plsql.md` / `regles-plsql-avance.md` | PL/SQL sobre (BULK, transactions, triggers) |
| `regles-index.md` / `regles-schema.md` / `regles-sgbd.md` | Index, conception Merise, administration |
| `pratiques-avancees.md` | Pratiques transversales (ASSM, Resource Manager, GTT...) |
| `checklist-audit.md` | Checklist 41 points |

Chaque règle suit le format : **Problème → Règle → Exemple ❌→✅ → GAIN chiffré → Source**.

## Installation

```bash
# Vibe
cp -r .vibe/skills/green-sql ~/.vibe/skills/

# Claude Code
cp -r .vibe/skills/green-sql ~/.claude/skills/
```

## Sources

Cours Oracle 9i (Introduction to SQL, Advanced SQL, PL/SQL, DBA Fundamentals I/II, Performance Tuning) et Merise (Supinfo).
