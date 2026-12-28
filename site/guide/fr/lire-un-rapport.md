---
lang: fr
ref: read
order: 4
section: users
nav: "Lire un rapport"
title: "Comprendre un rapport d'audit SQL et trier les corrections"
description: "Que valent les corrections proposées par l'agent ? Lisez l'impact, les préconditions et le statut du gain avant de modifier une requête SQL en production."
---

Un rapport green-sql présente les problèmes trouvés dans votre SQL, du plus coûteux au plus anodin. Pour chacun, l'agent explique ce qui ne va pas, propose une correction et dit pourquoi elle devrait renvoyer les mêmes lignes. C'est cette dernière partie qu'il faut lire de près avant de toucher au code.

## À quoi ressemble un constat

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

Les **préconditions** sont le point le plus important. Ici, la jointure ne perd aucune commande parce que `customer.id` est unique et que `customer_id` n'est jamais `NULL`. Regardez votre schéma : si l'une de ces conditions est fausse, la correction peut changer le résultat. La **vérification sémantique** reprend le même raisonnement et explique pourquoi les lignes, les doublons et les `NULL` restent identiques.

La **règle** porte un identifiant, `GEN-1` dans cet exemple. Il vous permet de retrouver le texte complet et sa source depuis la page [Moteurs et règles](moteurs-et-regles.md).

La ligne **compromis et risques** dit ce que la correction peut coûter ailleurs. Un index qui accélère une lecture ralentit, par exemple, chaque écriture sur la table.

## Comment l'agent classe les problèmes

```
impact = fréquence × volume × coût évitable par exécution
```

Le classement tient donc autant à l'usage qu'à la requête elle-même.

| Niveau | Exemples |
| ------ | -------- |
| Haut | N+1, boucle ligne à ligne, `COMMIT` par ligne, `OFFSET` profond sur un chemin fréquent |
| Moyen | Index redondant sur une table très écrite, données gardées sans limite |
| Bas | `PCTFREE`, tablespaces, types trop larges, sans mesure d'un problème |

Un niveau « Bas » n'indique pas une erreur du rapport. Il signale un réglage qui ne vaut la peine d'être touché que si une mesure montre un problème.

## Quelle confiance accorder au gain annoncé

Chaque gain porte un statut, à regarder avant le chiffre :

- **Mesuré** : quelqu'un a comparé l'avant et l'après dans les mêmes conditions.
- **Estimé avec hypothèses** : l'agent a fait un calcul. Il vaut ce que valent les hypothèses, qui doivent être écrites à côté.
- **Non mesuré** : le gain est plausible, et le rapport indique ce qu'il faudrait relever pour le confirmer.

Comme l'agent n'a normalement pas accès à votre base, vous verrez surtout les deux derniers.

## Par quoi commencer

Prenez les constats « Haut » et vérifiez d'abord la fréquence et le volume que l'agent a retenus. S'il a supposé 20 000 appels par jour là où vous en avez cinquante, le problème descend dans la liste.

Contrôlez ensuite les préconditions dans le schéma, puis essayez la correction sur une base de test. Assurez-vous que les lignes sont les mêmes avant de regarder si la base travaille moins ; la page [Mesurer un gain](mesurer-un-gain.md) explique comment.

## Un rapport sans constat

Une requête peut être déjà efficace, et l'agent a pour consigne de le dire au lieu de chercher un reproche à lui faire. Lisez quand même la fin du rapport, où il liste ce qu'il n'a pas pu vérifier.
