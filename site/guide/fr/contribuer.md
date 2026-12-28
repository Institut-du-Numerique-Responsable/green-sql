---
lang: fr
ref: contributing
order: 10
section: contributors
nav: "Contribuer"
title: "Contribuer à green-sql, le skill d'écoconception SQL"
description: "Signaler une règle SQL fausse, rapporter un essai sur une vraie base, corriger le guide ou traduire : par où commencer."
---

Vous pouvez aider green-sql en racontant un essai sur une vraie base, en signalant une règle fausse ou en proposant une règle sourcée. Cette page va du premier clone à la pull request.

## Choisir une contribution

| Vous avez | Faites |
| --------- | ------ |
| Testé green-sql sur une vraie base | Racontez dans une [issue](https://github.com/Institut-du-Numerique-Responsable/green-sql/issues/new/choose) : moteur, version, ce qui était juste, ce qui était faux |
| Trouvé une règle fausse ou dépassée | Donnez son identifiant, votre moteur et une page de la documentation officielle |
| Une idée de règle | Lisez [Écrire une règle](ecrire-une-regle.md) |
| Une erreur dans ce guide | Corrigez la page dans `site/guide/` et ouvrez une PR |
| Une faille de sécurité | Suivez la [politique de sécurité](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/SECURITY.md), sans issue publique |

Un audit comparé à vos mesures reste l'aide la plus utile. Retirez toute donnée confidentielle.

## Préparer votre poste

Il vous faut `bash`, `python3`, `zip` et `unzip`. Forkez le dépôt, puis :

```bash
git clone https://github.com/VOTRE-COMPTE/green-sql.git
cd green-sql
git checkout -b ma-contribution
```

## Vérifier

```bash
bash scripts/validate-structure.sh
```

La commande doit finir par `ALL CHECKS PASSED`. La CI la lance sur chaque PR. Elle n'exécute aucun SQL : essayez vous-même vos exemples sur le moteur concerné.

## Ouvrir la pull request

1. Traitez un seul sujet par PR.
2. Modifiez le français et l'anglais.
3. Citez vos sources avec leur URL.
4. Remplissez la liste de vérifications du modèle de PR.

## Modifier ou traduire ce guide

Les pages vivent dans `site/guide/fr/` et `site/guide/en/`. Le site les publie, et un mainteneur peut les recopier dans le wiki GitHub :

```bash
python3 scripts/publish-wiki.py          # contrôle les pages et liste les fichiers
python3 scripts/publish-wiki.py --push   # remplace le contenu du wiki
```

Chaque page existe dans les deux langues, avec le même `ref` dans l'en-tête. Le script refuse une traduction manquante, un lien cassé ou un nombre de règles périmé.

N'éditez pas le wiki en ligne : la copie suivante écrase ces changements.

## Licence

Le projet suit la licence CeCILL v2.1. En contribuant, vous acceptez qu'elle s'applique à votre travail. Lisez aussi le [code de conduite](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/CODE_OF_CONDUCT.md).
