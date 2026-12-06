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
