# Règles essentielles de l'écoconception SQL/SGBD — index par impact

Index des règles à examiner en premier, classées par impact (voir la grille d'impact de `SKILL.md`, section 3). Chaque ligne renvoie à la règle de référence : ouvrir le fichier indiqué pour le problème, l'exemple, le statut de preuve du gain et la source. Les numéros viennent d'une ancienne liste de 25 et restent stables ; l'ordre suit l'impact, pas la numérotation. Les règles sans numéro ont été ajoutées depuis.

**Portée** : les règles marquées `[Oracle]` ne valent que pour Oracle. Les autres sont des principes portables : vérifier la syntaxe et le comportement du moteur cible.

---

## TIER 1 — Impact Haut 🔥 (à examiner en priorité dans chaque audit)

Travail répété par ligne ou lecture inutile sur un chemin fréquent.

| N° | Règle | Référence |
|---|---|---|
| — | Supprimer les requêtes N+1 | GEN-1 (`02-requetes/regles-generiques.md`) |
| — | Pagination par clé plutôt qu'OFFSET profond | GEN-2 (`02-requetes/regles-generiques.md`) |
| — | Écrire par lots plutôt que ligne à ligne | GEN-6 (`02-requetes/regles-generiques.md`) |
| 1 | Projeter les colonnes utiles | SQL-5 (`02-requetes/regles-sql.md`) |
| 2 | Rendre les filtres sargables | RC-3 (`03-conception/regles-complexes.md`) |
| 5 | Index ciblés, décisions vérifiables | IDX-2 et IDX-3 (`03-conception/regles-index.md`) |
| 11 | [Oracle] `BULK COLLECT` + `FORALL` bornés en PL/SQL | PLSQL-1 (`04-plsql/regles-plsql.md`) |
| 12 | Frontière de transaction selon le contrat métier | GEN-7 (`02-requetes/regles-generiques.md`) |

## TIER 2 — Impact Moyen ⚡ (selon fréquence et volume)

| N° | Règle | Référence |
|---|---|---|
| 3 | Tester l'existence avec `EXISTS`, en comparant les plans | SQL-1 (`02-requetes/regles-sql.md`) |
| 4 | Schéma normalisé, sans détruire les instantanés métier | SCH-1 (`03-conception/regles-schema.md`) |
| 6 | `WITH` (CTE) pour factoriser, sans garantie de calcul unique | SQL-2 (`02-requetes/regles-sql.md`) |
| 7 | `UNION ALL` quand la multiplicité est acceptable | SQL-4 (`02-requetes/regles-sql.md`) |
| 8 | `GROUPING SETS` ciblé plutôt que `CUBE` systématique | SA-2 (`02-requetes/regles-sql-avance.md`) |
| 13 | [Oracle] Tables externes pour les lectures ponctuelles de fichiers | PA-5 (`06-avance/pratiques-avancees.md`) |
| 14 | [Oracle] `TRUNCATE` : opération DDL, autorisation requise | PA-12 (`06-avance/pratiques-avancees.md`) |
| 20 | [Oracle] INSERT multitable pour l'ETL | SQL-9 (`02-requetes/regles-sql.md`) |
| 22 | [Oracle] Partitionnement justifié par des mesures | SGBD-6 (`05-sgbd-oracle/regles-sgbd.md`) |
| 23 | Éviter les conversions implicites de type | GEN-8 (`02-requetes/regles-generiques.md`) |
| 24 | [Oracle] Statistiques à jour, collecte raisonnée | SGBD-4 (`05-sgbd-oracle/regles-sgbd.md`) |

## TIER 3 — Impact Bas ✅ (réglages à appliquer seulement sur mesure du problème)

| N° | Règle | Référence |
|---|---|---|
| 9, 25 | [Oracle] Tablespaces en `EXTENT MANAGEMENT LOCAL` + ASSM quand compatible | SGBD-1 (`05-sgbd-oracle/regles-sgbd.md`) |
| 10 | [Oracle] PCTFREE adapté à la croissance réelle | RC-4 (`03-conception/regles-complexes.md`) |
| 15 | Types de données au plus juste | SCH-3 (`03-conception/regles-schema.md`) |
| 16 | [Oracle] Tablespace read-only pour les archives, avec sauvegarde initiale | SGBD-8 (`05-sgbd-oracle/regles-sgbd.md`) |
| 17 | [Oracle] Resource Manager pour partager le CPU par groupe | PA-6 (`06-avance/pratiques-avancees.md`) |
| 18 | [Oracle] Shared Server pour de nombreuses connexions courtes | PA-7 (`06-avance/pratiques-avancees.md`) |
| 19 | [Oracle] Tables temporaires globales pour résultats intermédiaires | PA-8 (`06-avance/pratiques-avancees.md`) |
| 21 | [Oracle] `NOLOGGING` + chargement direct-path, scénario autorisé uniquement | SGBD-7 (`05-sgbd-oracle/regles-sgbd.md`) |

---

## Anti-patterns à bannir

| ❌ | ✅ | Référence |
|---|---|---|
| Une requête par ligne affichée (N+1) | une requête ensembliste ou un lot | GEN-1 |
| `OFFSET` profond pour paginer | reprise après la dernière clé | GEN-2 |
| `SELECT *` systématique | colonnes utiles uniquement | SQL-5 |
| `WHERE TO_CHAR(col,'YYYY') = '2026'` | intervalle semi-ouvert sur la colonne | RC-3 |
| `WHERE col LIKE '%x%'` sur gros volume | index plein texte/trigramme, ou besoin revu avec le métier | RC-3 |
| Sous-requête corrélée systématique | `EXISTS` ou jointure selon sémantique et plan | SQL-1, SQL-3 |
| COMMIT toutes les N lignes imposé | frontière de commit selon le contrat métier | GEN-7 |
| Curseur + DML ligne à ligne | SQL ensembliste, sinon `BULK COLLECT` borné + `FORALL` (Oracle) | PLSQL-1 |
| Index sur chaque colonne | index ciblé, décisions vérifiables | IDX-2 |
| `UNION` quand `UNION ALL` suffit | `UNION ALL` si la multiplicité le permet | SQL-4 |
| `CUBE` quand quelques groupements suffisent | `GROUPING SETS` ciblé | SA-2 |
| `DELETE FROM t` pour vider sans vérification | `TRUNCATE` uniquement après vérification FK/droits/autorisation | PA-12 |
| Schéma dénormalisé sans justification | normaliser la redondance accidentelle, préserver les instantanés métier | SCH-1 |
