# ============================================================================
# Palier 3 · Expert — J1 — R en profondeur
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-3-expert/cours/J1-r-avance.qmd
#   palier-3-expert/corriges/J1-corrige.R
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

# ============================================================================
# 1. Cours — J1-r-avance.qmd
# ============================================================================

# Diapositive : Objectifs de la journée --------------------------------------
library(dplyr)
library(rlang)
patients <- readr::read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE)

# Diapositive : Tout est objet, tout appel est une fonction ------------------
`+`(2, 3)
sapply(1:3, `-`, 1)
body(function(x) x^2)
formals(function(x, y = 2) NULL)

# Diapositive : Environnements -----------------------------------------------
e <- new.env()
assign("seuil", 180, envir = e)
get("seuil", envir = e)
environment()             # environnement global
parent.env(globalenv())   # le dernier package attaché

# Diapositive : Portée lexicale ----------------------------------------------
seuil <- 100
f <- function() seuil
g <- function() { seuil <- 500; f() }
g()

# Diapositive : Fermetures (*closures*) --------------------------------------
fabrique_taux <- function(pour) {
  function(cas, pop) cas / pop * pour
}
taux_100000 <- fabrique_taux(1e5)
taux_1000   <- fabrique_taux(1e3)
taux_100000(50, 250000)
taux_1000(50, 250000)
environment(taux_1000)$pour

# Diapositive : Fermeture avec état : un compteur ----------------------------
compteur <- function() {
  n <- 0
  function() {
    n <<- n + 1    # <<- modifie la variable de l'environnement parent
    n
  }
}
cpt <- compteur()
cpt(); cpt(); cpt()

# Diapositive : Évaluation paresseuse ----------------------------------------
f <- function(x, y) {
  if (missing(y)) "y absent" else x
}
f(stop("jamais évalué"))

fabrique <- function(x) { force(x); function() x }
fonctions <- lapply(1:3, fabrique)
fonctions[[2]]()

# Diapositive : Le problème de la *tidy evaluation* --------------------------
# (produit volontairement une erreur : décommenter pour la voir)
# moyenne_par <- function(df, groupe, variable) {
#   df |> group_by(groupe) |> summarise(m = mean(variable))
# }
# moyenne_par(patients, region, pas)

# Diapositive : La solution : `{{ }}` (*embrace*) ----------------------------
moyenne_par <- function(df, groupe, variable) {
  df |>
    group_by({{ groupe }}) |>
    summarise("moy_{{ variable }}" := mean({{ variable }}, na.rm = TRUE), .groups = "drop")
}
moyenne_par(patients, region, pas)

# Diapositive : Noms de colonnes en chaînes : `.data` et `all_of()` ----------
resume_var <- function(df, var_txt) {
  df |> summarise(moyenne = mean(.data[[var_txt]], na.rm = TRUE))
}
map_vars <- c("age", "imc", "pas")
purrr::map(map_vars, \(v) resume_var(patients, v)) |> purrr::list_rbind()
patients |> select(all_of(map_vars)) |> head(2)

# Diapositive : Plusieurs arguments : `...` ----------------------------------
compter_par <- function(df, ...) {
  df |> count(...) |> mutate(pct = round(100 * n / sum(n), 1))
}
compter_par(patients, sexe, diabete)

# Diapositive : Expressions et métaprogrammation -----------------------------
expr <- quote(mean(pas) + 1)
class(expr)
as.list(expr)
eval(expr, envir = patients)

formule <- reformulate(c("age", "sexe", "imc"), response = "pas")
formule

# Diapositive : Le système S3 ------------------------------------------------
nouvel_indicateur <- function(valeur, ic, libelle, unite = "pour 100 000") {
  stopifnot(is.numeric(valeur), length(ic) == 2)
  structure(list(valeur = valeur, ic = ic, libelle = libelle, unite = unite),
            class = "indicateur")
}
print.indicateur <- function(x, ...) {
  cat(sprintf("%s : %.1f %s [IC 95 %% : %.1f ; %.1f]\n",
              x$libelle, x$valeur, x$unite, x$ic[1], x$ic[2]))
  invisible(x)
}
nouvel_indicateur(27.4, c(24.6, 30.4), "Incidence de la grippe")

# Diapositive : Génériques S3 personnalisés ----------------------------------
alerte <- function(x, ...) UseMethod("alerte")
alerte.default <- function(x, ...) stop("Pas de méthode pour la classe ", class(x)[1])
alerte.indicateur <- function(x, seuil, ...) x$ic[1] > seuil
ind <- nouvel_indicateur(210, c(195, 226), "Incidence")
alerte(ind, seuil = 180)

# Diapositive : R6 : objets mutables -----------------------------------------
library(R6)
Surveillance <- R6Class("Surveillance",
  public = list(
    region = NULL, cas = numeric(),
    initialize = function(region) self$region <- region,
    ajouter_semaine = function(n) {
      self$cas <- c(self$cas, n)
      invisible(self)          # permet le chaînage
    },
    total = function() sum(self$cas)
  )
)
s <- Surveillance$new("Nord")
s$ajouter_semaine(120)$ajouter_semaine(180)$total()


# ============================================================================
# 2. Corrigé des exercices — J1-corrige.R
# ============================================================================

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

