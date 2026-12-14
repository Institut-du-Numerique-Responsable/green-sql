# Règles mainframe applicatif — SQL embarqué COBOL, CICS, IMS, batch

Format : **ID — Titre. Environnement → Préconditions → Problème → Règle → Exemple/contre-exemple → GAIN (statut de preuve) → Test → Source**.
Ces règles concernent le **SQL embarqué COBOL** et les environnements **batch Db2, CICS, IMS**
avec Db2 for z/OS. Aucun conseil Oracle ne s'y applique. Compilation/exécution réelles
marquées « non testées » tant qu'aucun essai sur instance mainframe n'a eu lieu.

---

### COBOL-01 — Réduire les appels SQL par ligne avec des rowsets bornés
**Environnement** : COBOL + Db2 for z/OS (batch ou CICS).
**Règle** : si un SQL ensembliste équivalent ne suffit pas, envisager les FETCH multi-lignes et les INSERT à tableaux de variables hôtes. Dimensionner tableaux et mémoire selon le programme. **Ne pas recopier BULK COLLECT/FORALL d'Oracle.**
**GAIN** : réduction potentielle du nombre d'appels application/Db2 — ce ne sont pas nécessairement des allers-retours réseau en exécution locale. **Estimé avec hypothèses**.
**Test** : lots de 0, 1, taille−1, taille, taille+1 et plusieurs lots ; mesurer CPU, appels, mémoire.
**Source** : IBM, FETCH — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-fetch ; INSERT — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-insert

### COBOL-02 — Ne pas perdre le dernier rowset partiel
**Règle** : un FETCH multi-lignes peut retourner **SQLCODE +100 avec des lignes encore valides**. Lire le nombre effectivement retourné — notamment `SQLERRD(3)` dans la SQLCA COBOL — et traiter ces lignes avant de terminer. Erreurs et diagnostics de ligne demandent un traitement distinct ; ne pas réutiliser aveuglément tout le tableau.
**GAIN** : chaque ligne attendue traitée exactement une fois. **Non mesuré** (règle de correction).
**Test** : dernier lot incomplet, résultat vide, taille exacte multiple, erreur au milieu d'un lot.
**Source** : IBM, FETCH et SQLCA — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-fetch

### COBOL-03 — Aligner variables hôtes, indicateurs NULL et encodages
**Règle** : faire correspondre type, précision, longueur et représentation des variables COBOL aux colonnes ; prévoir un **indicateur** pour une sortie potentiellement NULL (y compris via LEFT JOIN ou agrégat). Tester l'indicateur avant d'exploiter la zone : une ancienne valeur peut y rester. Ne pas éliminer une conversion nécessaire au prix d'une corruption de données.
**GAIN** : intégrité des données. **Non mesuré** (règle de sûreté).
**Test** : NULL après valeur non nulle, troncature, décimaux extrêmes, données accentuées, conversions CCSID/EBCDIC/Unicode.
**Source** : IBM, host variables — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=v-host-variables ; cours LCC (NULL).

### COBOL-04 — Déclarer les curseurs selon leur usage réel
**Règle** : spécifier `FOR READ ONLY` / `FOR FETCH ONLY` quand le curseur n'est jamais utilisé pour UPDATE/DELETE positionné (peut permettre des traitements par blocs). Ne pas ajouter `WITH HOLD` ou un curseur scrollable sans besoin. Ne pas transformer un curseur modifiable en lecture seule sous prétexte d'optimisation.
**GAIN** : traitements par blocs quand permis. **Estimé avec hypothèses**.
**Test** : comportement à commit, ressources conservées, possibilité réelle de mise à jour, fermeture en erreur.
**Source** : IBM, improving applications that access distributed data (block fetch) — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=performance-improving-applications-that-access-distributed-data

### COBOL-05 — Respecter le gestionnaire de transaction
**Environnement** : CICS / IMS / batch Db2.
**Règle** : distinguer batch Db2 et applications gérées par CICS/IMS. Sous CICS, utiliser le mécanisme de synchronisation CICS selon le contrat transactionnel — **un `EXEC SQL COMMIT` n'est pas la solution générale**. Pour IMS, documenter son protocole séparément après vérification IBM. Ne pas prescrire COMMIT toutes les 1000 lignes.
**GAIN** : cohérence conforme au contrat. **Non mesuré**.
**Test** : cohérence entre Db2 et les autres ressources participantes, rollback, frontières d'unité de travail.
**Source** : IBM CICS, commit processing — https://www.ibm.com/docs/en/cics-ts/6.x?topic=applications-commit-processing

### COBOL-06 — Concevoir les batchs pour une reprise cohérente
**Règle** : définir des unités de travail métier, un checkpoint cohérent avec les écritures et un mécanisme de reprise sans perte ni doublon. Ne pas marquer un lot terminé avant que ses mises à jour soient durables. Les fichiers/messages hors transaction demandent un protocole de cohérence explicite. Mesurer le compromis durée des verrous / journalisation / mémoire / coût de redémarrage.
**GAIN** : reprise idempotente. **Non mesuré**.
**Test** : interruption avant/après validation, reprise du dernier lot, idempotence.
**Source** : IBM Db2 for z/OS — gestion des unités de travail et reprise batch.

### COBOL-07 — Traiter timeouts/deadlocks sans boucle de retry aveugle
**Règle** : interpréter SQLCODE/SQLSTATE, reason code et environnement d'attachement. Ne pas traiter -911 et -913 comme identiques, ni supposer la même étendue de rollback partout. Reprendre uniquement une unité dont l'état est connu, avec politique bornée et journalisation utile. Sous CICS, tenir compte du comportement DROLLBACK.
**GAIN** : pas de double mise à jour. **Non mesuré** (règle de sûreté).
**Test** : conflit injecté entre deux transactions, état des curseurs, absence de double mise à jour.
**Source** : IBM CICS TS, handling deadlocks in CICS environment — https://www.ibm.com/docs/en/cics-ts/5.5.0?topic=db2-handling-deadlocks-in-cics-environment

### COBOL-08 — Évaluer les utilitaires dans le coût total du traitement
**Règle** : pour gros chargements ou réorganisations, comparer l'approche SQL et les utilitaires adaptés au site (LOAD, REORG). Inclure fenêtre d'exploitation, disponibilité, journalisation, copie/restauration, index et statistiques. Ne pas convertir automatiquement un batch INSERT en LOAD, ni lancer REORG périodiquement sans preuve. Exécution uniquement dans un périmètre autorisé.
**GAIN** : coût total maîtrisé. **Non mesuré** par défaut.
**Test** : résultat métier, reprise, coût total, disponibilité.
**Source** : IBM, loading data by issuing INSERT statements vs LOAD — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-loading-data-by-issuing-insert-statements

### COBOL-09 — Mesurer la sobriété avec des métriques mainframe distinctes
**Règle** : comparer à charge identique : nombre d'appels SQL, CPU Db2 et CPU applicatif, **GETPAGE**, lectures physiques, temps d'attente, tris/workfiles, volume de journal, durée totale. Utiliser les données de monitoring existantes ; ne pas activer des traces coûteuses systématiquement.
**Distinctions obligatoires** : GETPAGE n'est pas une lecture disque ; elapsed time n'est pas CPU ; un transfert de CPU général vers zIIP n'est pas automatiquement une réduction d'énergie totale. Ne pas transformer MIPS/MSU, CPU ou I/O en kWh/CO₂ sans modèle validé.
**GAIN** : indicateur intermédiaire uniquement. **Non mesuré** par défaut ; gains classés mesuré/estimé/non mesuré.
**Test** : périmètre de mesure et instrumentation identiques, coût des traces déclaré.
**Source** : IBM CICS, Db2 accounting records — https://www.ibm.com/docs/en/cics-ts/6.x?topic=facility-data-types-in-db2-accounting-records ; IBM, accounting trace — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=traces-accounting-trace ; IBM, minimizing processing cost of Db2 traces — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=consumption-minimizing-processing-cost-db2-traces
