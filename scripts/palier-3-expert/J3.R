# ============================================================================
# Palier 3 · Expert — J3 — Créer un package R
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-3-expert/cours/J3-package.qmd
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

# ============================================================================
# 1. Cours — J3-package.qmd
# ============================================================================

# Diapositive : Le cycle de développement ------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# usethis::create_package("~/projets/episurv")
# usethis::use_mit_license()
# usethis::use_git()
#
# usethis::use_r("taux")            # crée R/taux.R
# devtools::load_all()              # Ctrl+Maj+L : charge le package en développement
# devtools::document()              # Ctrl+Maj+D : génère man/ et NAMESPACE
# usethis::use_testthat()
# usethis::use_test("taux")         # crée tests/testthat/test-taux.R
# devtools::test()                  # Ctrl+Maj+T
# devtools::check()                 # Ctrl+Maj+E : R CMD check complet

# Diapositive : Documenter avec roxygen2 -------------------------------------
# (extrait de code présenté sur la diapositive, non exécuté)
# #' Taux d'incidence avec intervalle de confiance exact
# #'
# #' @param cas Nombre de cas (entier positif).
# #' @param pt Personnes-temps ou population à risque.
# #' @param pour Multiplicateur (1e5 pour « pour 100 000 »).
# #' @param niveau Niveau de confiance.
# #' @return Un data frame avec `taux`, `ic_bas`, `ic_haut`.
# #' @examples
# #' taux_incidence(342, 1250000)
# #' @export
# taux_incidence <- function(cas, pt, pour = 1e5, niveau = 0.95) {
#   ...
# }

# Diapositive : Tester avec testthat -----------------------------------------
# (extrait de code présenté sur la diapositive, non exécuté)
# test_that("taux_incidence calcule correctement", {
#   r <- taux_incidence(100, 1e5)
#   expect_equal(r$taux, 100)
#   expect_true(r$ic_bas < r$taux && r$taux < r$ic_haut)
# })
#
# test_that("taux_incidence refuse une population nulle", {
#   expect_error(taux_incidence(1, 0), "strictement positif")
# })

# Diapositive : Couverture de tests ------------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# covr::package_coverage()
# covr::report()

# Diapositive : R CMD check --------------------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# devtools::check()

# Diapositive : Intégration continue -----------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# usethis::use_github_action("check-standard")
# usethis::use_github_action("test-coverage")

# Diapositive : Site de documentation ----------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# usethis::use_pkgdown_github_pages()

# Diapositive : Vignettes ----------------------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# usethis::use_vignette("introduction-episurv")

# Diapositive : Reproductibilité avec renv -----------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# renv::init()       # crée une bibliothèque propre au projet
# renv::snapshot()   # enregistre les versions dans renv.lock
# renv::restore()    # réinstalle exactement ces versions (sur un autre poste)

