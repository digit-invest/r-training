# J2 — Corrigé : programmer
# Palier 2 · Intermédiaire
library(dplyr)
library(purrr)
library(readr)

# Exercice 1 ------------------------------------------------------------------
imc <- function(poids, taille_cm) {
  poids / (taille_cm / 100)^2
}
celsius_vers_fahrenheit <- function(t) t * 9 / 5 + 32
imc(c(60, 85), c(165, 180))
celsius_vers_fahrenheit(c(37, 38.5, 40))

# Exercice 2 ------------------------------------------------------------------
taux_ic <- function(cas, pt, pour = 1000, niveau = 0.95) {
  stopifnot(is.numeric(cas), is.numeric(pt), length(cas) == 1, length(pt) == 1)
  if (pt <= 0) stop("`pt` doit être strictement positif.")
  ic <- poisson.test(cas, pt, conf.level = niveau)$conf.int
  data.frame(cas = cas, pt = pt, taux = cas / pt * pour,
             ic_bas = ic[1] * pour, ic_haut = ic[2] * pour)
}
taux_ic(200, 2900)

# Exercice 3 ------------------------------------------------------------------
risque_relatif <- function(a, b, c, d, niveau = 0.95) {
  if (any(c(a, b, c, d) == 0)) {
    warning("Une case vaut 0 : RR non calculable par la méthode de Katz.")
    return(data.frame(rr = NA_real_, ic_bas = NA_real_, ic_haut = NA_real_))
  }
  rr <- (a / (a + b)) / (c / (c + d))
  se <- sqrt(1 / a - 1 / (a + b) + 1 / c - 1 / (c + d))
  z <- qnorm(1 - (1 - niveau) / 2)
  data.frame(rr = rr, ic_bas = exp(log(rr) - z * se), ic_haut = exp(log(rr) + z * se))
}
risque_relatif(62, 11, 31, 136)   # RR ≈ 4,6

# Exercice 4 ------------------------------------------------------------------
epi <- read_csv(here::here("donnees", "epidemie_gastro.csv"), show_col_types = FALSE)
aliments <- c("salade_composee", "poulet_basquaise", "mousse_chocolat", "eau_robinet")

rr_aliment <- function(aliment) {
  x <- epi[[aliment]]
  y <- epi$malade
  risque_relatif(a = sum(x == 1 & y == 1), b = sum(x == 1 & y == 0),
                 c = sum(x == 0 & y == 1), d = sum(x == 0 & y == 0))
}

# Avec une boucle for
for (a in aliments) {
  cat(a, ":", round(rr_aliment(a)$rr, 2), "\n")
}

# Avec purrr
aliments |>
  set_names() |>
  map(rr_aliment) |>
  list_rbind(names_to = "aliment")

# Exercice 5 ------------------------------------------------------------------
tableau_rr <- function(donnees, expositions, maladie) {
  stopifnot(is.data.frame(donnees), all(c(expositions, maladie) %in% names(donnees)))
  y <- donnees[[maladie]]
  map(expositions, function(e) {
    x <- donnees[[e]]
    ok <- !is.na(x) & !is.na(y)
    x <- x[ok]; yy <- y[ok]
    a <- sum(x == 1 & yy == 1); b <- sum(x == 1 & yy == 0)
    c <- sum(x == 0 & yy == 1); d <- sum(x == 0 & yy == 0)
    cbind(
      data.frame(exposition = e, exposes = a + b,
                 ta_exposes = a / (a + b), ta_non_exposes = c / (c + d)),
      risque_relatif(a, b, c, d)
    )
  }) |>
    list_rbind() |>
    arrange(desc(rr))
}
tableau_rr(epi, aliments, "malade")
