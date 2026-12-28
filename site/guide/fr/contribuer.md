---
lang: fr
ref: contributing
order: 10
section: contributors
nav: "Contribuer"
title: "Contribuer à green-sql : essais, règles et corrections"
description: "Un essai sur une vraie base, une règle SQL à corriger, une page à traduire : comment aider green-sql et faire accepter votre pull request."
---

Vous pouvez contribuer à green-sql sans écrire de règle. Ce qui nous manque le plus, ce sont des essais sur de vraies bases : un audit confronté à vos mesures nous apprend davantage qu'une longue relecture. Vous pouvez aussi signaler une erreur, corriger ce guide ou proposer une règle avec sa source.

## Ce que vous pouvez apporter

Si vous avez essayé green-sql sur une vraie base, racontez-le dans une [issue](https://github.com/Institut-du-Numerique-Responsable/green-sql/issues/new/choose). Dites quel moteur et quelle version vous utilisez, ce que l'agent a vu juste et là où il s'est trompé. Pensez à retirer toute donnée confidentielle.

Pour une règle fausse ou dépassée, donnez son identifiant, votre moteur et une page de la documentation officielle qui montre l'erreur. Si vous avez une idée de nouvelle règle, [Écrire une règle](ecrire-une-regle.md) décrit ce que nous attendons.

Une coquille ou une explication confuse dans ce guide ? Corrigez la page dans `site/guide/` et ouvrez directement une pull request.

Seule exception, les failles de sécurité : n'ouvrez pas d'issue publique et suivez la [politique de sécurité](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/SECURITY.md).

## Préparer votre poste

Vous aurez besoin de `bash`, `python3`, `zip` et `unzip`. Créez un fork du dépôt sur GitHub, puis :

```bash
git clone https://github.com/VOTRE-COMPTE/green-sql.git
cd green-sql
git checkout -b ma-contribution
```

## Vérifier votre travail

```bash
bash scripts/validate-structure.sh
```

La dernière ligne doit être `ALL CHECKS PASSED`. Les mêmes contrôles tournent ensuite sur chaque pull request. Ils portent sur les fichiers et n'exécutent aucun SQL ; c'est donc à vous d'essayer vos exemples sur le moteur concerné.

## Ouvrir la pull request

Limitez-vous à un sujet, car une petite pull request se relit bien plus vite. Le projet existe en deux langues, donc un changement en français doit aussi être fait en anglais. Citez vos sources avec leur URL et remplissez la liste de vérifications proposée par le modèle.

## Modifier ou traduire ce guide

Les pages se trouvent dans `site/guide/fr/` et `site/guide/en/`. Le site les publie, et un mainteneur peut ensuite les recopier dans le wiki GitHub :

```bash
python3 scripts/publish-wiki.py          # contrôle les pages et liste les fichiers
python3 scripts/publish-wiki.py --push   # remplace le contenu du wiki
```

Une page et sa traduction partagent le même `ref` dans leur en-tête. Le script s'arrête s'il manque une traduction, si un lien est cassé ou si le nombre de règles annoncé n'est plus le bon.

Ne modifiez pas le wiki en ligne, même pour une faute de frappe : la copie suivante effacerait votre correction.

## Licence

green-sql est publié sous licence CeCILL v2.1. En contribuant, vous acceptez qu'elle s'applique à votre travail. Le [code de conduite](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/CODE_OF_CONDUCT.md) vaut pour tous les échanges autour du projet.
