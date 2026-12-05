# J1 — Corrigé : R en profondeur
# Palier 3 · Expert
library(dplyr)
library(R6)

# Exercice 1 ------------------------------------------------------------------
fabrique_seuil <- function(seuil) {
  force(seuil)
  function(incidence) incidence > seuil
}
alerte_grippe <- fabrique_seuil(180)
alerte_bronchiolite <- fabrique_seuil(60)
alerte_grippe(c(50, 100, 200))
alerte_bronchiolite(c(50, 100, 200))

# Exercice 2 ------------------------------------------------------------------
memoiser <- function(f) {
  cache <- new.env(parent = emptyenv())
  function(...) {
    cle <- paste(deparse(list(...)), collapse = "")
    if (!exists(cle, envir = cache, inherits = FALSE)) {
      assign(cle, f(...), envir = cache)
    }
    get(cle, envir = cache, inherits = FALSE)
  }
}
lente <- function(x) { Sys.sleep(0.5); x^2 }
rapide <- memoiser(lente)
system.time(rapide(4))   # ~0,5 s
system.time(rapide(4))   # ~0 s : résultat en cache

# Exercice 3 ------------------------------------------------------------------
taux_par <- function(df, ..., cas, pt, pour = 1000) {
  df |>
    group_by(...) |>
    summarise(cas = sum({{ cas }}), pt = sum({{ pt }}), .groups = "drop") |>
    mutate(taux = cas / pt * pour)
}
patients <- readr::read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE) |>
  mutate(pa = delai_suivi_jours / 365.25)
taux_par(patients, region, cas = evenement_cv, pt = pa)
taux_par(patients, region, sexe, cas = evenement_cv, pt = pa)

resume_numerique <- function(df, vars) {
  purrr::map(vars, \(v) tibble(
    variable = v,
    moyenne = mean(df[[v]], na.rm = TRUE),
    ecart_type = sd(df[[v]], na.rm = TRUE)
  )) |> purrr::list_rbind()
}
resume_numerique(patients, c("age", "imc", "pas"))

# Exercice 4 ------------------------------------------------------------------
nouvel_indicateur <- function(valeur, ic, libelle, unite = "") {
  valider_indicateur(structure(
    list(valeur = valeur, ic = ic, libelle = libelle, unite = unite),
    class = "indicateur"
  ))
}
valider_indicateur <- function(x) {
  if (!is.numeric(x$valeur) || length(x$valeur) != 1) stop("`valeur` doit être un nombre.")
  if (length(x$ic) != 2 || x$ic[1] > x$ic[2]) stop("`ic` doit être c(borne_basse, borne_haute).")
  if (x$valeur < x$ic[1] || x$valeur > x$ic[2]) stop("`valeur` doit être dans l'intervalle.")
  x
}
format.indicateur <- function(x, digits = 1, ...) {
  sprintf("%s : %s %s [IC 95 %% : %s ; %s]", x$libelle,
          round(x$valeur, digits), x$unite, round(x$ic[1], digits), round(x$ic[2], digits))
}
print.indicateur <- function(x, ...) {
  cat(format(x, ...), "\n")
  invisible(x)
}
as.data.frame.indicateur <- function(x, ...) {
  data.frame(libelle = x$libelle, valeur = x$valeur, ic_bas = x$ic[1],
             ic_haut = x$ic[2], unite = x$unite)
}
taux_incidence <- function(cas, pt, pour = 1e5, libelle = "Taux d'incidence") {
  ic <- poisson.test(cas, pt)$conf.int * pour
  nouvel_indicateur(cas / pt * pour, as.numeric(ic), libelle,
                    unite = paste("pour", format(pour, big.mark = " ", scientific = FALSE)))
}
ti <- taux_incidence(342, 1250000)
ti
as.data.frame(ti)
try(nouvel_indicateur(10, c(12, 15), "Incohérent"))

# Exercice 5 ------------------------------------------------------------------
FileAlertes <- R6Class("FileAlertes",
  public = list(
    ajouter = function(region, semaine, incidence) {
      doublon <- any(private$alertes$region == region & private$alertes$semaine == semaine)
      if (doublon) stop("Alerte déjà enregistrée pour ", region, " semaine ", semaine)
      private$alertes <- rbind(private$alertes,
                               data.frame(region = region, semaine = semaine,
                                          incidence = incidence))
      invisible(self)
    },
    actives = function(seuil) private$alertes[private$alertes$incidence > seuil, ]
  ),
  private = list(
    alertes = data.frame(region = character(), semaine = integer(), incidence = numeric())
  ),
  active = list(
    n = function() nrow(private$alertes)
  )
)
file <- FileAlertes$new()
file$ajouter("Nord", 50, 210)$ajouter("Sud", 50, 150)$ajouter("Est", 51, 320)
file$n
file$actives(200)
try(file$ajouter("Nord", 50, 999))
