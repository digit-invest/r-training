# J5 — Corrigé : mise en production
# Palier 3 · Expert
# L'application complète est dans projet/app/. Ici : logique métier testable
# et test du serveur avec shiny::testServer().
library(shiny)
library(testthat)

# Exercice 4 : la logique est dans des fonctions pures, testables ------------
source(here::here("palier-3-expert", "projet", "app", "R", "logique.R"))

grippe <- preparer_grippe(here::here("donnees", "surveillance_grippe.csv"))

test_that("semaines_epidemiques compte correctement", {
  d <- data.frame(saison = c("A", "A", "B"), incidence = c(100, 200, 300))
  r <- semaines_epidemiques(d, seuil = 150)
  expect_equal(r$semaines[r$saison == "A"], 1)
  expect_equal(r$semaines[r$saison == "B"], 1)
})

test_that("filtrer_region ne garde qu'une région", {
  r <- filtrer_region(grippe, "Sud")
  expect_true(all(r$region == "Sud"))
  expect_gt(nrow(r), 0)
})

# Test du serveur ------------------------------------------------------------
serveur_minimal <- function(input, output, session) {
  donnees <- reactive(filtrer_region(grippe, input$region))
  output$total <- renderText(sum(donnees()$cas))
}
testServer(serveur_minimal, {
  session$setInputs(region = "Nord")
  expect_true(all(donnees()$region == "Nord"))
  total_nord <- sum(donnees()$cas)
  session$setInputs(region = "Centre")
  expect_true(all(donnees()$region == "Centre"))
  expect_false(sum(donnees()$cas) == total_nord)
})

# Exercice 5 : _targets.R (à placer à la racine d'un projet) -----------------
contenu_targets <- '
library(targets)
library(tarchetypes)
tar_option_set(packages = c("dplyr", "readr", "mgcv", "ggplot2"))
source("R/logique.R")

list(
  tar_target(fichier, "donnees/surveillance_grippe.csv", format = "file"),
  tar_target(grippe, preparer_grippe(fichier)),
  tar_target(modele, mgcv::gam(cas ~ region + s(rang, by = factor(region)) +
                                 offset(log(population)),
                               family = mgcv::nb(), data = grippe)),
  tar_target(figure, tracer_incidence(grippe, "Nord", seuil = 180)),
  tar_quarto(bulletin, "palier-2-intermediaire/cours/exemple-rapport.qmd")
)
'
cat(contenu_targets)
