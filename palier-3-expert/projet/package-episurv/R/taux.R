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
