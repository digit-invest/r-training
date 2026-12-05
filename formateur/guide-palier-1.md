# Guide du formateur — Palier 1 : Initiation

**Public** : débutants complets. L'enjeu principal est la **confiance** : un participant qui repart en ayant peur de la console a échoué, même s'il connaît `dplyr`.

## Minutage détaillé

| Jour | Matin | Après-midi | Points de vigilance |
|---|---|---|---|
| J1 | Tour de table, pourquoi R (20 min) ; RStudio et projets (40 min) ; objets, types, vecteurs (1 h 15) | Fonctions, aide (45 min) ; exercices 1 à 6 (2 h) | Vérifier que **tout le monde** travaille dans le projet avant de commencer |
| J2 | Facteurs, listes, data frames (1 h 15) ; indexation, NA (45 min) | Packages, import, exploration (1 h) ; exercices (2 h) | Installer les packages pendant la pause de midi pour les retardataires |
| J3 | Le pipe, `filter`, `select`, `mutate` (1 h 30) ; `case_when` (30 min) | `group_by` + `summarise`, jointures (1 h) ; exercices (2 h) | Le pipe : dessiner au tableau les données qui « coulent » d'une étape à l'autre |
| J4 | Grammaire des graphiques (45 min) ; types de graphiques (1 h 15) | Facettes, thèmes, export (45 min) ; exercices (2 h 15) | Les participants adorent cette journée : en profiter pour revoir dplyr |
| J5 | Description, IC, logique des tests (1 h 30) ; choix des tests, gtsummary (1 h) | Projet (2 h 30) ; quiz et bilan (30 min) | Insister sur l'interprétation de la p-value |

## Messages clés à répéter

1. Un projet RStudio par analyse, jamais de `setwd()`.
2. Le script est la référence, pas la console ni l'environnement.
3. Lire le message d'erreur : il dit presque toujours ce qui ne va pas.
4. Décrire avant de tester ; présenter l'effet et son IC, pas seulement la p-value.

## Erreurs fréquentes et comment les débloquer

| Symptôme | Cause habituelle | Réponse |
|---|---|---|
| `could not find function "%>%"` ou `"filter"` | package non chargé | `library(dplyr)` en tête de script |
| `object 'patients' not found` | ligne d'import non exécutée | exécuter le script depuis le début (Ctrl + Alt + B) |
| `cannot open file 'donnees/...'` | hors du projet | ouvrir `r-training.Rproj` |
| Le `+` apparaît dans la console | parenthèse ou guillemet non fermé | Échap, puis corriger la ligne |
| `filter(sexe = "F")` | `=` au lieu de `==` | expliquer affectation vs comparaison |
| `ggplot(...) %>% geom_point()` | pipe au lieu de `+` | « dans ggplot, on ajoute des couches avec + » |
| Résultat `NA` pour une moyenne | valeurs manquantes | `na.rm = TRUE` |

## Variantes selon le public

- **Étudiants** : insister sur la reproductibilité et sur le projet ; proposer un exercice ★★★ supplémentaire en devoir.
- **Chercheurs** : relier chaque test à un exemple d'article ; montrer `gtsummary` dès le J3.
- **Professionnels (agences, hôpitaux)** : partir de leurs fichiers Excel ; montrer `read_excel()` et l'export vers Excel (`writexl`) dès le J2.
- **Formation à distance** : découper en 10 demi-journées de 3 h ; un assistant dédié au chat.

## Évaluation

- Quiz du J5 (seuil 14/20) + projet noté sur 20
- Évaluation avant / après : questions du palier 1 dans [evaluations-avant-apres.md](evaluations-avant-apres.md)
