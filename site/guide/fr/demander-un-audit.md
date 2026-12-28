---
lang: fr
ref: ask
order: 3
section: users
nav: "Demander un audit"
title: "Demander un audit SQL à un agent IA"
description: "Les informations à donner et des demandes à copier pour auditer une requête, un schéma, du PL/SQL, du T-SQL ou un batch COBOL Db2."
---

Un bon audit SQL part de cinq informations : le moteur et sa version, la fréquence, les volumes, les contraintes et le résultat à préserver. Donnez-les à l'agent avec la requête.

## Ce qu'il faut dire

| Information | Pourquoi |
| ----------- | -------- |
| Moteur et version | Les règles changent d'un moteur à l'autre |
| Fréquence d'exécution | Une requête lancée un million de fois par jour passe devant un traitement mensuel |
| Volumes | Une lecture complète coûte peu sur 200 lignes, beaucoup sur 200 millions |
| Contraintes : clé unique, `NOT NULL`, clé étrangère | Elles prouvent qu'une correction rend les mêmes lignes |
| Résultat à préserver : ordre, atomicité | L'agent ne doit pas les changer |

S'il vous manque une information, dites-le. L'agent annonce alors son hypothèse.

Retirez les mots de passe et les données personnelles avant de coller une requête ou un plan.

## Demandes à copier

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

## Ce que l'agent ne fait pas

Pendant un audit, il n'exécute ni `INSERT`, ni `UPDATE`, ni `DELETE`, ni DDL, ni `TRUNCATE`. Il présente un nouvel index comme une proposition, que vous créez vous-même après l'avoir testé.

Ces limites sont des consignes données à l'agent. Pour une garantie, ouvrez la base avec un compte en lecture seule, ou ne lui donnez aucun accès.
