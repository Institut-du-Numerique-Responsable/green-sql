---
lang: fr
ref: measure
order: 7
section: users
nav: "Mesurer un gain"
title: "Mesurer le gain d'une optimisation SQL"
description: "Plans estimés et exécutés, requêtes les plus coûteuses et protocole avant/après sur PostgreSQL, MySQL, Oracle, SQL Server et Db2 for z/OS."
---

Un coût annoncé par l'optimiseur est une estimation. Pour connaître un gain, exécutez la requête et comptez le travail.

## 1. Trouver les requêtes qui comptent

Cherchez le coût cumulé, pas la requête la plus lente à l'unité. Ces commandes lisent des statistiques sans les modifier.

PostgreSQL 13 ou plus récent, avec l'extension `pg_stat_statements` :

```sql
SELECT calls, total_exec_time, rows, shared_blks_read, query
FROM pg_stat_statements
ORDER BY total_exec_time DESC
LIMIT 20;
```

MySQL 8 :

```sql
SELECT COUNT_STAR, SUM_TIMER_WAIT, DIGEST_TEXT
FROM performance_schema.events_statements_summary_by_digest
ORDER BY SUM_TIMER_WAIT DESC
LIMIT 20;
```

Oracle 12c ou plus récent :

```sql
SELECT sql_id, executions, buffer_gets, cpu_time
FROM v$sql
ORDER BY buffer_gets DESC
FETCH FIRST 20 ROWS ONLY;
```

Sur SQL Server, lisez le Query Store. Sur Db2 for z/OS, partez des données d'accounting. Notez la période couverte : ces compteurs repartent parfois de zéro.

## 2. Lire le plan

| Moteur | Estimer, sans exécuter | Mesurer, en exécutant |
| ------ | ---------------------- | --------------------- |
| PostgreSQL | `EXPLAIN` | `EXPLAIN (ANALYZE, BUFFERS)` |
| MySQL | `EXPLAIN FORMAT=JSON` | `EXPLAIN ANALYZE`, dès 8.0.18 |
| MariaDB | `EXPLAIN` | `ANALYZE` suivi de la requête |
| Oracle | `EXPLAIN PLAN` et `DBMS_XPLAN.DISPLAY` | `DBMS_XPLAN.DISPLAY_CURSOR`, si les statistiques d'exécution sont activées |
| SQL Server | Plan estimé | Plan réel, avec `SET STATISTICS IO ON` |
| Db2 for z/OS | `EXPLAIN` et `PLAN_TABLE` | Accounting : CPU, GETPAGE, attentes |

Les commandes de la troisième colonne **exécutent la requête**. Lancez-les sur une base de test. Pour un `INSERT`, `UPDATE` ou `DELETE`, ouvrez une transaction et annulez-la avec `ROLLBACK`.

## 3. Comparer avant et après

1. Gardez les mêmes données et les mêmes paramètres.
2. Vérifiez que les deux requêtes rendent les mêmes lignes, doublons compris.
3. Répétez la mesure et notez la dispersion.
4. Notez l'état du cache et la charge du serveur.
5. Multipliez par la fréquence d'exécution pour obtenir l'effet total.

## 4. Choisir la mesure

| Vous cherchez à réduire | Regardez |
| ----------------------- | -------- |
| La lecture de données | Lectures logiques et physiques, GETPAGE sur Db2 |
| Le calcul | Temps CPU |
| Le trafic | Octets envoyés au client, nombre de requêtes |
| Le stockage | Taille des tables, des index et des sauvegardes |

Le temps de réponse seul trompe : une requête parallèle peut répondre plus vite et consommer plus de CPU.

## Et le carbone ?

green-sql ne convertit pas des millisecondes, des octets ou des MSU en kWh ou en CO₂. Il faudrait un modèle documenté et une instrumentation. Donnez les ressources par service rendu et leur total.

La [méthode complète](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/measurement.md) (en anglais) couvre aussi la dette technique et le mainframe.
