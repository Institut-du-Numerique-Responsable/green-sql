# Pourquoi écoconcevoir les bases de données, le SQL et le mainframe ?

[English version](../en/references/why-data-eco-design.md)

La couche données mérite une place dans une démarche d'écoconception : les
requêtes, les écritures et les copies mobilisent des ressources à chaque usage,
puis pendant la conservation et la maintenance des données. Une décision de
conception peut donc produire un coût récurrent pendant des années.

Cela ne signifie pas que la base domine l'empreinte de tous les services.
Il faut examiner son poids dans le service complet et préserver l'utilité,
l'exactitude, la disponibilité et la capacité de restauration attendues.

## 1. La répétition compte autant que le coût d'une requête

Un écran peut déclencher plusieurs requêtes, un traitement parcourir des millions
de lignes, et un batch recommencer chaque nuit. Une lecture, un tri ou un appel
superflu peut sembler négligeable isolément et devenir significatif à cette
échelle. Il faut regarder les traitements les plus coûteux au total, pas seulement
la requête dont le temps de réponse est le plus long.

**Exemple pédagogique, pas un résultat de benchmark :** si une correction économise
2 ms de CPU par exécution, sur un million d'exécutions comparables par jour, le
calcul donne 2 000 secondes de CPU cumulées évitées, soit 33 minutes et 20 secondes.
Ce n'est ni 33 minutes gagnées sur la durée du service, ni une quantité d'énergie.
La mesure doit confirmer le gain unitaire et la fréquence réelle.

Les leviers incluent les appels N+1, les extractions de colonnes inutilisées, les
tris non requis et les recalculs évitables. Réduire les octets transmis ne réduit
pas forcément le nombre de pages lues ; chaque levier demande sa propre métrique.

## 2. Une donnée coûte au-delà de son stockage initial

Selon l'architecture, une donnée est accompagnée d'index, de journaux, de répliques,
de sauvegardes, d'extractions et de copies de test. Sa modification peut entraîner
la maintenance de plusieurs structures. Sa présence peut aussi augmenter le
travail des sauvegardes, restaurations et traitements qui la parcourent.

La première question est donc : quelles données faut-il collecter, à quelle
précision, pour quelle finalité et pendant combien de temps ? Le RGESN 2024
prévoit notamment de définir les durées de conservation et de suivre les volumes
stockés. L'archivage et la suppression doivent respecter le besoin métier et les
obligations applicables. [Source : RGESN, critère 7.2](https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/).

Une réplique de secours ou un historique de facture n'est pas une duplication
inutile par nature. Il faut identifier sa fonction avant de la retirer. De même,
une purge ne réduit pas nécessairement les fichiers physiques immédiatement et
ne supprime pas les copies déjà présentes dans les sauvegardes.

## 3. Le schéma et le SQL déterminent une partie du travail physique

Le moteur décide comment chercher, joindre, agréger et modifier les données à
partir du SQL, des structures disponibles et de ses statistiques. L'équipe peut
réduire le travail demandé en choisissant une granularité utile, des prédicats
adaptés, des projections limitées et des accès ensemblistes lorsque le résultat
reste équivalent.

Il faut évaluer les compromis sur la charge complète :

| Décision | Bénéfice possible | Coût à intégrer |
|---|---|---|
| Ajouter un index ciblé | Moins de pages à consulter pour certains accès | Stockage, entretien en écriture et maintenance |
| Mettre en cache ou matérialiser | Éviter des calculs répétés | Mémoire/stockage, rafraîchissement et cohérence |
| Compresser | Réduire certains volumes stockés ou transférés | CPU de compression/décompression |
| Traiter par lots bornés | Réduire les appels et borner la mémoire | Latence, reprise et atomicité à préserver |
| Archiver les données froides | Réduire le jeu de données actif | Coût d'archivage, récupération et conservation restante |

Une requête plus rapide peut utiliser davantage de CPU total si elle est davantage
parallélisée. Un cache peut diminuer les lectures tout en augmentant la mémoire
réservée. La performance est un indicateur utile, mais elle ne suffit pas à
caractériser la sobriété.

## 4. Le mainframe fait partie de ce périmètre

Les mainframes sont notamment conçus pour soutenir de fortes charges
transactionnelles et traiter de gros volumes de données en batch, avec des
exigences de disponibilité et d'intégrité. **La volumétrie rend l'écoconception
particulièrement importante : un faible surcoût unitaire peut se répéter des
millions de fois.** Cette capacité de traitement n'annule pas le coût du travail
inutile ; elle permet aussi de le répéter à grande échelle. Le volume réel doit
être établi pour chaque application, sans supposer que tous les traitements sont
massifs.

[Référence : IBM, charges mainframe batch et transactionnelles](https://www.ibm.com/docs/en/zos-basic-skills?topic=today-mainframe-workloads-batch-online-transaction-processing).

La pertinence de l'écoconception ne dépend pas de l'âge du langage. Sur une
application COBOL utilisant Db2 for z/OS, il faut examiner la fréquence des appels
SQL, les pages parcourues, les fenêtres batch et les unités de travail. Un
traitement ancien peut être économe et stable ; une réécriture récente peut
ajouter des copies, des échanges et des recalculs.

Les [règles Db2](../08-mainframe/regles-db2-zos.md) et les
[règles COBOL/CICS](../08-mainframe/regles-cobol-cics.md) donnent notamment ces axes :

- Remplacer des appels ligne par ligne par un SQL ensembliste ou des rowsets
  bornés lorsque le contrat métier le permet. Un appel local COBOL/Db2 n'est pas
  nécessairement un aller-retour réseau.
- Éviter de relancer tout un batch après une erreur si une reprise cohérente et
  sans doublon est possible. Le coût des incidents et des retraitements compte.
- Examiner les plans et packages avec leur version et leur APPLCOMPAT, au lieu
  de transposer une recette Oracle ou PostgreSQL.
- Préserver l'atomicité et les mécanismes de synchronisation CICS. Un calcul
  financier incomplet n'est pas une optimisation acceptable.

Dans les mesures Db2, un GETPAGE est une demande de page au gestionnaire de
buffers, pas une lecture disque. Les temps CPU, les attentes et les I/O doivent
être distingués. [Source : IBM, données d'accounting Db2](https://www.ibm.com/docs/en/cics-ts/6.x?topic=facility-data-types-in-db2-accounting-records).

Une baisse de MIPS/MSU, de coût logiciel ou de CPU général n'est pas une mesure de
kWh. Un déplacement du travail vers zIIP ou un autre système doit rester dans le
périmètre étudié. Ni le maintien ni la migration d'un mainframe ne constituent,
à eux seuls, une preuve de réduction d'impact.

### Les volumes à examiner

La volumétrie ne se résume pas à la taille de la base. Il faut distinguer les
dimensions suivantes pour choisir la bonne amélioration :

| Dimension | Pourquoi elle compte | Indicateur à suivre |
|---|---|---|
| Transactions répétées | Un petit surcoût d'accès se répète à chaque opération métier | Nombre d'exécutions et CPU cumulé par traitement |
| Lignes et pages parcourues | Un résultat de quelques lignes peut nécessiter un parcours très large | Lignes examinées/retournées, GETPAGE et I/O physiques séparés |
| Appels COBOL/Db2 | Un appel par ligne peut multiplier les passages entre application et moteur | Nombre d'appels SQL, taille des rowsets et mémoire maximale |
| Écritures et copies | Index, journaux, réplication et sauvegardes peuvent amplifier le travail | Volumes écrits, journalisés, répliqués et sauvegardés |
| Pointes et concurrence | Une moyenne journalière masque les concentrations d'activité | Débit de pointe, temps de réponse, attentes et files d'exécution |
| Batchs et reprises | Un retraitement complet peut refaire un travail déjà accompli | Lignes retraitées, fréquence des relances et marge dans la fenêtre batch |

**Exemple hypothétique de répétition :** économiser 1 ms de CPU sur une opération
exécutée 20 millions de fois par jour représente 20 000 secondes, soit
5 heures, 33 minutes et 20 secondes de CPU cumulées par jour. Cela ne signifie
pas que le batch finit cinq heures plus tôt : plusieurs traitements peuvent
tourner simultanément et les attentes peuvent dominer la durée totale.

**Exemple hypothétique de traitement par lots :** pour transmettre 100 millions
de lignes à une application, un FETCH par ligne représente 100 millions d'appels
rapportant des données. Des rowsets pleins de 500 lignes ramènent ce nombre à
200 000, hors appels de contrôle, fin de curseur et erreurs. Cette réduction du
nombre d'appels ne divise pas le CPU ou les lectures disque par 500 : le moteur
doit toujours produire les lignes. Il faut aussi borner la mémoire et traiter
correctement le dernier lot. [Source sur le mécanisme : IBM, FETCH multi-lignes](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-fetch).

### La croissance peut changer le comportement du traitement

Une requête qui fonctionne correctement sur un petit jeu de données peut devenir
coûteuse lorsque les volumes augmentent. Un tri peut ne plus tenir en mémoire,
un jeu de données actif ne plus tenir dans les buffers et des accès concurrents
rencontrer davantage de contention. Les coûts ne croissent donc pas toujours
proportionnellement au nombre de lignes. Ces changements doivent être observés,
pas déduits d'un seuil universel.

Les fenêtres batch ajoutent une contrainte : produire les résultats avant
l'ouverture du service suivant ou une échéance métier. Réduire les scans et
recalculs inutiles peut rendre de la marge pour la croissance et les reprises.
Accélérer uniquement par parallélisation peut, au contraire, augmenter la
pression sur les ressources partagées. Il faut comparer le coût total et la
qualité de service, y compris pendant les pointes.

### La dette technique prend de l'ampleur avec les volumes

Une requête dans une boucle, un historique relu intégralement chaque nuit ou un
batch sans checkpoint peuvent rester tolérables à faible volume. Avec la
croissance, ces choix peuvent entretenir un coût quotidien important et rendre
chaque incident plus coûteux à reprendre. Le dimensionnement supplémentaire peut
masquer la cause sans la corriger.

La priorité est de repérer les traitements qui cumulent **fréquence élevée,
travail évitable et volumes croissants**, puis de tester une correction sur des
données représentatives des pointes et de la croissance prévue. Des données
réduites conviennent pour vérifier certains résultats fonctionnels, mais ne
démontrent pas le comportement à grande échelle. Il faut préserver les
transactions, la restauration et l'exhaustivité des résultats : supprimer une
partie du travail métier demandé n'est pas un gain d'écoconception.

## 5. La dette technique peut rendre le gaspillage récurrent

La dette technique désigne ici des compromis accumulés qui rendent les changements
plus coûteux ou risqués. Son âge ne suffit pas à la reconnaître. Un code ancien
bien testé n'est pas une dette ; une architecture nouvelle mal maîtrisée peut
l'être. Toute dette ne produit pas non plus une surconsommation mesurable.

La dette devient un enjeu d'écoconception lorsqu'elle entretient un travail
évitable ou empêche de le réduire en sécurité :

| Dette observée | Effet possible sur les ressources | Preuve à chercher | Remédiation progressive |
|---|---|---|---|
| Requête conçue pour un volume devenu beaucoup plus grand | Scans, tris ou appels trop nombreux | Coût cumulé, cardinalités, plans et volumes | Revoir l'accès sur une charge représentative |
| Index ou extractions conservés sans propriétaire identifié | Écritures, stockage et copies supplémentaires | Usages sur un cycle complet, contraintes et dépendances | Documenter l'utilité puis retirer seulement ce qui est confirmé inutile |
| Données conservées sans finalité ni échéance définies | Croissance du stockage et de certaines opérations | Inventaire des copies, taille et usages | Définir les règles de conservation et une purge/archivage contrôlé |
| Batch recalculant tout ou sans reprise fiable | Recalculs et relances après incident | Journal des exécutions, volumes retraités | Étudier l'incrémental et tester checkpoint, idempotence et rapprochement |
| Règles métier dupliquées, mal documentées | Calculs multiples et corrections divergentes | Traçage des traitements et comparaison des résultats | Clarifier les responsabilités avant de mutualiser |
| Tests et observabilité insuffisants | Surdimensionnement de précaution, corrections bloquées | Incidents, capacité réellement utilisée et absence de référence | Créer des tests ciblés et une mesure avant/après |

Ces mécanismes peuvent former un cercle : les données grossissent, les traitements
coûtent plus cher, la capacité augmente pour tenir les délais, puis l'absence de
tests rend la correction plus risquée. Ce scénario doit être vérifié sur le
système étudié ; il ne justifie pas une refonte générale par défaut.

Le remboursement de la dette a lui aussi un coût : développement, tests,
migrations, reconstruction d'index et éventuel double fonctionnement. Il faut
comparer cet effort et ces ressources aux économies récurrentes attendues sur
un horizon explicite. Une migration qui conserve les mêmes appels inutiles peut
déplacer le problème plutôt que le résoudre.

## 6. Passer d'un gain technique à un bénéfice environnemental démontré

La réduction de ressources peut diminuer le travail physique, libérer de la
capacité ou différer une extension. Mais un serveur peut conserver une
consommation de base importante après l'optimisation. Libérer de l'espace logique
ne retire pas immédiatement un équipement. Documenter les décisions de capacité
réellement prises, sans annoncer du matériel évité tant que ce n'est pas établi.

Pour une analyse carbone, la spécification SCI distingue énergie consommée,
intensité carbone de l'électricité et part des émissions de fabrication du
matériel, rapportées à une unité fonctionnelle. Cette approche exige un périmètre
et des hypothèses explicites ; elle ne se déduit pas d'un plan SQL.
[Source : Green Software Foundation, SCI v1.1.0](https://sci.greensoftware.foundation/).

L'écoconception ne se réduit pas au carbone : ressources matérielles et autres
impacts du cycle de vie doivent rester dans l'évaluation lorsque des données
fiables existent. green-sql ne remplace pas une analyse de cycle de vie.

Suivre à la fois le coût par service rendu et le total sur la période évite de
masquer l'effet rebond. **Exemple hypothétique :** 20 % de CPU en moins par
opération, mais deux fois plus d'opérations, donne 60 % de CPU total en plus à
conditions comparables. C'est un calcul de CPU, pas une estimation d'énergie.

## 7. Prioriser les améliorations et la dette

1. Définir le service utile : consultation d'un compte, commande validée, relevé
   produit, lot traité. Préserver résultats, qualité de service et restauration.
2. Identifier les principaux coûts cumulés : fréquence × coût unitaire pour
   une métrique additive telle que le CPU, puis coûts de stockage/maintenance.
   Ne pas additionner des pourcentages, latences et gigaoctets dans un faux score.
3. Rattacher chaque dette à un symptôme, un propriétaire, une preuve et un risque.
   Sans preuve de surconsommation, la présenter comme une hypothèse à vérifier.
4. Comparer les options selon bénéfice récurrent, effort, coût de transition,
   risque métier et possibilité de retour arrière. Une correction ciblée peut
   suffire ; une refonte n'est pas un préalable.
5. Vérifier les résultats sur données représentatives, y compris NULL, doublons,
   concurrence, dernier lot partiel et redémarrage après erreur.
6. Publier séparément gains **mesurés**, **estimés avec hypothèses** et **non
   mesurés**. Suivre ensuite le coût unitaire, le volume d'usage et le total.

Pour prioriser un backlog, consigner au minimum : traitement, fréquence, métrique
de référence, dette constatée, correction envisagée, preuve attendue, effort,
risque, responsable et date de réévaluation. La disponibilité, l'intégrité et les
obligations de conservation restent des contraintes, pas des variables à sacrifier.

## Utiliser ce guide avec green-sql

Lire ce guide pour expliquer les enjeux ou prioriser une dette. Pour auditer du
code, utiliser les références du moteur concerné et la
[checklist d'audit](../01-essentiel/checklist-audit.md). Ne pas charger cette
justification complète pour chaque petite correction SQL.

Sources externes consultées le 14 décembre 2026. Les exemples numériques et la
grille de dette sont des outils pédagogiques, pas des résultats mesurés sur le
dépôt ou une base de production.
