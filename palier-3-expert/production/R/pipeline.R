# Fonctions du pipeline de production (surveillance des syndromes grippaux)
# Chaque fonction est pure : elle prend des données et renvoie un résultat.

lire_surveillance <- function(fichier) {
  d <- utils::read.csv(fichier)
  stopifnot(all(c("saison", "semaine", "region", "cas", "population") %in% names(d)))
  d$incidence <- d$cas / d$population * 1e5
  d$rang <- ifelse(d$semaine >= 40, d$semaine - 39, d$semaine + 13)
  d[order(d$region, d$saison, d$rang), ]
}

controler_qualite <- function(d) {
  problemes <- c(
    if (anyNA(d$cas)) "comptages manquants",
    if (any(d$cas < 0)) "comptages négatifs",
    if (anyDuplicated(d[, c("region", "saison", "semaine")])) "semaines en double"
  )
  if (length(problemes)) stop("Contrôle qualité : ", paste(problemes, collapse = ", "))
  logger::log_info("Contrôle qualité réussi : {nrow(d)} lignes")
  d
}

ajuster_modele <- function(d) {
  mgcv::gam(cas ~ region + saison + s(rang, by = factor(region), k = 12) +
              offset(log(population)), family = mgcv::nb(), data = d, method = "REML")
}

derniere_semaine <- function(d) {
  s <- max(d$saison)
  x <- d[d$saison == s, ]
  list(saison = s, semaine = x$semaine[which.max(x$rang)])
}

indicateurs_regions <- function(d, seuil = 180) {
  ds <- derniere_semaine(d)
  x <- d[d$saison == ds$saison & d$semaine == ds$semaine, ]
  x$statut <- ifelse(x$incidence > seuil, "épidémique", "sous le seuil")
  x[, c("region", "saison", "semaine", "cas", "incidence", "statut")]
}

tracer_regions <- function(d, modele, seuil = 180) {
  d$ajuste <- stats::fitted(modele) / d$population * 1e5
  ggplot2::ggplot(d[d$saison == max(d$saison), ], ggplot2::aes(rang)) +
    ggplot2::geom_point(ggplot2::aes(y = incidence), alpha = 0.5) +
    ggplot2::geom_line(ggplot2::aes(y = ajuste), colour = "firebrick") +
    ggplot2::geom_hline(yintercept = seuil, linetype = "dashed") +
    ggplot2::facet_wrap(~ region) +
    ggplot2::labs(x = "Semaine de la saison", y = "Incidence pour 100 000") +
    ggplot2::theme_minimal()
}
