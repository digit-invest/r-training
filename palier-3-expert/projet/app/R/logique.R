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
