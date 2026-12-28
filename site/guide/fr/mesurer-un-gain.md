---
lang: fr
ref: measure
order: 7
section: users
nav: "Mesurer un gain"
title: "Mesurer le gain réel d'une optimisation SQL"
description: "Trouvez les requêtes qui coûtent le plus, lisez leur plan et comparez avant et après sur PostgreSQL, MySQL, Oracle, SQL Server ou Db2 for z/OS."
---

Pour vérifier un gain annoncé par green-sql, il faut exécuter l'ancienne et la nouvelle requête sur une base de test et compter le travail fourni. Le coût affiché par l'optimiseur ne suffit pas : c'est une prévision, qui repose sur des statistiques parfois anciennes et se trompe d'autant plus que la requête est complexe.

## 1. Trouver les requêtes qui comptent

La requête la plus lente n'est pas forcément la plus coûteuse. Une requête de deux millisecondes appelée un million de fois occupe la base plus d'une demi-heure, et c'est elle qu'il faut regarder en premier. Les commandes suivantes classent donc les requêtes selon leur coût cumulé. Elles lisent des statistiques déjà collectées et ne modifient rien.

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

Sur SQL Server, ces informations se trouvent dans le Query Store ; sur Db2 for z/OS, dans les données d'accounting. Notez toujours la période couverte, car ces compteurs repartent parfois de zéro.

## 2. Lire le plan

Chaque moteur propose deux façons de voir un plan. L'une demande à l'optimiseur ce qu'il compte faire, l'autre exécute la requête et rapporte ce qui s'est passé.

| Moteur | Estimer, sans exécuter | Mesurer, en exécutant |
| ------ | ---------------------- | --------------------- |
| PostgreSQL | `EXPLAIN` | `EXPLAIN (ANALYZE, BUFFERS)` |
| MySQL | `EXPLAIN FORMAT=JSON` | `EXPLAIN ANALYZE`, dès 8.0.18 |
| MariaDB | `EXPLAIN` | `ANALYZE` suivi de la requête |
| Oracle | `EXPLAIN PLAN` et `DBMS_XPLAN.DISPLAY` | `DBMS_XPLAN.DISPLAY_CURSOR`, si les statistiques d'exécution sont activées |
| SQL Server | Plan estimé | Plan réel, avec `SET STATISTICS IO ON` |
| Db2 for z/OS | `EXPLAIN` et `PLAN_TABLE` | Accounting : CPU, GETPAGE, attentes |

Attention à la troisième colonne : ces commandes **exécutent vraiment la requête**. Réservez-les à une base de test. Pour un `INSERT`, un `UPDATE` ou un `DELETE`, ouvrez une transaction et terminez par `ROLLBACK`.

## 3. Comparer avant et après

1. Gardez les mêmes données et les mêmes paramètres pour les deux requêtes.
2. Vérifiez qu'elles renvoient les mêmes lignes, doublons compris.
3. Répétez la mesure plusieurs fois et notez l'écart entre les résultats.
4. Notez aussi l'état du cache et la charge du serveur, qui peuvent expliquer une différence à eux seuls.
5. Multipliez par le nombre d'exécutions pour connaître l'effet total.

## 4. Choisir ce que vous mesurez

| Vous cherchez à réduire | Regardez |
| ----------------------- | -------- |
| La lecture de données | Lectures logiques et physiques, GETPAGE sur Db2 |
| Le calcul | Temps CPU |
| Le trafic | Octets envoyés au client, nombre de requêtes |
| Le stockage | Taille des tables, des index et des sauvegardes |

Méfiez-vous du temps de réponse pris isolément. Une requête parallélisée peut répondre plus vite tout en consommant davantage de CPU.

## Et le carbone ?

green-sql ne convertit pas des millisecondes, des octets ou des MSU en kWh ou en CO₂. Il faudrait pour cela un modèle documenté et des instruments de mesure, que le skill n'a pas. Vous serez plus crédible en donnant les ressources consommées par service rendu, une commande enregistrée par exemple, et leur total sur une période.

La [méthode complète](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/measurement.md), en anglais, traite aussi de la dette technique et du mainframe.
