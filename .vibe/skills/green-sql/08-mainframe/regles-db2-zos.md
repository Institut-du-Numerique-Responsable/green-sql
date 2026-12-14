# Règles Db2 for z/OS — SQL et packages (complément à regles-mainframe-db2.md)

Format : **ID — Titre. Plateforme/version → Préconditions → Problème → Règle → Exemple/contre-exemple → GAIN (statut de preuve) → Métrique → Test → Source**.
Ces règles concernent **Db2 for z/OS** (versions/fonctions précisées) : ne pas les attribuer
à Db2 LUW ou Db2 for i, et ne jamais y transposer de conseil Oracle (`DBMS_STATS`,
`BULK COLLECT`/`FORALL`, ASSM). Aucun REBIND, BIND ou utilitaire pendant un simple audit.

---

### DB2-01 — Vérifier la compatibilité effective du SQL
**Plateforme** : Db2 for z/OS, niveau de fonctions et APPLCOMPAT du package ; SQL dynamique : CURRENT APPLICATION COMPATIBILITY.
**Règle** : ne pas déduire la disponibilité d'une syntaxe du seul numéro de version. Tester la syntaxe sur la cible ; ne jamais relever APPLCOMPAT automatiquement pour faire accepter une requête.
**GAIN** : évite les régressions de compatibilité. **Non mesuré** (règle de sûreté).
**Test** : même proposition examinée pour un package ancien et un niveau compatible ; diagnostic explicite si une fonction manque.
**Source** : IBM, APPLCOMPAT levels — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=zos-applcompat-levels

### DB2-02 — Optimiser les prédicats à partir du plan Db2
**Règle** : distinguer matching index, index screening, page range screening, stage 1 et stage 2. Stage 1 ne signifie pas automatiquement accès par index ; « indexable » ne signifie pas « index choisi ». Examiner types, expressions et conversions CCSID. Ne pas déduire un gain de l'ordre textuel des conditions WHERE.
**GAIN à observer** : GETPAGE, lignes examinées, CPU, puis I/O physiques séparément. **Non mesuré** par défaut.
**Test** : EXPLAIN et tables pertinentes (dont DSN_FILTER_TABLE quand disponible) ; vérifier les transformations de la version cible.
**Source** : IBM, predicate processing — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=efficiently-summary-predicate-processing

### DB2-03 — Bornes temporelles adaptées au type de colonne
**Règle** : pour une période, plage sur la colonne avec début inclus et fin exclue, en conservant exactement le besoin métier.
**Exemple** (colonne DATE) :
```sql
WHERE DATE_OPE >= DATE('2026-01-01')
  AND DATE_OPE <  DATE('2027-01-01')
```
Ne pas affirmer que `YEAR(colonne)` est toujours non indexable : réécritures de l'optimiseur et index sur expression peuvent changer le cas. Adapter explicitement pour TIMESTAMP et fuseaux horaires.
**GAIN** : pruning/index potentiel sur la plage. **Estimé avec hypothèses** ; mesurer le plan avant/après.
**Test** : bornes de période, NULL, précision temporelle.
**Source** : cours LCC (dates/heures) ; IBM SQL Reference.

### DB2-04 — Limiter le résultat avec `FETCH FIRST`, distinct de l'objectif d'accès
**Problème** : lire toutes les lignes pour n'en afficher que 20 côté client gaspille CPU, mémoire et réseau, coûteux sur mainframe.
**Règle** : `FETCH FIRST n ROWS ONLY` **limite le résultat** ; `OPTIMIZE FOR n ROWS` ne le limite **pas** : ce sont deux choses différentes, ainsi que l'instruction `FETCH` d'un curseur. Utiliser un `ORDER BY` déterministe (clé unique en dernier) si le choix des premières lignes compte. Pour parcourir des pages, préférer la reprise après la dernière clé (DB2-05). Ne pas masquer un défaut d'unicité (SQLCODE -811) par une limite arbitraire. Peu de lignes retournées ne signifie pas peu de pages parcourues. Ne pas déclarer LIMIT systématiquement incompatible avec z/OS : IBM documente des syntaxes alternatives, à vérifier sur la cible.
**GAIN** : volume transféré et tri côté serveur réduits, comportement attendu conforme. **Estimé avec hypothèses**.
**Test** : résultats avec/sans ex æquo ; lignes lues par l'application ; plan.
**Source** : IBM, fetching a limited number of rows — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=selection-fetching-limited-number-rows

### DB2-05 — Préférer la pagination par clé quand le parcours le permet
**Règle** : comparer OFFSET profond et reprise après la dernière clé (keyset pagination) : un `OFFSET` profond lit et écarte toutes les lignes sautées. `OFFSET` exige Db2 12 (niveau de fonctions 500 ou plus) et l'APPLCOMPAT correspondant (DB2-01). Pour une clé composée, reprendre toutes les composantes de l'ordre avec mêmes directions et règles NULL. Prévoir un index adapté **sans le créer automatiquement**. Aucune garantie de temps constant ni de stabilité sous modifications concurrentes : définir la politique si la clé change entre deux pages.
**GAIN** : évite les grands OFFSET profonds. **Estimé avec hypothèses**.
**Test** : pages profondes, ex æquo, insertions/suppressions concurrentes, absence de saut sur données figées.
**Source** : cours LCC (FETCH) — https://www.lacommunauteducobol.com/apprendre/sql/clause-sql-fetch ; GEN-2.

### DB2-06 — Concevoir les index pour les accès réels
**Règle** : examiner colonnes d'égalité, plages, tri, jointures, couverture et charge d'écriture. Ne pas imposer « colonne la plus discriminante d'abord ». Distinguer index cluster, DPSI et NPI ; comparer lecture et maintenance. Un changement de CLUSTER ne réorganise pas gratuitement les données existantes (REORG nécessaire). Vérifier restrictions INCLUDE/UNIQUE/partitionnement selon la version.
**GAIN** : accès adaptés à la charge réelle. **Non mesuré** ; aucune création d'index par règle mécanique.
**Test** : bénéfice sur charge représentative, coût INSERT/UPDATE/DELETE, espace, plan.
**Source** : IBM, clustering indexes — https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=gia-clustering-indexes ; REORG TABLESPACE — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=utilities-reorg-tablespace

### DB2-07 — Justifier CTE et tables temporaires par leur durée de réutilisation
**Règle** : une CTE exprime un résultat **dans une instruction** (une seule évaluation physique n'est pas garantie — vérifier le plan) ; une table temporaire (DGTT/CGTT) sert à plusieurs instructions mais coûte à remplir et relire. Ne pas transposer les GTT Oracle. Tenir compte des restrictions, de la disponibilité des index et du stockage de travail.
**GAIN** : choix adapté au besoin. **Non mesuré**.
**Test** : comportement à COMMIT, ROLLBACK, fermeture de curseur, fin de session ; ON COMMIT DELETE/PRESERVE ; nettoyage avec réutilisation de connexion.
**Source** : cours LCC (tables temporaires) — https://www.lacommunauteducobol.com/apprendre/sql/tables-temporaires-sql

### DB2-08 — Choisir le niveau d'isolation selon la cohérence requise
**Règle** : ne **jamais** ajouter `WITH UR` par défaut pour accélérer une requête : UR autorise des lectures non validées (dirty reads) et des incohérences. CS/RS/RR ont d'autres garanties. Évaluer CURRENTDATA et les options de concurrence avec le DBA.
**GAIN** : cohérence conforme au contrat métier. **Non mesuré**.
**Test** : scénarios à deux transactions ; lectures sales, données manquantes/doublées selon le scénario.
**Source** : IBM, choosing the isolation option — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=locks-choosing-isolation-option

### DB2-09 — Relier statistiques et cycle de vie des packages
**Règle** : `RUNSTATS` n'implique pas que tous les accès SQL **statiques** utilisent immédiatement les nouvelles statistiques : examiner les packages concernés, le REBIND éventuel et le prochain PREPARE du dynamique. Prévoir PLANMGMT/APCOMPARE/APREUSE quand adaptés. **Aucun REBIND global automatique pendant un audit.**
**GAIN** : plans à jour quand le cycle de vie l'autorise. **Non mesuré**.
**Test** : capturer les plans, comparer, prévoir le retour arrière.
**Source** : IBM, maintaining data organization and statistics — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=performance-maintaining-data-organization-statistics

### DB2-10 — Réduire les préparations répétées du SQL dynamique
**Problème** : en SQL **dynamique**, des littéraux différents produisent des textes SQL distincts : chaque texte est préparé à part et le cache d'instructions dynamiques ne les partage pas. Le SQL **statique** est optimisé au BIND et n'est pas concerné.
**Règle** : utiliser des marqueurs de paramètres (variables hôtes) avec des types cohérents et réutiliser les statements préparés quand le contexte le permet. Ne pas reconstruire le texte SQL avec les valeurs de chaque ligne. Ne pas promettre un seul PREPARE à vie : commits, invalidations et options influencent la réutilisation. Le degré de parallélisme et les options de BIND influencent aussi le plan. RELEASE(DEALLOCATE)/KEEPDYNAMIC sont des choix DBA avec compromis ressources/concurrence, pas des réglages universels.
**GAIN** : potentiellement moins de préparations répétées. **Non mesuré** par défaut.
**Test** : compter préparations, exécutions et CPU de préparation ; résultats conservés sur valeurs sélectives et non sélectives.
**Source** : IBM, keeping prepared statements after commit/rollback — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=idsp-methods-keeping-prepared-statements-after-point-commit-rollback ; IBM, RELEASE option — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=locks-choosing-release-option

