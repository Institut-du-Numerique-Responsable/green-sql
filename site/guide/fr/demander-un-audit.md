---
lang: fr
ref: ask
order: 3
section: users
nav: "Demander un audit"
title: "Comment demander un audit SQL à un agent IA"
description: "Moteur, fréquence, volumes, contraintes : ce qu'il faut dire à l'agent avant un audit SQL, avec sept demandes à adapter, de l'ORM au batch COBOL."
---

Pour obtenir un audit utile de green-sql, donnez à l'agent la requête et ce que le code ne dit pas : le moteur et sa version, le nombre d'exécutions, la taille des tables, les contraintes du schéma et ce qui ne doit pas changer dans le résultat. Sans ces informations, il doit supposer.

## Pourquoi ces informations comptent

Le moteur et sa version décident des règles à appliquer. Une bonne pratique sur Oracle peut ne pas exister sur PostgreSQL.

La fréquence et les volumes servent à classer les problèmes. Une requête lancée un million de fois par jour mérite plus d'attention qu'un traitement mensuel, et lire une table entière n'a rien de grave quand elle contient 200 lignes. Sur 200 millions, c'est une autre affaire.

Les contraintes, elles, permettent de prouver qu'une réécriture est sûre. Une clé unique, un `NOT NULL` ou une clé étrangère suffisent parfois à garantir que deux requêtes renvoient les mêmes lignes. Précisez aussi ce à quoi vous tenez, par exemple l'ordre des résultats ou le fait que le traitement s'annule en bloc en cas d'erreur.

Si vous ignorez l'un de ces points, dites-le : l'agent écrira l'hypothèse qu'il a retenue et vous pourrez la corriger. Pensez enfin à retirer les mots de passe et les données personnelles avant de coller une requête ou un plan.

## Des demandes à adapter

### Une requête lente

> Audite cette requête Oracle 19c. Elle tourne 50 000 fois par jour. Préserve les résultats et les transactions. N'exécute rien sur la base.

### Du code applicatif

> Ce service Python fait-il des requêtes N+1 sur PostgreSQL 16 ? Classe les problèmes par impact.

### Un plan d'exécution

> Voici la requête et son plan `EXPLAIN (ANALYZE, BUFFERS)`, relevé sur notre base de test. Où part le travail ?

### Un schéma

> Revois ces tables et ces index MySQL 8. La table `events` reçoit 2 millions de lignes par jour. Quels index coûtent sans servir, et comment le vérifier ?

### Du PL/SQL

> Ce package traite 300 000 lignes chaque nuit, ligne par ligne. Peut-on le remplacer par du SQL ensembliste sans changer le résultat ?

### Du SQL Server

> Cette procédure T-SQL cherche un code `varchar` avec un paramètre `nvarchar`. Quel effet sur l'index ?

### Un batch COBOL

> Revois ce programme COBOL batch Db2 12 for z/OS : appels SQL, commits, reprise.

## Et si l'agent a accès à la base ?

Le skill lui demande de ne rien modifier pendant un audit : pas d'`INSERT`, d'`UPDATE`, de `DELETE`, de DDL ni de `TRUNCATE`. S'il pense qu'un index manque, il le propose, et c'est à vous de le tester puis de le créer.

Gardez en tête qu'il s'agit de consignes, et qu'un modèle peut s'en écarter. La vraie protection vient des droits du compte : ouvrez la base en lecture seule, ou ne donnez pas d'accès du tout. L'agent peut très bien travailler à partir du code et des plans que vous lui fournissez.
