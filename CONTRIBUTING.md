# Contribuer à green-sql

🇬🇧 Issues and pull requests in English are welcome.

> **Double authentification (2FA) obligatoire.** L'INR la demande à tous les membres et collaborateurs de ses dépôts, et la recommande à toute personne qui contribue. Activez-la sur votre compte GitHub : [mode d'emploi](https://docs.github.com/fr/authentication/securing-your-account-with-two-factor-authentication-2fa/configuring-two-factor-authentication).

## Signaler une règle fausse ou dépassée

Ouvre une issue avec le modèle « Règle incorrecte ou faux positif ». Donne
l'identifiant de la règle, le moteur et sa version, et une requête qui montre
le problème. Une page de documentation officielle qui contredit la règle
suffit à la faire corriger.

## Proposer une règle

Ouvre une issue avec le modèle « Nouvelle règle ». Une règle entre dans le
skill si elle remplit quatre conditions :

1. Elle réduit une ressource mesurable : CPU, lectures, écritures, mémoire, réseau ou stockage.
2. Elle préserve le résultat métier, ou dit à quelle condition elle le préserve.
3. Elle cite une source vérifiable, avec son URL.
4. Elle classe son gain : mesuré, estimé avec hypothèses, ou non mesuré.

## Tester sur une vraie base

C'est l'aide la plus utile. Lance le skill sur ton code, compare ses constats
à ce que tu mesures, et rapporte le résultat dans une issue : moteur, version,
ce qui était juste, ce qui était faux. Retire toute donnée confidentielle.

## Envoyer une pull request

- Modifie la source dans `skills/green-sql/`, en français et en anglais (`en/`), avec le même identifiant de règle.
- Lance `bash scripts/sync-mirrors.sh` : il recopie la source vers `.vibe/` et `plugins/`.
- Lance `bash scripts/validate-structure.sh` : il doit afficher `ALL CHECKS PASSED`.
- Ajoute chaque nouvelle source à `docs/sources.md`, avec son URL et la date de consultation.
- Un identifiant de règle ne change pas. Si deux règles fusionnent, note-le dans `docs/sources.md`.

## Usage de l'IA

Tu as utilisé un outil d'IA pour préparer une issue, une pull request ou une analyse (audit, rapport, résultat de scan) ? Indique dans la description :

- l'outil et le modèle, avec sa version, par exemple « Claude Code, Claude Opus 5.6 » ou « Ollama, qwen3-coder 30B » ;
- son rôle : recherche, rédaction, code, traduction ou analyse ;
- ce que tu as relu ou testé toi-même.

Sans IA, écris « aucune ». Tu restes responsable du contenu que tu proposes. Cite l'outil dans la description, sans l'ajouter comme auteur ou coauteur des commits.

## Modifier le guide

Les pages vivent dans `site/guide/fr/` et `site/guide/en/`. Le site les publie à la fusion. `python3 scripts/publish-wiki.py --push` les recopie ensuite dans le wiki GitHub, si le dépôt en a un.

## Licence

Le projet est sous licence CeCILL v2.1. En contribuant, tu acceptes que ta
contribution soit distribuée sous cette licence.
