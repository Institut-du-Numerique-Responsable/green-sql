---
lang: fr
ref: rules
order: 6
section: users
nav: "Moteurs et règles"
title: "Règles d'écoconception SQL par moteur"
description: "118 règles pour Oracle, PostgreSQL, MySQL, MariaDB, SQLite, SQL Server et Db2 for z/OS : ce que green-sql couvre et où lire chaque règle."
---

Le skill contient 118 règles, en français et en anglais, avec les mêmes identifiants.

| Domaine | Préfixes | Règles | Fichiers |
| ------- | -------- | ------ | -------- |
| Requêtes, tous moteurs | GEN, SQL, SA | 22 | [02-requetes](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/02-requetes) |
| Schéma, index, jointures | SCH, IDX, RC | 19 | [03-conception](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/03-conception) |
| Oracle et PL/SQL | PLSQL, PL-A, SGBD, OR, PA | 33 | [04-plsql](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/04-plsql), [05-sgbd-oracle](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/05-sgbd-oracle), [06-avance](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/06-avance) |
| PostgreSQL, MySQL, MariaDB, SQLite | OPEN | 9 | [07-open](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/07-open) |
| Db2 for z/OS, COBOL, CICS, IMS | MF, DB2, COBOL | 24 | [08-mainframe](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/08-mainframe) |
| SQL Server, Azure SQL | MSSQL | 11 | [09-sqlserver](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/09-sqlserver) |

Une règle marquée « (Oracle) » dans les deux premières familles ne vaut que pour Oracle. Un numéro absent d'une série correspond à une règle fusionnée avec une autre.

## Par où commencer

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

L'[index des règles essentielles](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/skills/green-sql/01-essentiel/regles-essentielles.md) les classe par impact.

## Ce que contient une règle

1. Le problème.
2. La règle et ses conditions.
3. Un exemple, quand il aide.
4. Le gain attendu et son statut de preuve.
5. La source.

## Pas de conseil d'un moteur à l'autre

L'agent lit les fichiers de votre moteur et laisse les autres. `BULK COLLECT` n'existe pas dans Db2, et `NOLOCK` n'a pas de sens sur PostgreSQL. Donnez votre moteur et sa version dans la demande.

## Hors périmètre

- Le SQL sans enjeu de ressources.
- Le réseau, l'hébergement et les conteneurs.
- Les moteurs absents du tableau. L'agent peut appliquer les règles générales, sans règle propre à ce moteur.
