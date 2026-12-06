# ============================================================================
# Palier 2 · Intermédiaire — J2 — Programmer en R
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-2-intermediaire/cours/J2-programmation.qmd
#   palier-2-intermediaire/corriges/J2-corrige.R
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

# ============================================================================
# 1. Cours — J2-programmation.qmd
# ============================================================================

# Diapositive : Objectifs de la journée --------------------------------------
library(dplyr)
library(purrr)
library(readr)

# Diapositive : Anatomie d'une fonction --------------------------------------
taux_incidence <- function(cas, population, pour = 1e5) {
  cas / population * pour
}
taux_incidence(342, 1250000)
taux_incidence(342, 1250000, pour = 1000)

# Diapositive : Renvoyer plusieurs valeurs -----------------------------------
taux_ic <- function(cas, population, pour = 1e5, niveau = 0.95) {
  ic <- poisson.test(cas, population, conf.level = niveau)$conf.int
  data.frame(
    taux = cas / population * pour,
    ic_bas = ic[1] * pour,
    ic_haut = ic[2] * pour
  )
}
taux_ic(342, 1250000)

# Diapositive : Conditions ---------------------------------------------------
classer_imc <- function(imc) {
  if (is.na(imc)) {
    NA_character_
  } else if (imc < 18.5) {
    "Maigreur"
  } else if (imc < 25) {
    "Normal"
  } else {
    "Surpoids ou obésité"
  }
}
classer_imc(23)

# Diapositive : Code défensif ------------------------------------------------
# (produit volontairement une erreur : décommenter pour la voir)
# taux_incidence <- function(cas, population, pour = 1e5) {
#   stopifnot(is.numeric(cas), is.numeric(population))
#   if (any(population <= 0)) stop("La population doit être strictement positive.")
#   if (any(cas > population)) warning("Plus de cas que d'habitants : vérifiez les données.")
#   cas / population * pour
# }
# taux_incidence(10, 0)

# Diapositive : Boucles `for` ------------------------------------------------
regions <- c("Nord", "Sud", "Est")
for (r in regions) {
  cat("Traitement de la région", r, "\n")
}

resultats <- numeric(length(regions))   # pré-allouer !
for (i in seq_along(regions)) {
  resultats[i] <- nchar(regions[i])
}
resultats

# Diapositive : `purrr::map()` : appliquer une fonction à chaque élément -----
map(1:3, function(x) x^2)
map_dbl(1:3, \(x) x^2)          # \(x) est un raccourci pour function(x)
map_chr(c(17, 24, 31), classer_imc)

# Diapositive : Un cas réel : un modèle par région ---------------------------
patients <- read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE)
patients |>
  split(~ region) |>
  map(\(d) lm(pas ~ age, data = d)) |>
  map_dbl(\(m) coef(m)["age"])

# Diapositive : Lire plusieurs fichiers --------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# fichiers <- list.files("donnees/brutes", pattern = "\\.csv$", full.names = TRUE)
# tout <- fichiers |>
#   set_names(basename) |>
#   map(read_csv) |>
#   list_rbind(names_to = "fichier")

# Diapositive : Appliquer une fonction à plusieurs colonnes : `across()` -----
patients |>
  group_by(sexe) |>
  summarise(across(c(age, imc, pas), \(x) mean(x, na.rm = TRUE)))


# ============================================================================
# 2. Corrigé des exercices — J2-corrige.R
# ============================================================================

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

