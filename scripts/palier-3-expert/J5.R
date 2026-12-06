# ============================================================================
# Palier 3 · Expert — J5 — Mise en production
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-3-expert/cours/J5-production.qmd
#   palier-3-expert/corriges/J5-corrige.R
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

# ============================================================================
# 1. Cours — J5-production.qmd
# ============================================================================

# Diapositive : Anatomie d'une application Shiny -----------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# library(shiny)
#
# ui <- fluidPage(
#   titlePanel("Surveillance de la grippe"),
#   sidebarLayout(
#     sidebarPanel(
#       selectInput("region", "Région", choices = c("Nord", "Sud", "Est", "Ouest", "Centre")),
#       sliderInput("seuil", "Seuil épidémique", min = 50, max = 400, value = 180)
#     ),
#     mainPanel(plotOutput("courbe"), tableOutput("resume"))
#   )
# )
#
# server <- function(input, output, session) {
#   donnees <- reactive({
#     grippe |> dplyr::filter(region == input$region)
#   })
#   output$courbe <- renderPlot({
#     ggplot(donnees(), aes(rang, incidence, colour = saison)) +
#       geom_line() + geom_hline(yintercept = input$seuil, linetype = "dashed")
#   })
#   output$resume <- renderTable({
#     donnees() |> dplyr::group_by(saison) |>
#       dplyr::summarise(semaines_epidemiques = sum(incidence > input$seuil))
#   })
# }
#
# shinyApp(ui, server)

# Diapositive : Mises en page modernes : bslib -------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# library(bslib)
# ui <- page_sidebar(
#   title = "Surveillance",
#   sidebar = sidebar(selectInput("region", "Région", regions)),
#   layout_columns(
#     value_box("Cas cette saison", textOutput("total")),
#     value_box("Semaine du pic", textOutput("pic"))
#   ),
#   card(card_header("Courbe"), plotOutput("courbe"))
# )

# Diapositive : Modules Shiny ------------------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# courbeUI <- function(id) {
#   ns <- NS(id)
#   tagList(selectInput(ns("region"), "Région", regions), plotOutput(ns("graphique")))
# }
# courbeServer <- function(id, donnees) {
#   moduleServer(id, function(input, output, session) {
#     output$graphique <- renderPlot({
#       tracer_courbe(donnees(), input$region)
#     })
#   })
# }
# # Dans l'application : courbeUI("gauche"), courbeUI("droite")

# Diapositive : Pipelines reproductibles avec targets ------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# # _targets.R
# library(targets)
# tar_option_set(packages = c("dplyr", "readr", "ggplot2"))
# source("R/fonctions.R")
#
# list(
#   tar_target(fichier, "donnees/surveillance_grippe.csv", format = "file"),
#   tar_target(brut, read_csv(fichier)),
#   tar_target(propre, nettoyer(brut)),
#   tar_target(modele, ajuster_modele(propre)),
#   tar_target(figure, tracer(propre, modele)),
#   tar_quarto(rapport, "rapport.qmd")
# )

# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# tar_make()         # ne recalcule que ce qui a changé
# tar_visnetwork()   # graphe des dépendances
# tar_read(modele)

# Diapositive : Gérer les erreurs et journaliser -----------------------------
lire_semaine <- function(chemin) {
  tryCatch(
    readr::read_csv(chemin, show_col_types = FALSE),
    error = function(e) {
      message(format(Sys.time()), " [ERREUR] lecture impossible : ", chemin)
      NULL
    },
    warning = function(w) {
      message(format(Sys.time()), " [AVERTISSEMENT] ", conditionMessage(w))
      suppressWarnings(readr::read_csv(chemin, show_col_types = FALSE))
    }
  )
}
is.null(lire_semaine("fichier_inexistant.csv"))


# ============================================================================
# 2. Corrigé des exercices — J5-corrige.R
# ============================================================================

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

