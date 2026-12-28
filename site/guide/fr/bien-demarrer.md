---
lang: fr
ref: start
order: 2
section: users
nav: "Bien démarrer"
title: "Installer green-sql dans Claude, Mistral Vibe ou Codex"
description: "Une commande suffit dans Claude Code, une copie de dossier dans Mistral Vibe et Codex. Installez green-sql et faites relire vos premières requêtes SQL."
---

Vous pouvez installer green-sql dans Claude Code, dans l'application Claude, dans Mistral Vibe ou dans Codex. Il n'y a rien à configurer du côté de la base : l'agent travaille sur le code que vous lui montrez. Comptez une commande pour Claude Code, une archive ou un dossier à copier pour les autres.

## Installer le skill

### Claude Code

```
/plugin install green-sql --marketplace Institut-du-Numerique-Responsable/green-sql
```

### Application Claude

Téléchargez [green-sql.zip](https://github.com/Institut-du-Numerique-Responsable/green-sql/releases/latest/download/green-sql.zip), puis ouvrez Paramètres, Fonctionnalités, Skills et importez l'archive sans la décompresser. L'application n'accepte les skills que si l'exécution de code est activée.

### Mistral Vibe et Codex

Ces deux agents lisent les skills dans un dossier de votre répertoire personnel. Commencez par récupérer le dépôt :

```bash
git clone https://github.com/Institut-du-Numerique-Responsable/green-sql.git
cd green-sql
```

Copiez ensuite le skill à l'endroit attendu par votre agent :

```bash
# Mistral Vibe
mkdir -p ~/.vibe/skills && cp -r skills/green-sql ~/.vibe/skills/

# Codex
mkdir -p ~/.agents/skills && cp -r skills/green-sql ~/.agents/skills/
```

Le jour où vous mettrez à jour green-sql, supprimez l'ancien dossier avant de copier le nouveau, sinon les deux versions se mélangeront. Si vous aviez adapté des règles, mettez vos modifications de côté avant.

## Faire relire un premier fichier

Ouvrez votre projet avec l'agent et dites-lui ce que vous attendez, comme vous le feriez avec un collègue qui ne connaît pas l'application :

> Audite les requêtes de `orders_api.py`. PostgreSQL 16, environ 20 000 appels par jour. N'exécute rien sur la base.

Le moteur et sa version comptent, parce que les règles diffèrent de l'un à l'autre. Le nombre d'appels aide l'agent à distinguer une requête qui pèse vraiment d'un détail.

L'agent charge en principe le skill de lui-même dès que vous parlez de performance ou de sobriété SQL. S'il n'y pense pas, appelez-le par son nom : `/green-sql` dans Claude Code et Vibe, `$green-sql` dans Codex.

## Que faire de la réponse ?

Vous recevez une liste de problèmes, du plus lourd au plus léger, avec une correction pour chacun. Avant d'en appliquer une, prenez le temps de [lire le rapport](lire-un-rapport.md) : il indique les conditions dans lesquelles la nouvelle requête renvoie bien les mêmes lignes.

Si la réponse vous paraît trop générale, c'est souvent qu'il manquait du contexte. La page [Demander un audit](demander-un-audit.md) montre lequel. Vous pouvez aussi parcourir les [exemples SQL](exemples-sql.md), ou apprendre à [mesurer un gain](mesurer-un-gain.md).
