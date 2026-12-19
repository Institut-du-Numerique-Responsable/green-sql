# Sécurité

green-sql contient des règles en Markdown et trois scripts shell. Il n'exécute
rien sur une base de données : l'agent lit du code et propose des corrections.

## Signaler un problème

Signale en privé, par l'onglet **Security** du dépôt puis « Report a
vulnerability », tout ce qui pourrait nuire à un utilisateur :

- une règle qui pousse un agent à exécuter une commande destructrice (`DROP`, `TRUNCATE`, changement de journalisation) pendant un audit ;
- un texte du skill qui détourne les instructions de l'agent ;
- un défaut dans un script de `scripts/`.

Une règle simplement fausse ou dépassée relève d'une issue publique, avec le
modèle « Règle incorrecte ou faux positif ».

## Versions suivies

Seule la dernière version publiée reçoit des corrections.
