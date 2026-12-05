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
