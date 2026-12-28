---
lang: fr
ref: start
order: 2
section: users
nav: "Bien démarrer"
title: "Installer green-sql dans Claude, Mistral Vibe ou Codex"
description: "Installez le skill d'écoconception SQL green-sql dans votre agent IA et lancez un premier audit de requête, sans connexion à votre base."
---

green-sql s'installe comme un skill dans Claude Code, l'application Claude, Mistral Vibe ou Codex. Demandez ensuite à votre agent d'auditer un fichier, en précisant le moteur SQL et sa version.

## 1. Installer

### Claude Code

```
/plugin install green-sql --marketplace Institut-du-Numerique-Responsable/green-sql
```

### Application Claude

1. Téléchargez [green-sql.zip](https://github.com/Institut-du-Numerique-Responsable/green-sql/releases/latest/download/green-sql.zip).
2. Ouvrez Paramètres, Fonctionnalités, Skills et importez l'archive. L'exécution de code doit être activée.

### Mistral Vibe et Codex

Clonez le dépôt :

```bash
git clone https://github.com/Institut-du-Numerique-Responsable/green-sql.git
cd green-sql
```

Copiez ensuite le skill dans le dossier de votre agent :

```bash
# Mistral Vibe
mkdir -p ~/.vibe/skills && cp -r skills/green-sql ~/.vibe/skills/

# Codex
mkdir -p ~/.agents/skills && cp -r skills/green-sql ~/.agents/skills/
```

Pour une mise à jour, supprimez d'abord l'ancien dossier `green-sql`. Vérifiez avant que vous n'y avez rien modifié.

## 2. Faire une première demande

Ouvrez votre projet avec l'agent et décrivez votre besoin :

> Audite les requêtes de `orders_api.py`. PostgreSQL 16, environ 20 000 appels par jour. N'exécute rien sur la base.

Votre agent charge le skill quand la demande porte sur la performance ou la sobriété SQL. Pour l'appeler vous-même, tapez `/green-sql` dans Claude Code et Vibe, ou `$green-sql` dans Codex.

## 3. Lire la réponse

L'agent trie les problèmes par impact et propose une correction pour chacun. La page [Lire un rapport](lire-un-rapport.md) explique les champs.

## Ensuite

- [Demander un audit](demander-un-audit.md) : les informations qui changent le résultat
- [Exemples SQL](exemples-sql.md)
- [Mesurer un gain](mesurer-un-gain.md)
