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
