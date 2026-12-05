# Tableau de bord de surveillance des syndromes grippaux (données simulées)
# Lancer depuis la racine du dépôt : shiny::runApp("palier-3-expert/projet/app")
library(shiny)
library(bslib)
library(ggplot2)

source("R/logique.R")
chemin <- if (file.exists("../../../donnees/surveillance_grippe.csv")) {
  "../../../donnees/surveillance_grippe.csv"
} else {
  here::here("donnees", "surveillance_grippe.csv")
}
grippe <- preparer_grippe(chemin)
regions <- sort(unique(grippe$region))
saisons <- sort(unique(grippe$saison), decreasing = TRUE)

# Module : courbe d'une région -------------------------------------------------
courbeUI <- function(id, selection) {
  ns <- NS(id)
  card(
    card_header(selectInput(ns("region"), NULL, regions, selected = selection)),
    plotOutput(ns("graphique"), height = 320)
  )
}
courbeServer <- function(id, seuil, afficher_seuil) {
  moduleServer(id, function(input, output, session) {
    output$graphique <- renderPlot(
      tracer_incidence(grippe, input$region, seuil(), afficher_seuil())
    )
  })
}

# Interface ------------------------------------------------------------------
ui <- page_sidebar(
  title = "Surveillance des syndromes grippaux",
  theme = bs_theme(bootswatch = "flatly"),
  sidebar = sidebar(
    selectInput("region", "Région", regions),
    selectInput("saison", "Saison", saisons),
    sliderInput("seuil", "Seuil épidémique (/100 000)", min = 50, max = 400, value = 180, step = 10),
    checkboxInput("afficher_seuil", "Afficher le seuil", TRUE),
    downloadButton("telecharger", "Télécharger les données")
  ),
  layout_columns(
    value_box("Cas de la saison", textOutput("total")),
    value_box("Semaine du pic", textOutput("pic")),
    value_box("Semaines épidémiques", textOutput("semaines_epi"))
  ),
  navset_card_tab(
    nav_panel("Courbe", plotOutput("courbe", height = 400)),
    nav_panel("Tableau", tableOutput("tableau")),
    nav_panel("Comparer deux régions",
              layout_columns(courbeUI("gauche", regions[1]), courbeUI("droite", regions[2])))
  ),
  p(em("Données simulées à des fins pédagogiques."))
)

# Serveur ----------------------------------------------------------------------
server <- function(input, output, session) {
  donnees <- reactive(filtrer_region(grippe, input$region))
  indic <- reactive(indicateurs_saison(donnees(), input$saison, input$seuil))

  output$total <- renderText(format(indic()$total, big.mark = " "))
  output$pic <- renderText(paste0("S", indic()$semaine_pic, " (", indic()$incidence_pic, ")"))
  output$semaines_epi <- renderText(indic()$semaines_epi)
  output$courbe <- renderPlot(
    tracer_incidence(grippe, input$region, input$seuil, input$afficher_seuil)
  )
  output$tableau <- renderTable(semaines_epidemiques(donnees(), input$seuil))
  output$telecharger <- downloadHandler(
    filename = function() paste0("grippe_", input$region, ".csv"),
    content = function(f) utils::write.csv(donnees(), f, row.names = FALSE)
  )

  courbeServer("gauche", reactive(input$seuil), reactive(input$afficher_seuil))
  courbeServer("droite", reactive(input$seuil), reactive(input$afficher_seuil))
}

shinyApp(ui, server)
