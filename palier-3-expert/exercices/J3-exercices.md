# J3 — Exercices : créer un package

Le dossier [`projet/package-episurv/`](../projet/package-episurv/) contient la solution de référence. Essayez d'abord sans la regarder !

## Exercice 1 ★ — Squelette

1. Créez un package `episurv` avec `usethis::create_package()`.
2. Ajoutez une licence MIT, initialisez Git.
3. Complétez `DESCRIPTION` (titre, description, auteur).

## Exercice 2 ★★ — Première fonction documentée

1. Ajoutez `R/taux.R` contenant `taux_incidence(cas, pt, pour, niveau)` (IC exact de Poisson).
2. Documentez-la avec roxygen2 (`@param`, `@return`, `@examples`, `@export`).
3. Générez la documentation et consultez `?taux_incidence`.

## Exercice 3 ★★ — Tests

1. Créez `tests/testthat/test-taux.R`.
2. Testez : une valeur connue, l'ordre de l'IC, la vectorisation, les erreurs (population nulle, cas négatifs).
3. Lancez `devtools::test()`.

## Exercice 4 ★★ — Fonctions supplémentaires

Ajoutez, documentez et testez :
- `risque_relatif(a, b, c, d)` ;
- `taux_standardise(cas, pt, pop_ref)` (standardisation directe) ;
- `seuil_epidemique(historique, quantile = 0.9)`.

## Exercice 5 ★★★ — Qualité

1. Lancez `devtools::check()` jusqu'à obtenir 0 erreur, 0 avertissement, 0 note.
2. Mesurez la couverture avec `covr::package_coverage()`.
3. Ajoutez l'action GitHub `check-standard` et un `README.Rmd`.
4. Ajoutez une fonction qui utilise `dplyr` sans provoquer de note « no visible binding » (indice : `.data$` ou `utils::globalVariables()`).
