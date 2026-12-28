---
lang: fr
ref: rules
order: 6
section: users
nav: "Moteurs et règles"
title: "Règles SQL par moteur : Oracle, PostgreSQL, Db2…"
description: "Quelles règles lire pour Oracle, PostgreSQL, MySQL, SQLite, SQL Server ou Db2 for z/OS ? Les 118 règles de green-sql, leur emplacement et par où commencer."
---

green-sql réunit 118 règles pour Oracle, PostgreSQL, MySQL, MariaDB, SQLite, SQL Server et Db2 for z/OS. Une partie vaut pour tous les moteurs ; les autres sont propres à l'un d'eux. L'agent choisit celles qui correspondent à votre code, mais vous pouvez aussi les lire vous-même : chacune tient en quelques lignes.

| Domaine | Préfixes | Règles | Fichiers |
| ------- | -------- | ------ | -------- |
| Requêtes, tous moteurs | GEN, SQL, SA | 22 | [02-requetes](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/02-requetes) |
| Schéma, index, jointures | SCH, IDX, RC | 19 | [03-conception](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/03-conception) |
| Oracle et PL/SQL | PLSQL, PL-A, SGBD, OR, PA | 33 | [04-plsql](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/04-plsql), [05-sgbd-oracle](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/05-sgbd-oracle), [06-avance](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/06-avance) |
| PostgreSQL, MySQL, MariaDB, SQLite | OPEN | 9 | [07-open](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/07-open) |
| Db2 for z/OS, COBOL, CICS, IMS | MF, DB2, COBOL | 24 | [08-mainframe](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/08-mainframe) |
| SQL Server, Azure SQL | MSSQL | 11 | [09-sqlserver](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/09-sqlserver) |

Dans les deux premières familles, une règle marquée « (Oracle) » ne vaut que pour Oracle. S'il manque un numéro dans une série, c'est que la règle a été fusionnée avec une autre. Les textes existent en français et en anglais, sous les mêmes identifiants.

## Par où commencer

Inutile de tout lire. Selon ce que vous utilisez, ces règles traitent les problèmes les plus courants :

| Vous travaillez sur | Règles à lire d'abord |
| ------------------- | --------------------- |
| Une application avec un ORM | GEN-1 (N+1), GEN-2 (pagination), GEN-6 (écritures par lots) |
| PostgreSQL | OPEN-1 (plan exécuté), OPEN-2 (index partiels), OPEN-8 (requêtes les plus coûteuses) |
| MySQL ou MariaDB | OPEN-3 (plan et statistiques), OPEN-10 (clé primaire InnoDB) |
| SQLite | OPEN-11 (écritures dans une transaction) |
| Oracle | SGBD-5 (lire les plans), PLSQL-1 (traitement par lots), OR-7 (variables liées) |
| SQL Server | MSSQL-1 (plan réel), MSSQL-2 (Query Store), MSSQL-3 (conversions) |
| Db2 for z/OS | MF-2 (PLAN_TABLE), DB2-02 (prédicats), DB2-09 (statistiques et packages) |
| COBOL avec SQL embarqué | COBOL-01 (rowsets), COBOL-02 (dernier lot), COBOL-06 (reprise) |

L'[index des règles essentielles](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/skills/green-sql/01-essentiel/regles-essentielles.md) propose un autre point d'entrée, classé par impact.

## Ce que vous trouverez dans une règle

Une règle décrit d'abord le problème, puis ce qu'il faut faire et dans quelles conditions. Un exemple l'accompagne quand il aide à comprendre. Elle se termine par le gain attendu, avec son [statut de preuve](lire-un-rapport.md), et par la source sur laquelle elle s'appuie.

## Pourquoi donner son moteur

Un conseil juste sur un moteur peut être absurde sur un autre. `BULK COLLECT` n'existe pas dans Db2, et `NOLOCK` n'a pas de sens sur PostgreSQL. Pour éviter ces mélanges, l'agent lit seulement les fichiers de votre moteur. Encore faut-il qu'il le connaisse : indiquez-le avec sa version dans votre demande.

Si votre moteur ne figure pas dans le tableau, l'agent peut appliquer les règles générales. Il n'aura simplement rien de spécifique à vous proposer.

green-sql ne s'occupe ni du réseau, ni de l'hébergement, ni des conteneurs. Il n'a pas non plus vocation à commenter un SQL qui ne pose aucun problème de ressources.
