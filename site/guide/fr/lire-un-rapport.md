---
lang: fr
ref: read
order: 4
section: users
nav: "Lire un rapport"
title: "Lire un rapport d'audit SQL green-sql"
description: "Comprenez l'impact, la règle, la vérification sémantique et le statut de preuve de chaque constat, puis choisissez quoi corriger."
---

Un rapport green-sql classe les problèmes SQL par impact. Chaque constat donne la règle, les préconditions, une correction qui préserve le résultat et le statut de preuve du gain.

## Un constat, ligne par ligne

```
### [Haut] orders_api.py:42 : requête N+1 sur customer
- Problème : une requête customer par commande ouverte (~500 par appel, ~20 000 appels/jour).
- SGBD / préconditions : PostgreSQL 16 ; customer.id clé primaire ; orders.customer_id NOT NULL.
- Règle : GEN-1, supprimer les requêtes N+1.
- Correction :
  SELECT o.id, c.name FROM orders o JOIN customer c ON c.id = o.customer_id WHERE o.status = 'open';
- Vérification sémantique : jointure sur clé unique et FK NOT NULL, donc mêmes lignes.
- Gain : ~10 M requêtes/jour évitées, estimé avec hypothèses ; mesurer avec pg_stat_statements.
- Compromis / risques : aucun index ajouté ; vérifier le plan de la jointure.
```

| Champ | Ce que vous en faites |
| ----- | --------------------- |
| Préconditions | Vérifiez-les dans votre schéma. Si l'une est fausse, la correction peut changer le résultat |
| Règle | Cherchez son identifiant dans les [règles](moteurs-et-regles.md) pour lire le détail et la source |
| Vérification sémantique | La raison pour laquelle les lignes, les doublons et les `NULL` restent les mêmes |
| Gain | Regardez son statut de preuve avant son chiffre |
| Compromis / risques | Ce que la correction peut coûter : un index ralentit les écritures, par exemple |

## L'impact

```
impact = fréquence × volume × coût évitable par exécution
```

| Niveau | Exemples |
| ------ | -------- |
| Haut | N+1, boucle ligne à ligne, `COMMIT` par ligne, `OFFSET` profond sur un chemin fréquent |
| Moyen | Index redondant sur une table très écrite, données gardées sans limite |
| Bas | `PCTFREE`, tablespaces, types trop larges, sans mesure d'un problème |

## Le statut de preuve

| Statut | Sens |
| ------ | ---- |
| Mesuré | Quelqu'un a comparé avant et après, dans les mêmes conditions |
| Estimé avec hypothèses | Un calcul, qui vaut ce que valent les hypothèses citées |
| Non mesuré | Un gain possible, avec la mesure à faire |

L'agent n'a pas accès à votre base par défaut. Attendez-vous à des gains estimés ou non mesurés.

## Choisir quoi corriger

1. Commencez par les constats « Haut ».
2. Vérifiez la fréquence et le volume que l'agent a supposés.
3. Contrôlez les préconditions dans le schéma.
4. Testez la correction sur une base de test : mêmes lignes, puis moins de travail.
5. Gardez les réglages « Bas » pour un problème que vous avez mesuré.

## Quand le rapport ne contient aucun constat

L'agent doit vous dire qu'une requête est déjà efficace. Lisez la fin du rapport : il y liste ce qu'il n'a pas vérifié.
