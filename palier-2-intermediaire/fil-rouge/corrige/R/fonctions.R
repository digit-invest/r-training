# Fil rouge du palier 2 — fonctions du bulletin de surveillance (corrigé)

# J1 ------------------------------------------------------------------------
preparer_grippe <- function(chemin_grippe, chemin_regions) {
  grippe <- readr::read_csv(chemin_grippe, show_col_types = FALSE)
  regions <- readr::read_csv(chemin_regions, show_col_types = FALSE)
  d <- grippe |>
    dplyr::select(-population) |>
    dplyr::left_join(regions, by = "region") |>
    dplyr::mutate(
      incidence = cas / population * 1e5,
      date = as.Date(sprintf("%d-W%02d-1", annee, semaine), "%Y-W%W-%u"),
      rang = ifelse(semaine >= 40, semaine - 39, semaine + 13)
    ) |>
    dplyr::arrange(region, saison, rang)
  stopifnot(
    !anyDuplicated(d[, c("region", "saison", "semaine")]),
    all(d$cas >= 0),
    !anyNA(d$population)
  )
  d
}

# J2 ------------------------------------------------------------------------
incidence_ic <- function(cas, population, pour = 1e5) {
  ic <- stats::poisson.test(cas, population)$conf.int * pour
  c(incidence = cas / population * pour, ic_bas = ic[1], ic_haut = ic[2])
}

indicateurs_semaine <- function(donnees, region, saison, semaine, seuil = 180) {
  s <- donnees[donnees$region == region & donnees$saison == saison, ]
  i <- which(s$semaine == semaine)
  if (length(i) != 1) stop("Semaine ", semaine, " absente pour ", region, " ", saison)
  inc <- incidence_ic(s$cas[i], s$population[i])
  variation <- if (i > 1) 100 * (s$cas[i] - s$cas[i - 1]) / s$cas[i - 1] else NA_real_
  data.frame(region = region, semaine = semaine, cas = s$cas[i],
             incidence = inc[["incidence"]], ic_bas = inc[["ic_bas"]], ic_haut = inc[["ic_haut"]],
             variation_pct = variation,
             statut = ifelse(inc[["incidence"]] > seuil, "épidémique", "sous le seuil"))
}

tableau_regions <- function(donnees, saison, semaine, seuil = 180) {
  regions <- sort(unique(donnees$region))
  purrr::map(regions, \(r) indicateurs_semaine(donnees, r, saison, semaine, seuil)) |>
    purrr::list_rbind() |>
    dplyr::arrange(dplyr::desc(incidence))
}

# J3 ------------------------------------------------------------------------
comparer_saisons <- function(donnees, region, saison) {
  d <- donnees[donnees$region == region, ]
  d$saison_etudiee <- as.integer(d$saison == saison)
  m <- stats::glm(cas ~ saison_etudiee + stats::poly(rang, 4) + offset(log(population)),
                  family = stats::quasipoisson(), data = d)
  est <- stats::coef(summary(m))["saison_etudiee", ]
  data.frame(rapport_taux = exp(est[["Estimate"]]),
             ic_bas = exp(est[["Estimate"]] - 1.96 * est[["Std. Error"]]),
             ic_haut = exp(est[["Estimate"]] + 1.96 * est[["Std. Error"]]))
}

# J4 ------------------------------------------------------------------------
resume_saison <- function(donnees, region, saison, seuil = 180) {
  s <- donnees[donnees$region == region & donnees$saison == saison, ]
  au_dessus <- s$incidence > seuil
  debut <- which(au_dessus & c(au_dessus[-1], FALSE))[1]
  list(
    taux_attaque = sum(s$cas) / s$population[1] * 1e5,
    semaine_pic = s$semaine[which.max(s$incidence)],
    incidence_pic = max(s$incidence),
    semaines_epidemiques = sum(au_dessus),
    debut_epidemie = if (is.na(debut)) NA else s$date[debut]
  )
}

courbe_saison <- function(donnees, region, saison, seuil = 180) {
  d <- donnees[donnees$region == region, ]
  d$courante <- d$saison == saison
  ggplot2::ggplot(d, ggplot2::aes(rang, incidence, group = saison, colour = courante)) +
    ggplot2::geom_line(linewidth = 1) +
    ggplot2::geom_hline(yintercept = seuil, linetype = "dashed") +
    ggplot2::scale_colour_manual(values = c(`TRUE` = "firebrick", `FALSE` = "grey70"),
                                 labels = c(`TRUE` = saison, `FALSE` = "Saisons précédentes"),
                                 name = NULL) +
    ggplot2::labs(x = "Semaine de la saison (1 = semaine 40)", y = "Cas pour 100 000") +
    ggplot2::theme_minimal(base_size = 13)
}
