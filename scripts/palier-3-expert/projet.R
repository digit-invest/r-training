# ============================================================================
# Palier 3 · Expert — Projet de synthèse
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-3-expert/projet/app/R/logique.R
#   palier-3-expert/projet/app/app.R
#   palier-3-expert/projet/package-episurv/R/detection.R
#   palier-3-expert/projet/package-episurv/R/risque.R
#   palier-3-expert/projet/package-episurv/R/seuil.R
#   palier-3-expert/projet/package-episurv/R/taux.R
#   palier-3-expert/projet/package-episurv/tests/testthat.R
#   palier-3-expert/projet/package-episurv/tests/testthat/test-detection.R
#   palier-3-expert/projet/package-episurv/tests/testthat/test-risque.R
#   palier-3-expert/projet/package-episurv/tests/testthat/test-seuil.R
#   palier-3-expert/projet/package-episurv/tests/testthat/test-taux.R
#
# Ces fichiers sont faits pour être utilisés séparément, à leur place dans le
# dépôt : ce récapitulatif sert à les lire d'un bloc, pas à être exécuté tel quel.
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

# ============================================================================
# Fichier palier-3-expert/projet/app/R/logique.R
# ============================================================================

# Logique métier de l'application de surveillance.
# Fonctions pures, sans dépendance à Shiny : elles se testent avec testthat.

preparer_grippe <- function(chemin) {
  d <- utils::read.csv(chemin)
  d$incidence <- d$cas / d$population * 1e5
  d$rang <- ifelse(d$semaine >= 40, d$semaine - 39, d$semaine + 13)
  d[order(d$saison, d$region, d$rang), ]
}

filtrer_region <- function(d, region) {
  stopifnot(region %in% d$region)
  d[d$region == region, ]
}

semaines_epidemiques <- function(d, seuil) {
  r <- stats::aggregate(list(semaines = d$incidence > seuil), by = list(saison = d$saison), FUN = sum)
  r
}

indicateurs_saison <- function(d, saison, seuil) {
  s <- d[d$saison == saison, ]
  if (nrow(s) == 0) return(list(total = 0, semaine_pic = NA, incidence_pic = NA, semaines_epi = 0))
  i <- which.max(s$incidence)
  list(total = sum(s$cas), semaine_pic = s$semaine[i],
       incidence_pic = round(s$incidence[i]), semaines_epi = sum(s$incidence > seuil))
}

tracer_incidence <- function(d, region, seuil, afficher_seuil = TRUE) {
  g <- ggplot2::ggplot(d[d$region == region, ],
                       ggplot2::aes(rang, incidence, colour = saison)) +
    ggplot2::geom_line(linewidth = 1) +
    ggplot2::scale_colour_viridis_d(end = 0.85) +
    ggplot2::labs(x = "Semaine de la saison (1 = semaine 40)",
                  y = "Cas pour 100 000 habitants", colour = "Saison",
                  title = paste("Syndromes grippaux, région", region)) +
    ggplot2::theme_minimal(base_size = 14)
  if (afficher_seuil) g <- g + ggplot2::geom_hline(yintercept = seuil, linetype = "dashed")
  g
}


# ============================================================================
# Fichier palier-3-expert/projet/app/app.R
# ============================================================================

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


# ============================================================================
# Fichier palier-3-expert/projet/package-episurv/R/detection.R
# ============================================================================

#' Detecter des exces de cas par un seuil de type Serfling
#'
#' Ajuste un modèle quasi-Poisson avec tendance linéaire et termes harmoniques
#' sur une période de référence, puis compare chaque observation à la borne
#' supérieure de prédiction. Une semaine au-dessus du seuil est une alerte.
#'
#' @param cas Vecteur des comptages, dans l'ordre chronologique et sans trou.
#' @param reference Vecteur logique de même longueur : `TRUE` pour les
#'   périodes servant à ajuster le modèle (idéalement sans épidémie).
#' @param periode Nombre de pas de temps par cycle saisonnier (52 en hebdomadaire).
#' @param niveau Niveau de la borne de prédiction (0,975 par défaut).
#' @param harmoniques Nombre de paires sinus / cosinus (1 ou 2 en général).
#' @return Un data frame avec `cas`, `attendu`, `seuil` et `alerte`.
#' @examples
#' set.seed(1)
#' t <- 1:208
#' y <- rpois(208, exp(2.5 + 0.5 * sin(2 * pi * t / 52)))
#' y[180:183] <- y[180:183] + 25
#' res <- detecter_exces(y, reference = t <= 156)
#' which(res$alerte)
#' @export
detecter_exces <- function(cas, reference, periode = 52, niveau = 0.975, harmoniques = 1) {
  if (!is.numeric(cas)) stop("`cas` doit etre numerique.", call. = FALSE)
  if (!is.logical(reference) || length(reference) != length(cas)) {
    stop("`reference` doit etre un vecteur logique de meme longueur que `cas`.", call. = FALSE)
  }
  if (sum(reference) < 2 * periode) {
    stop("La periode de reference doit couvrir au moins deux cycles saisonniers.", call. = FALSE)
  }
  donnees <- data.frame(cas = cas, t = seq_along(cas))
  for (k in seq_len(harmoniques)) {
    donnees[[paste0("sin", k)]] <- sin(2 * pi * k * donnees$t / periode)
    donnees[[paste0("cos", k)]] <- cos(2 * pi * k * donnees$t / periode)
  }
  termes <- c("t", paste0(rep(c("sin", "cos"), harmoniques), rep(seq_len(harmoniques), each = 2)))
  formule <- stats::reformulate(termes, response = "cas")
  modele <- stats::glm(formule, family = stats::quasipoisson(), data = donnees[reference, ])
  phi <- max(1, summary(modele)$dispersion)
  attendu <- stats::predict(modele, newdata = donnees, type = "response")
  seuil <- attendu + stats::qnorm(niveau) * sqrt(phi * attendu)
  data.frame(cas = cas, attendu = unname(attendu), seuil = unname(seuil),
             alerte = cas > seuil)
}


# ============================================================================
# Fichier palier-3-expert/projet/package-episurv/R/risque.R
# ============================================================================

#' Risque relatif et intervalle de confiance
#'
#' Calcule le risque relatif à partir d'un tableau 2 x 2 et son intervalle
#' de confiance par la méthode de Katz (log).
#'
#' @param a Exposés malades.
#' @param b Exposés non malades.
#' @param c Non exposés malades.
#' @param d Non exposés non malades.
#' @param niveau Niveau de confiance.
#' @return Un data frame avec `rr`, `ic_bas`, `ic_haut`.
#' @examples
#' risque_relatif(62, 11, 31, 136)
#' @export
risque_relatif <- function(a, b, c, d, niveau = 0.95) {
  if (any(c(a, b, c, d) < 0)) stop("Les effectifs doivent etre positifs.", call. = FALSE)
  if (a == 0 || c == 0) {
    warning("Aucun malade dans un groupe : RR non estimable.", call. = FALSE)
    return(data.frame(rr = NA_real_, ic_bas = NA_real_, ic_haut = NA_real_))
  }
  rr <- (a / (a + b)) / (c / (c + d))
  se <- sqrt(1 / a - 1 / (a + b) + 1 / c - 1 / (c + d))
  z <- stats::qnorm(1 - (1 - niveau) / 2)
  data.frame(rr = rr, ic_bas = exp(log(rr) - z * se), ic_haut = exp(log(rr) + z * se))
}


# ============================================================================
# Fichier palier-3-expert/projet/package-episurv/R/seuil.R
# ============================================================================

#' Seuil épidémique à partir de l'historique
#'
#' Seuil simple : quantile des incidences des saisons précédentes, ou
#' moyenne plus `k` écarts-types (méthode de type Serfling simplifiée).
#'
#' @param historique Vecteur numérique des incidences passées.
#' @param methode `"quantile"` ou `"moyenne_et"`.
#' @param quantile Quantile utilisé si `methode = "quantile"`.
#' @param k Nombre d'écarts-types si `methode = "moyenne_et"`.
#' @return Une valeur numérique.
#' @examples
#' seuil_epidemique(c(20, 35, 50, 80, 120, 60, 30))
#' seuil_epidemique(c(20, 35, 50, 80), methode = "moyenne_et", k = 2)
#' @export
seuil_epidemique <- function(historique, methode = c("quantile", "moyenne_et"),
                             quantile = 0.9, k = 1.96) {
  methode <- match.arg(methode)
  historique <- historique[!is.na(historique)]
  if (length(historique) < 3) stop("Il faut au moins 3 valeurs historiques.", call. = FALSE)
  switch(methode,
    quantile = unname(stats::quantile(historique, quantile)),
    moyenne_et = mean(historique) + k * stats::sd(historique)
  )
}

#' Détecter les semaines en alerte
#'
#' @param incidence Vecteur d'incidences hebdomadaires, dans l'ordre chronologique.
#' @param seuil Seuil épidémique.
#' @param k Nombre minimal de semaines consécutives au-dessus du seuil.
#' @return Un vecteur logique de même longueur que `incidence`.
#' @examples
#' alerte_consecutive(c(100, 190, 200, 210, 150), seuil = 180, k = 2)
#' @export
alerte_consecutive <- function(incidence, seuil, k = 2) {
  au_dessus <- !is.na(incidence) & incidence > seuil
  compteur <- integer(length(incidence))
  for (i in seq_along(incidence)) {
    compteur[i] <- if (au_dessus[i]) (if (i > 1) compteur[i - 1] else 0L) + 1L else 0L
  }
  compteur >= k
}


# ============================================================================
# Fichier palier-3-expert/projet/package-episurv/R/taux.R
# ============================================================================

#' Taux d'incidence avec intervalle de confiance exact
#'
#' Calcule un taux d'incidence et son intervalle de confiance exact
#' fondé sur la loi de Poisson. La fonction est vectorisée.
#'
#' @param cas Nombre de cas (entiers positifs ou nuls).
#' @param pt Personnes-temps ou population à risque (strictement positifs).
#' @param pour Multiplicateur, par exemple `1e5` pour « pour 100 000 ».
#' @param niveau Niveau de confiance, entre 0 et 1.
#' @return Un data frame avec les colonnes `cas`, `pt`, `taux`, `ic_bas`, `ic_haut`.
#' @examples
#' taux_incidence(342, 1250000)
#' taux_incidence(c(10, 20), c(5000, 8000), pour = 1000)
#' @export
taux_incidence <- function(cas, pt, pour = 1e5, niveau = 0.95) {
  verifier_comptages(cas, pt)
  if (!is.numeric(niveau) || niveau <= 0 || niveau >= 1) {
    stop("`niveau` doit etre compris entre 0 et 1.", call. = FALSE)
  }
  alpha <- 1 - niveau
  ic_bas <- ifelse(cas == 0, 0, stats::qchisq(alpha / 2, 2 * cas) / 2)
  ic_haut <- stats::qchisq(1 - alpha / 2, 2 * (cas + 1)) / 2
  data.frame(cas = cas, pt = pt, taux = cas / pt * pour,
             ic_bas = ic_bas / pt * pour, ic_haut = ic_haut / pt * pour)
}

#' Taux standardisé par la méthode directe
#'
#' @param cas Nombre de cas par strate d'âge.
#' @param pt Personnes-temps par strate.
#' @param pop_ref Population de référence par strate (effectifs ou poids).
#' @param pour Multiplicateur.
#' @return Un data frame avec le taux brut, le taux standardisé et l'IC
#'   approché (méthode de Fay et Feuer simplifiée par approximation normale).
#' @examples
#' taux_standardise(c(10, 40, 120), c(50000, 40000, 20000), c(0.5, 0.3, 0.2))
#' @export
taux_standardise <- function(cas, pt, pop_ref, pour = 1e5) {
  verifier_comptages(cas, pt)
  if (length(pop_ref) != length(cas)) stop("`pop_ref` doit avoir une valeur par strate.", call. = FALSE)
  w <- pop_ref / sum(pop_ref)
  ts <- sum(w * cas / pt)
  se <- sqrt(sum(w^2 * cas / pt^2))
  data.frame(taux_brut = sum(cas) / sum(pt) * pour,
             taux_standardise = ts * pour,
             ic_bas = max(0, ts - 1.96 * se) * pour,
             ic_haut = (ts + 1.96 * se) * pour)
}

verifier_comptages <- function(cas, pt) {
  if (!is.numeric(cas) || !is.numeric(pt)) stop("`cas` et `pt` doivent etre numeriques.", call. = FALSE)
  if (any(cas < 0, na.rm = TRUE)) stop("`cas` ne peut pas etre negatif.", call. = FALSE)
  if (any(pt <= 0, na.rm = TRUE)) stop("`pt` doit etre strictement positif.", call. = FALSE)
  invisible(TRUE)
}


# ============================================================================
# Fichier palier-3-expert/projet/package-episurv/tests/testthat.R
# ============================================================================

library(testthat)
library(episurv)
test_check("episurv")


# ============================================================================
# Fichier palier-3-expert/projet/package-episurv/tests/testthat/test-detection.R
# ============================================================================

test_that("detecter_exces repere une epidemie injectee", {
  set.seed(42)
  t <- 1:260
  y <- rpois(260, exp(2.5 + 0.5 * sin(2 * pi * t / 52)))
  y[220:223] <- y[220:223] + 40
  res <- detecter_exces(y, reference = t <= 208)
  expect_named(res, c("cas", "attendu", "seuil", "alerte"))
  expect_true(all(res$alerte[220:223]))
  expect_lt(mean(res$alerte[t <= 208]), 0.1)
})

test_that("detecter_exces verifie ses arguments", {
  expect_error(detecter_exces("a", TRUE), "numerique")
  expect_error(detecter_exces(1:10, rep(TRUE, 5)), "meme longueur")
  expect_error(detecter_exces(1:60, rep(TRUE, 60)), "deux cycles")
})


# ============================================================================
# Fichier palier-3-expert/projet/package-episurv/tests/testthat/test-risque.R
# ============================================================================

test_that("risque_relatif : valeur connue", {
  r <- risque_relatif(20, 80, 10, 90)
  expect_equal(r$rr, 2)
  expect_true(r$ic_bas < 2 && r$ic_haut > 2)
})

test_that("risque_relatif : RR = 1 sans association", {
  expect_equal(risque_relatif(10, 90, 10, 90)$rr, 1)
})

test_that("risque_relatif : cas limites", {
  expect_warning(r <- risque_relatif(0, 10, 5, 5), "non estimable")
  expect_true(is.na(r$rr))
  expect_error(risque_relatif(-1, 1, 1, 1), "positifs")
})


# ============================================================================
# Fichier palier-3-expert/projet/package-episurv/tests/testthat/test-seuil.R
# ============================================================================

test_that("seuil_epidemique : quantile et moyenne + k ET", {
  x <- 1:10
  expect_equal(seuil_epidemique(x, quantile = 0.5), 5.5)
  expect_equal(seuil_epidemique(x, methode = "moyenne_et", k = 0), 5.5)
  expect_error(seuil_epidemique(1:2), "au moins 3")
})

test_that("alerte_consecutive detecte les series", {
  x <- c(100, 190, 200, 210, 150, 185)
  expect_equal(alerte_consecutive(x, 180, 2), c(FALSE, FALSE, TRUE, TRUE, FALSE, FALSE))
  expect_equal(alerte_consecutive(c(NA, 200), 180, 1), c(FALSE, TRUE))
})


# ============================================================================
# Fichier palier-3-expert/projet/package-episurv/tests/testthat/test-taux.R
# ============================================================================

test_that("taux_incidence calcule le bon taux", {
  r <- taux_incidence(100, 1e5)
  expect_equal(r$taux, 100)
  expect_true(r$ic_bas < r$taux && r$taux < r$ic_haut)
})

test_that("taux_incidence concorde avec poisson.test", {
  r <- taux_incidence(37, 12000, pour = 1)
  ref <- poisson.test(37, 12000)$conf.int
  expect_equal(c(r$ic_bas, r$ic_haut), as.numeric(ref), tolerance = 1e-8)
})

test_that("taux_incidence est vectorisee et gere zero cas", {
  r <- taux_incidence(c(0, 5), c(1000, 1000), pour = 1000)
  expect_equal(nrow(r), 2)
  expect_equal(r$ic_bas[1], 0)
})

test_that("taux_incidence refuse les entrees invalides", {
  expect_error(taux_incidence(1, 0), "strictement positif")
  expect_error(taux_incidence(-1, 10), "negatif")
  expect_error(taux_incidence("a", 10), "numeriques")
  expect_error(taux_incidence(1, 10, niveau = 2), "niveau")
})

test_that("taux_standardise : population de reference identique = taux brut", {
  cas <- c(10, 20); pt <- c(1000, 1000)
  r <- taux_standardise(cas, pt, pop_ref = pt)
  expect_equal(r$taux_standardise, r$taux_brut)
  expect_error(taux_standardise(cas, pt, pop_ref = 1), "par strate")
})

