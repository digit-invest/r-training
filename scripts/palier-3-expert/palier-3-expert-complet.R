# ============================================================================
# Palier 3 · Expert — tous les jours
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-3-expert/cours/ et palier-3-expert/corriges/
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

# ############################################################################
# Palier 3 · Expert — J1 — R en profondeur
# ############################################################################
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


# ############################################################################
# Palier 3 · Expert — J2 — Performance
# ############################################################################
# ============================================================================
# 1. Cours — J2-performance.qmd
# ============================================================================

# Diapositive : Objectifs de la journée --------------------------------------
library(bench)
library(data.table)
library(dplyr)

# Diapositive : Mesurer : `system.time()` et `bench::mark()` -----------------
x <- runif(1e5)
bench::mark(
  boucle = { s <- 0; for (v in x) s <- s + v; s },
  vectorise = sum(x),
  check = FALSE
)[, c("expression", "median", "mem_alloc")]

# Diapositive : Profiler -----------------------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# Rprof("profil.out")
# resultat <- ma_fonction_lente()
# Rprof(NULL)
# summaryRprof("profil.out")$by.self
#
# # Plus visuel dans RStudio :
# profvis::profvis(ma_fonction_lente())

# Diapositive : Pré-allouer --------------------------------------------------
croissance <- function(n) { v <- c(); for (i in 1:n) v <- c(v, i^2); v }
prealloue  <- function(n) { v <- numeric(n); for (i in 1:n) v[i] <- i^2; v }
vectorise  <- function(n) (1:n)^2
bench::mark(croissance(1e4), prealloue(1e4), vectorise(1e4))[, c("expression", "median")]

# Diapositive : Vectoriser ---------------------------------------------------
classer_boucle <- function(pas) {
  res <- character(length(pas))
  for (i in seq_along(pas)) {
    res[i] <- if (pas[i] < 140) "normale" else if (pas[i] < 160) "grade1" else "grade2+"
  }
  res
}
classer_vect <- function(pas) {
  as.character(cut(pas, c(-Inf, 140, 160, Inf), right = FALSE,
                   labels = c("normale", "grade1", "grade2+")))
}
pas <- round(rnorm(1e5, 140, 20))
bench::mark(classer_boucle(pas), classer_vect(pas))[, c("expression", "median")]

# Diapositive : data.table : syntaxe `DT[i, j, by]` --------------------------
grippe <- fread(here::here("donnees", "surveillance_grippe.csv"))
grippe[saison == "2024-2025",
       .(cas = sum(cas), pic = max(cas)),
       by = region][order(-cas)]

grippe[, incidence := cas / population * 1e5]
grippe[, rang := fifelse(semaine >= 40, semaine - 39, semaine + 13)]

# Diapositive : data.table vs dplyr sur un gros volume -----------------------
n <- 2e6
gros <- data.table(region = sample(LETTERS[1:20], n, TRUE), valeur = rnorm(n))
gros_df <- as.data.frame(gros)
bench::mark(
  dplyr = gros_df |> group_by(region) |> summarise(m = mean(valeur)),
  data.table = gros[, .(m = mean(valeur)), by = region],
  check = FALSE, iterations = 5
)[, c("expression", "median", "mem_alloc")]

# Diapositive : Paralléliser -------------------------------------------------
library(parallel)
bootstrap_moyenne <- function(i, x) mean(sample(x, replace = TRUE))
x <- rnorm(5000)
nc <- min(2, detectCores())
system.time(r1 <- lapply(1:2000, bootstrap_moyenne, x = x))

# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# # Unix / macOS : processus dupliqués
# r2 <- mclapply(1:2000, bootstrap_moyenne, x = x, mc.cores = nc)
#
# # Multiplateforme, y compris Windows : future + furrr
# library(future); library(furrr)
# plan(multisession, workers = nc)
# r3 <- future_map(1:2000, bootstrap_moyenne, x = x,
#                  .options = furrr_options(seed = TRUE))
# plan(sequential)

# Diapositive : Rcpp : quand R ne suffit pas ---------------------------------
Rcpp::cppFunction('
NumericVector lissage_exp(NumericVector x, double alpha) {
  int n = x.size();
  NumericVector s(n);
  s[0] = x[0];
  for (int i = 1; i < n; i++) s[i] = alpha * x[i] + (1 - alpha) * s[i - 1];
  return s;
}')
lissage_exp_r <- function(x, alpha) {
  s <- numeric(length(x)); s[1] <- x[1]
  for (i in 2:length(x)) s[i] <- alpha * x[i] + (1 - alpha) * s[i - 1]
  s
}
y <- rpois(1e5, 50)
bench::mark(R = lissage_exp_r(y, 0.3), Cpp = lissage_exp(y, 0.3))[, c("expression", "median")]

# Diapositive : Mémoire ------------------------------------------------------
x <- runif(1e6)
format(object.size(x), units = "MB")
y <- x            # pas de copie...
y[1] <- 0         # ... copie à la modification (copy-on-modify)


# ============================================================================
# 2. Corrigé des exercices — J2-corrige.R
# ============================================================================

# J2 — Corrigé : performance
# Palier 3 · Expert
library(dplyr)
library(data.table)
library(survival)
library(parallel)

# Exercice 1 ------------------------------------------------------------------
set.seed(1)
y <- rpois(1e4, 100)
mm_boucle <- function(x) {
  r <- rep(NA_real_, length(x))
  for (i in 3:length(x)) r[i] <- (x[i] + x[i - 1] + x[i - 2]) / 3
  r
}
mm_filter <- function(x) as.numeric(stats::filter(x, rep(1 / 3, 3), sides = 1))
mm_dt <- function(x) frollmean(x, 3)
bench::mark(mm_boucle(y), mm_filter(y), mm_dt(y))[, c("expression", "median")]

# Exercice 2 ------------------------------------------------------------------
patients <- fread(here::here("donnees", "patients.csv"))
plus_ages <- function(df) {
  res <- c()
  for (i in 1:nrow(df)) {
    n <- 0
    for (j in 1:nrow(df)) {
      if (df$region[j] == df$region[i] && df$age[j] > df$age[i]) n <- n + 1
    }
    res <- c(res, n)
  }
  res
}
plus_ages_vect <- function(df) {
  # Dans chaque région : nombre de patients strictement plus âgés
  # = effectif du groupe - rang « max » de l'âge
  ave(df$age, df$region, FUN = function(a) length(a) - rank(a, ties.method = "max"))
}
sous <- patients[1:300]          # la version lente est quadratique
system.time(r_lent <- plus_ages(sous))
system.time(r_vite <- plus_ages_vect(sous))
stopifnot(all.equal(r_lent, as.numeric(r_vite)))

# Exercice 3 ------------------------------------------------------------------
grippe <- fread(here::here("donnees", "surveillance_grippe.csv"))
grippe[, `:=`(incidence = cas / population * 1e5,
              rang = fifelse(semaine >= 40, semaine - 39L, semaine + 13L))]
grippe[order(rang),
       .(total = sum(cas), pic = max(cas), semaine_pic = semaine[which.max(cas)]),
       by = .(saison, region)]
setorder(grippe, saison, region, rang)
grippe[, incidence_cumulee := cumsum(incidence), by = .(saison, region)]
grippe[region == "Nord" & saison == "2024-2025", .(semaine, incidence, incidence_cumulee)][1:5]

n <- 5e6
gros <- data.table(region = sample(LETTERS[1:5], n, TRUE),
                   semaine = sample(1:52, n, TRUE),
                   commune = sample(1:2000, n, TRUE),
                   cas = rpois(n, 3))
gros_df <- as.data.frame(gros)
bench::mark(
  dplyr = gros_df |> group_by(region, semaine) |> summarise(cas = sum(cas), .groups = "drop"),
  data.table = gros[, .(cas = sum(cas)), by = .(region, semaine)],
  check = FALSE, iterations = 3
)[, c("expression", "median", "mem_alloc")]
rm(gros, gros_df); invisible(gc())

# Exercice 4 ------------------------------------------------------------------
patients[, pa := delai_suivi_jours / 365.25]
hr_diabete <- function(i, d) {
  idx <- sample(nrow(d), replace = TRUE)
  exp(coef(coxph(Surv(pa, evenement_cv) ~ diabete, data = d[idx])))
}
RNGkind("L'Ecuyer-CMRG")
set.seed(2026)
B <- 2000
nc <- if (.Platform$OS.type == "windows") 1 else min(4, detectCores())
t_seq <- system.time(boot_seq <- unlist(lapply(1:B, hr_diabete, d = patients)))
set.seed(2026)
t_par <- system.time(boot_par <- unlist(mclapply(1:B, hr_diabete, d = patients, mc.cores = nc)))
rbind(sequentiel = t_seq[["elapsed"]], parallele = t_par[["elapsed"]])
quantile(boot_par, c(0.025, 0.975))
exp(confint(coxph(Surv(pa, evenement_cv) ~ diabete, data = patients)))
RNGkind("default")

# Exercice 5 ------------------------------------------------------------------
Rcpp::cppFunction('
LogicalVector serie_alerte(NumericVector incidence, double seuil, int k) {
  int n = incidence.size(), consecutives = 0;
  LogicalVector res(n);
  for (int i = 0; i < n; i++) {
    consecutives = (incidence[i] > seuil) ? consecutives + 1 : 0;
    res[i] = consecutives >= k;
  }
  return res;
}')
serie_alerte_r <- function(incidence, seuil, k) {
  au_dessus <- incidence > seuil
  r <- rle(au_dessus)
  compteur <- unlist(lapply(seq_along(r$lengths), function(j)
    if (r$values[j]) seq_len(r$lengths[j]) else rep(0L, r$lengths[j])))
  compteur >= k
}
x <- c(100, 190, 200, 210, 150, 185, 186, 187, 188)
serie_alerte(x, 180, 3)
stopifnot(identical(serie_alerte(x, 180, 3), serie_alerte_r(x, 180, 3)))
big <- runif(1e6, 0, 400)
bench::mark(serie_alerte(big, 180, 3), serie_alerte_r(big, 180, 3))[, c("expression", "median")]


# ############################################################################
# Palier 3 · Expert — J3 — Créer un package R
# ############################################################################
# ============================================================================
# 1. Cours — J3-package.qmd
# ============================================================================

# Diapositive : Le cycle de développement ------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# usethis::create_package("~/projets/episurv")
# usethis::use_mit_license()
# usethis::use_git()
#
# usethis::use_r("taux")            # crée R/taux.R
# devtools::load_all()              # Ctrl+Maj+L : charge le package en développement
# devtools::document()              # Ctrl+Maj+D : génère man/ et NAMESPACE
# usethis::use_testthat()
# usethis::use_test("taux")         # crée tests/testthat/test-taux.R
# devtools::test()                  # Ctrl+Maj+T
# devtools::check()                 # Ctrl+Maj+E : R CMD check complet

# Diapositive : Documenter avec roxygen2 -------------------------------------
# (extrait de code présenté sur la diapositive, non exécuté)
# #' Taux d'incidence avec intervalle de confiance exact
# #'
# #' @param cas Nombre de cas (entier positif).
# #' @param pt Personnes-temps ou population à risque.
# #' @param pour Multiplicateur (1e5 pour « pour 100 000 »).
# #' @param niveau Niveau de confiance.
# #' @return Un data frame avec `taux`, `ic_bas`, `ic_haut`.
# #' @examples
# #' taux_incidence(342, 1250000)
# #' @export
# taux_incidence <- function(cas, pt, pour = 1e5, niveau = 0.95) {
#   ...
# }

# Diapositive : Tester avec testthat -----------------------------------------
# (extrait de code présenté sur la diapositive, non exécuté)
# test_that("taux_incidence calcule correctement", {
#   r <- taux_incidence(100, 1e5)
#   expect_equal(r$taux, 100)
#   expect_true(r$ic_bas < r$taux && r$taux < r$ic_haut)
# })
#
# test_that("taux_incidence refuse une population nulle", {
#   expect_error(taux_incidence(1, 0), "strictement positif")
# })

# Diapositive : Couverture de tests ------------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# covr::package_coverage()
# covr::report()

# Diapositive : R CMD check --------------------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# devtools::check()

# Diapositive : Intégration continue -----------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# usethis::use_github_action("check-standard")
# usethis::use_github_action("test-coverage")

# Diapositive : Site de documentation ----------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# usethis::use_pkgdown_github_pages()

# Diapositive : Vignettes ----------------------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# usethis::use_vignette("introduction-episurv")

# Diapositive : Reproductibilité avec renv -----------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# renv::init()       # crée une bibliothèque propre au projet
# renv::snapshot()   # enregistre les versions dans renv.lock
# renv::restore()    # réinstalle exactement ces versions (sur un autre poste)


# ############################################################################
# Palier 3 · Expert — J4 — Modèles avancés
# ############################################################################
# ============================================================================
# 1. Cours — J4-modeles-avances.qmd
# ============================================================================

# Diapositive : Objectifs de la journée --------------------------------------
library(dplyr)
library(tidyr)
library(ggplot2)
library(broom)
library(MASS, exclude = "select")
library(lme4)
library(mgcv)
grippe   <- readr::read_csv(here::here("donnees", "surveillance_grippe.csv"), show_col_types = FALSE)
essai    <- readr::read_csv(here::here("donnees", "essai_hta.csv"), show_col_types = FALSE)
patients <- readr::read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE)

# Diapositive : Régression de Poisson ----------------------------------------
saison_tot <- grippe |>
  group_by(saison, region, population) |>
  summarise(cas = sum(cas), .groups = "drop")
m_pois <- glm(cas ~ region + saison + offset(log(population)),
              family = poisson, data = saison_tot)
tidy(m_pois, exponentiate = TRUE) |> head(5)

# Diapositive : Surdispersion ------------------------------------------------
hebdo <- grippe |>
  mutate(rang = ifelse(semaine >= 40, semaine - 39, semaine + 13))
m_p  <- glm(cas ~ region + saison + poly(rang, 4) + offset(log(population)),
            family = poisson, data = hebdo)
sum(residuals(m_p, type = "pearson")^2) / df.residual(m_p)   # >> 1 : surdispersion

m_nb <- glm.nb(cas ~ region + saison + poly(rang, 4) + offset(log(population)), data = hebdo)
AIC(m_p, m_nb)

# Diapositive : Modèles additifs (GAM) : effets non linéaires ----------------
m_gam <- gam(cas ~ region + saison + s(rang, by = factor(saison), k = 15) +
               offset(log(population)),
             family = nb(), data = hebdo, method = "REML")
summary(m_gam)$s.table

# Diapositive : Visualiser un GAM --------------------------------------------
hebdo |>
  filter(region == "Nord") |>
  mutate(ajuste = predict(m_gam, newdata = pick(everything()), type = "response")) |>
  ggplot(aes(rang)) +
  geom_point(aes(y = cas), alpha = 0.5) +
  geom_line(aes(y = ajuste, colour = saison), linewidth = 1) +
  labs(x = "Semaine de la saison", y = "Cas", title = "Région Nord : observé et ajusté")

# Diapositive : Données groupées : pourquoi des modèles mixtes ? -------------
essai_long <- essai |>
  pivot_longer(starts_with("pas_m"), names_to = "mois", names_prefix = "pas_m",
               names_transform = list(mois = as.numeric), values_to = "pas") |>
  filter(!is.na(pas)) |>
  mutate(bras = relevel(factor(bras), "Placebo"), periode = factor(mois))
m_mixte <- lmer(pas ~ bras * periode + (1 | centre) + (1 | id), data = essai_long)

# Diapositive : Résultats du modèle mixte ------------------------------------
summary(m_mixte)$varcor
fixef(m_mixte)[grep("Traitement:", names(fixef(m_mixte)))]

# Diapositive : Effets aléatoires : interprétation ---------------------------
ranef(m_mixte)$centre |> head()

# Diapositive : Bootstrap ----------------------------------------------------
set.seed(42)
mediane_survie <- function(d) median(d$delai_suivi_jours[d$evenement_cv == 1])
boot <- replicate(1000, mediane_survie(patients[sample(nrow(patients), replace = TRUE), ]))
quantile(boot, c(0.025, 0.975))   # IC par la méthode des percentiles

# Diapositive : Validation croisée -------------------------------------------
set.seed(1)
d <- patients |> filter(!is.na(imc), !is.na(cholesterol), !is.na(tabac))
plis <- sample(rep(1:5, length.out = nrow(d)))
auc <- function(p, y) mean(outer(p[y == 1], p[y == 0], ">"))
res <- sapply(1:5, function(k) {
  m <- glm(evenement_cv ~ age + sexe + pas + diabete + tabac + cholesterol,
           data = d[plis != k, ], family = binomial)
  p <- predict(m, d[plis == k, ], type = "response")
  auc(p, d$evenement_cv[plis == k])
})
round(c(moyenne = mean(res), et = sd(res)), 3)

# Diapositive : IPW en pratique ----------------------------------------------
d <- d |> mutate(fumeur = as.integer(tabac == "Actuel"))
ps <- glm(fumeur ~ age + sexe + imc + diabete + activite_physique,
          data = d, family = binomial)
d <- d |>
  mutate(ps = fitted(ps),
         w = ifelse(fumeur == 1, mean(fumeur) / ps, (1 - mean(fumeur)) / (1 - ps)))
summary(d$w)

# Équilibre : différences moyennes standardisées avant / après
smd <- function(x, g, w = rep(1, length(x))) {
  m1 <- weighted.mean(x[g == 1], w[g == 1]); m0 <- weighted.mean(x[g == 0], w[g == 0])
  (m1 - m0) / sqrt((var(x[g == 1]) + var(x[g == 0])) / 2)
}
c(age_avant = smd(d$age, d$fumeur), age_apres = smd(d$age, d$fumeur, d$w))

# Diapositive : Effet estimé -------------------------------------------------
library(survival)
cox_ipw <- coxph(Surv(delai_suivi_jours, evenement_cv) ~ fumeur, data = d,
                 weights = w, robust = TRUE)
tidy(cox_ipw, exponentiate = TRUE, conf.int = TRUE)


# ============================================================================
# 2. Corrigé des exercices — J4-corrige.R
# ============================================================================

# J4 — Corrigé : modèles avancés
# Palier 3 · Expert
library(dplyr)
library(tidyr)
library(ggplot2)
library(broom)
library(MASS, exclude = "select")
library(mgcv)
library(lme4)
library(survival)

grippe <- readr::read_csv(here::here("donnees", "surveillance_grippe.csv"), show_col_types = FALSE) |>
  mutate(rang = ifelse(semaine >= 40, semaine - 39, semaine + 13),
         region = factor(region))
g24 <- filter(grippe, saison == "2024-2025")

# Exercice 1 ------------------------------------------------------------------
m_p  <- glm(cas ~ region + poly(rang, 4) + offset(log(population)), family = poisson, data = g24)
dispersion <- sum(residuals(m_p, type = "pearson")^2) / df.residual(m_p)
dispersion
m_qp <- glm(cas ~ region + poly(rang, 4) + offset(log(population)), family = quasipoisson, data = g24)
m_nb <- glm.nb(cas ~ region + poly(rang, 4) + offset(log(population)), data = g24)
cbind(poisson = coef(summary(m_p))[2:5, 2],
      quasi = coef(summary(m_qp))[2:5, 2],
      neg_bin = coef(summary(m_nb))[2:5, 2])
# Les erreurs types de Poisson sont beaucoup trop petites : fausse précision.
tidy(m_nb, exponentiate = TRUE, conf.int = TRUE) |> filter(grepl("region", term))

# Exercice 2 ------------------------------------------------------------------
m_gam <- gam(cas ~ region + s(rang, by = region, k = 15) + offset(log(population)),
             family = nb(), data = g24, method = "REML")
g24$ajuste <- fitted(m_gam)
ggplot(g24, aes(rang)) +
  geom_point(aes(y = cas), alpha = 0.6) +
  geom_line(aes(y = ajuste), colour = "firebrick") +
  facet_wrap(~ region, scales = "free_y") +
  labs(x = "Semaine de la saison", y = "Cas hebdomadaires")
AIC(m_nb, m_gam)

# Exercice 3 ------------------------------------------------------------------
essai_long <- readr::read_csv(here::here("donnees", "essai_hta.csv"), show_col_types = FALSE) |>
  pivot_longer(starts_with("pas_m"), names_to = "mois", names_prefix = "pas_m",
               names_transform = list(mois = as.numeric), values_to = "pas") |>
  filter(mois <= 6, !is.na(pas)) |>
  mutate(bras = relevel(factor(bras), "Placebo"))

m_mix <- lmer(pas ~ bras * mois + (1 | centre) + (1 + mois | id), data = essai_long,
              control = lmerControl(check.conv.singular = "ignore"))
fixef(m_mix)["brasTraitement:mois"]   # différence de pente (mmHg / mois)
vc <- as.data.frame(VarCorr(m_mix))
vc
part_centre <- vc$vcov[vc$grp == "centre"] / sum(vc$vcov[is.na(vc$var2)])
part_centre

naif <- lm(pas ~ bras, data = filter(essai_long, mois == 6))
coef(summary(naif))["brasTraitement", ]
# Le modèle mixte utilise toutes les mesures et tient compte des corrélations :
# l'effet à 6 mois (6 x interaction) est estimé avec une meilleure précision.
6 * fixef(m_mix)["brasTraitement:mois"]

# Exercice 4 ------------------------------------------------------------------
epi <- readr::read_csv(here::here("donnees", "epidemie_gastro.csv"), show_col_types = FALSE)
stat_boot <- function(d) {
  ta1 <- mean(d$malade[d$mousse_chocolat == 1]); ta0 <- mean(d$malade[d$mousse_chocolat == 0])
  c(ta = ta1, rr = ta1 / ta0)
}
set.seed(123)
boot <- t(replicate(2000, stat_boot(epi[sample(nrow(epi), replace = TRUE), ])))
apply(boot, 2, quantile, c(0.025, 0.975))

patients <- readr::read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE) |>
  filter(!is.na(cholesterol), !is.na(tabac))
auc <- function(p, y) mean(outer(p[y == 1], p[y == 0], ">"))
set.seed(10)
plis <- sample(rep(1:10, length.out = nrow(patients)))
f1 <- evenement_cv ~ age + sexe
f2 <- evenement_cv ~ age + sexe + pas + diabete + tabac + cholesterol
cv <- sapply(1:10, function(k) {
  entr <- patients[plis != k, ]; test <- patients[plis == k, ]
  c(simple = auc(predict(glm(f1, binomial, entr), test, type = "response"), test$evenement_cv),
    complet = auc(predict(glm(f2, binomial, entr), test, type = "response"), test$evenement_cv))
})
rowMeans(cv)

# Exercice 5 ------------------------------------------------------------------
d <- patients |>
  filter(!is.na(imc)) |>
  mutate(ap_elevee = as.integer(activite_physique == "Elevee"))
ps_mod <- glm(ap_elevee ~ age + sexe + imc + diabete + tabac, data = d, family = binomial)
d$ps <- fitted(ps_mod)
p_exp <- mean(d$ap_elevee)
d$w <- ifelse(d$ap_elevee == 1, p_exp / d$ps, (1 - p_exp) / (1 - d$ps))
bornes <- quantile(d$w, c(0.01, 0.99))
d$w <- pmin(pmax(d$w, bornes[1]), bornes[2])
summary(d$w)

smd <- function(x, g, w) {
  m1 <- weighted.mean(x[g == 1], w[g == 1]); m0 <- weighted.mean(x[g == 0], w[g == 0])
  (m1 - m0) / sqrt((var(x[g == 1]) + var(x[g == 0])) / 2)
}
covars <- model.matrix(~ age + sexe + imc + diabete + tabac, d)[, -1]
equilibre <- data.frame(
  variable = colnames(covars),
  avant = apply(covars, 2, smd, g = d$ap_elevee, w = rep(1, nrow(d))),
  apres = apply(covars, 2, smd, g = d$ap_elevee, w = d$w)
)
equilibre

hr <- function(m) exp(coef(m))[["ap_elevee"]]
c(brut = hr(coxph(Surv(delai_suivi_jours, evenement_cv) ~ ap_elevee, data = d)),
  ajuste = hr(coxph(Surv(delai_suivi_jours, evenement_cv) ~ ap_elevee + age + sexe + imc +
                      diabete + tabac, data = d)),
  ipw = hr(coxph(Surv(delai_suivi_jours, evenement_cv) ~ ap_elevee, data = d,
                 weights = w, robust = TRUE)))


# ############################################################################
# Palier 3 · Expert — J5 — Mise en production
# ############################################################################
# ============================================================================
# 1. Cours — J5-production.qmd
# ============================================================================

# Diapositive : Anatomie d'une application Shiny -----------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# library(shiny)
#
# ui <- fluidPage(
#   titlePanel("Surveillance de la grippe"),
#   sidebarLayout(
#     sidebarPanel(
#       selectInput("region", "Région", choices = c("Nord", "Sud", "Est", "Ouest", "Centre")),
#       sliderInput("seuil", "Seuil épidémique", min = 50, max = 400, value = 180)
#     ),
#     mainPanel(plotOutput("courbe"), tableOutput("resume"))
#   )
# )
#
# server <- function(input, output, session) {
#   donnees <- reactive({
#     grippe |> dplyr::filter(region == input$region)
#   })
#   output$courbe <- renderPlot({
#     ggplot(donnees(), aes(rang, incidence, colour = saison)) +
#       geom_line() + geom_hline(yintercept = input$seuil, linetype = "dashed")
#   })
#   output$resume <- renderTable({
#     donnees() |> dplyr::group_by(saison) |>
#       dplyr::summarise(semaines_epidemiques = sum(incidence > input$seuil))
#   })
# }
#
# shinyApp(ui, server)

# Diapositive : Mises en page modernes : bslib -------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# library(bslib)
# ui <- page_sidebar(
#   title = "Surveillance",
#   sidebar = sidebar(selectInput("region", "Région", regions)),
#   layout_columns(
#     value_box("Cas cette saison", textOutput("total")),
#     value_box("Semaine du pic", textOutput("pic"))
#   ),
#   card(card_header("Courbe"), plotOutput("courbe"))
# )

# Diapositive : Modules Shiny ------------------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# courbeUI <- function(id) {
#   ns <- NS(id)
#   tagList(selectInput(ns("region"), "Région", regions), plotOutput(ns("graphique")))
# }
# courbeServer <- function(id, donnees) {
#   moduleServer(id, function(input, output, session) {
#     output$graphique <- renderPlot({
#       tracer_courbe(donnees(), input$region)
#     })
#   })
# }
# # Dans l'application : courbeUI("gauche"), courbeUI("droite")

# Diapositive : Pipelines reproductibles avec targets ------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# # _targets.R
# library(targets)
# tar_option_set(packages = c("dplyr", "readr", "ggplot2"))
# source("R/fonctions.R")
#
# list(
#   tar_target(fichier, "donnees/surveillance_grippe.csv", format = "file"),
#   tar_target(brut, read_csv(fichier)),
#   tar_target(propre, nettoyer(brut)),
#   tar_target(modele, ajuster_modele(propre)),
#   tar_target(figure, tracer(propre, modele)),
#   tar_quarto(rapport, "rapport.qmd")
# )

# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# tar_make()         # ne recalcule que ce qui a changé
# tar_visnetwork()   # graphe des dépendances
# tar_read(modele)

# Diapositive : Gérer les erreurs et journaliser -----------------------------
lire_semaine <- function(chemin) {
  tryCatch(
    readr::read_csv(chemin, show_col_types = FALSE),
    error = function(e) {
      message(format(Sys.time()), " [ERREUR] lecture impossible : ", chemin)
      NULL
    },
    warning = function(w) {
      message(format(Sys.time()), " [AVERTISSEMENT] ", conditionMessage(w))
      suppressWarnings(readr::read_csv(chemin, show_col_types = FALSE))
    }
  )
}
is.null(lire_semaine("fichier_inexistant.csv"))


# ============================================================================
# 2. Corrigé des exercices — J5-corrige.R
# ============================================================================

# J5 — Corrigé : mise en production
# Palier 3 · Expert
# L'application complète est dans projet/app/. Ici : logique métier testable
# et test du serveur avec shiny::testServer().
library(shiny)
library(testthat)

# Exercice 4 : la logique est dans des fonctions pures, testables ------------
source(here::here("palier-3-expert", "projet", "app", "R", "logique.R"))

grippe <- preparer_grippe(here::here("donnees", "surveillance_grippe.csv"))

test_that("semaines_epidemiques compte correctement", {
  d <- data.frame(saison = c("A", "A", "B"), incidence = c(100, 200, 300))
  r <- semaines_epidemiques(d, seuil = 150)
  expect_equal(r$semaines[r$saison == "A"], 1)
  expect_equal(r$semaines[r$saison == "B"], 1)
})

test_that("filtrer_region ne garde qu'une région", {
  r <- filtrer_region(grippe, "Sud")
  expect_true(all(r$region == "Sud"))
  expect_gt(nrow(r), 0)
})

# Test du serveur ------------------------------------------------------------
serveur_minimal <- function(input, output, session) {
  donnees <- reactive(filtrer_region(grippe, input$region))
  output$total <- renderText(sum(donnees()$cas))
}
testServer(serveur_minimal, {
  session$setInputs(region = "Nord")
  expect_true(all(donnees()$region == "Nord"))
  total_nord <- sum(donnees()$cas)
  session$setInputs(region = "Centre")
  expect_true(all(donnees()$region == "Centre"))
  expect_false(sum(donnees()$cas) == total_nord)
})

# Exercice 5 : _targets.R (à placer à la racine d'un projet) -----------------
contenu_targets <- '
library(targets)
library(tarchetypes)
tar_option_set(packages = c("dplyr", "readr", "mgcv", "ggplot2"))
source("R/logique.R")

list(
  tar_target(fichier, "donnees/surveillance_grippe.csv", format = "file"),
  tar_target(grippe, preparer_grippe(fichier)),
  tar_target(modele, mgcv::gam(cas ~ region + s(rang, by = factor(region)) +
                                 offset(log(population)),
                               family = mgcv::nb(), data = grippe)),
  tar_target(figure, tracer_incidence(grippe, "Nord", seuil = 180)),
  tar_quarto(bulletin, "palier-2-intermediaire/cours/exemple-rapport.qmd")
)
'
cat(contenu_targets)


# ############################################################################
# Palier 3 · Expert — J6 — Maladies transmissibles et détection d'épidémies
# ############################################################################
# ============================================================================
# 1. Cours — J6-maladies-transmissibles.qmd
# ============================================================================

# Diapositive : Objectifs de la journée --------------------------------------
library(dplyr)
library(readr)
library(ggplot2)

# Diapositive : L'équation de renouvellement ---------------------------------
resp <- read_csv(here::here("donnees", "epidemie_respiratoire.csv"), show_col_types = FALSE)
ggplot(resp, aes(date, cas)) +
  geom_col(fill = "steelblue") +
  geom_vline(xintercept = as.Date("2025-02-09"), linetype = "dashed") +
  annotate("text", x = as.Date("2025-02-11"), y = max(resp$cas), hjust = 0,
           label = "Mesures de contrôle") +
  labs(x = NULL, y = "Cas quotidiens", title = "Épidémie respiratoire (simulée)")

# Diapositive : Estimer Rt avec EpiEstim -------------------------------------
library(EpiEstim)
res <- estimate_R(
  incid = data.frame(dates = resp$date, I = resp$cas),
  method = "parametric_si",
  config = make_config(list(mean_si = 4.5, std_si = 2.1))   # fenêtres de 7 jours
)
tail(res$R[, c("t_start", "t_end", "Mean(R)", "Quantile.0.025(R)", "Quantile.0.975(R)")], 3)

# Diapositive : Rt estimé contre Rt réel -------------------------------------
rt <- res$R |>
  mutate(date = resp$date[t_end]) |>
  left_join(resp |> select(date, rt_vrai), by = "date")
ggplot(rt, aes(date)) +
  geom_ribbon(aes(ymin = `Quantile.0.025(R)`, ymax = `Quantile.0.975(R)`), fill = "grey80") +
  geom_line(aes(y = `Mean(R)`), linewidth = 1) +
  geom_step(aes(y = rt_vrai), colour = "firebrick", linetype = "dashed") +
  geom_hline(yintercept = 1) +
  labs(x = NULL, y = "Rt", subtitle = "Noir : estimé (IC 95 %) ; rouge : valeur simulée")

# Diapositive : Simuler un SEIR avec deSolve ---------------------------------
library(deSolve)
seir <- function(t, etat, p) {
  with(as.list(c(etat, p)), {
    N <- S + E + I + R
    beta_t <- beta * ifelse(t >= debut_mesures, 1 - efficacite, 1)
    list(c(dS = -beta_t * S * I / N,
           dE = beta_t * S * I / N - sigma * E,
           dI = sigma * E - gamma * I,
           dR = gamma * I))
  })
}
etat0 <- c(S = 999990, E = 0, I = 10, R = 0)
parametres <- c(beta = 0.6, sigma = 1 / 3, gamma = 1 / 4, debut_mesures = Inf, efficacite = 0)
sortie <- ode(etat0, times = 0:200, func = seir, parms = parametres) |> as.data.frame()
c(R0 = 0.6 / (1 / 4), pic_jour = sortie$time[which.max(sortie$I)],
  attaque_finale = round(100 * max(sortie$R) / 1e6, 1))

# Diapositive : Comparer des scénarios d'intervention ------------------------
scenarios <- expand.grid(efficacite = c(0, 0.3, 0.5), debut_mesures = c(30, 50))
res_sc <- lapply(seq_len(nrow(scenarios)), function(i) {
  p <- parametres
  p["efficacite"] <- scenarios$efficacite[i]; p["debut_mesures"] <- scenarios$debut_mesures[i]
  ode(etat0, 0:200, seir, p) |> as.data.frame() |>
    mutate(scenario = sprintf("Réduction %d %% dès J%d",
                              100 * scenarios$efficacite[i], scenarios$debut_mesures[i]))
}) |> bind_rows()
ggplot(res_sc, aes(time, I / 1000, colour = scenario)) +
  geom_line(linewidth = 0.9) +
  labs(x = "Jours", y = "Infectieux (milliers)", colour = NULL)

# Diapositive : La série de salmonellose -------------------------------------
salmo <- read_csv(here::here("donnees", "surveillance_salmonellose.csv"), show_col_types = FALSE) |>
  mutate(t = row_number(), date = as.Date(paste(annee, 1, 1, sep = "-")) + (semaine - 1) * 7)
ggplot(salmo, aes(date, cas)) +
  geom_line(colour = "grey40") +
  geom_point(data = filter(salmo, epidemie_injectee == 1), colour = "firebrick") +
  labs(x = NULL, y = "Cas hebdomadaires", subtitle = "Rouge : semaines épidémiques simulées")

# Diapositive : Décomposer la série ------------------------------------------
serie <- ts(salmo$cas, start = c(2018, 1), frequency = 52)
plot(stl(serie, s.window = "periodic"))

# Diapositive : Le modèle de Serfling ----------------------------------------
reference <- filter(salmo, annee <= 2020)
m <- glm(cas ~ t + sin(2 * pi * t / 52) + cos(2 * pi * t / 52),
         family = quasipoisson, data = reference)
phi <- summary(m)$dispersion
salmo <- salmo |>
  mutate(attendu = predict(m, newdata = salmo, type = "response"),
         seuil = attendu + qnorm(0.975) * sqrt(phi * attendu),
         alerte = cas > seuil)

# Diapositive : Visualiser les alertes Serfling ------------------------------
ggplot(filter(salmo, annee >= 2021), aes(date)) +
  geom_line(aes(y = cas), colour = "grey40") +
  geom_line(aes(y = seuil), colour = "orange", linetype = "dashed") +
  geom_point(data = ~ filter(.x, alerte), aes(y = cas), colour = "red", size = 2) +
  geom_point(data = ~ filter(.x, epidemie_injectee == 1), aes(y = cas), shape = 1, size = 4) +
  labs(x = NULL, y = "Cas", subtitle = "Points rouges : alertes ; cercles : épidémies simulées")

# Diapositive : L'algorithme de Farrington -----------------------------------
library(surveillance)
salmo_sts <- sts(observed = salmo$cas, start = c(2018, 1), frequency = 52)
debut_eval <- which(salmo$annee == 2021)[1]
far <- farringtonFlexible(salmo_sts, control = list(
  range = debut_eval:nrow(salmo), b = 2, w = 3, noPeriods = 10,
  weightsThreshold = 2.58, pastWeeksNotIncluded = 26, thresholdMethod = "nbPlugin",
  alpha = 0.01, populationOffset = FALSE))

# Diapositive : Résultat de Farrington ---------------------------------------
plot(far, main = "Farrington flexible (2021-2024)", legend.opts = NULL)

# Diapositive : Évaluer un algorithme de détection ---------------------------
evaluer <- function(alerte, verite) {
  c(sensibilite = mean(alerte[verite == 1]),
    specificite = mean(!alerte[verite == 0]),
    fausses_alertes_par_an = sum(alerte & verite == 0) / (length(alerte) / 52))
}
eval_periode <- salmo$annee >= 2021
rbind(
  serfling = evaluer(salmo$alerte[eval_periode], salmo$epidemie_injectee[eval_periode]),
  farrington = evaluer(as.logical(alarms(far)), salmo$epidemie_injectee[eval_periode])
) |> round(2)

# Diapositive : Intégrer la détection dans un outil --------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# library(episurv)
# detecter_exces(salmo$cas, reference = salmo$annee <= 2020, periode = 52)


# ============================================================================
# 2. Corrigé des exercices — J6-corrige.R
# ============================================================================

# J6 — Corrigé : maladies transmissibles et détection d'épidémies
# Palier 3 · Expert
library(dplyr)
library(readr)
library(ggplot2)
library(EpiEstim)
library(deSolve)
library(surveillance)

resp <- read_csv(here::here("donnees", "epidemie_respiratoire.csv"), show_col_types = FALSE)
incid <- data.frame(dates = resp$date, I = resp$cas)

# Exercice 1 ------------------------------------------------------------------
estimer_rt <- function(fenetre, mean_si = 4.5, std_si = 2.1) {
  t_start <- seq(2, nrow(incid) - fenetre + 1)
  r <- estimate_R(incid, method = "parametric_si",
                  config = make_config(list(mean_si = mean_si, std_si = std_si,
                                            t_start = t_start,
                                            t_end = t_start + fenetre - 1)))$R
  r$date <- resp$date[r$t_end]
  r$fenetre <- fenetre
  r
}
r7 <- estimer_rt(7)
premier_sous_1 <- r7$date[which(r7$`Mean(R)` < 1)[1]]
premier_sous_1
as.numeric(premier_sous_1 - resp$date[35])   # retard en jours

bind_rows(estimer_rt(3), r7, estimer_rt(14)) |>
  ggplot(aes(date, `Mean(R)`, colour = factor(fenetre), fill = factor(fenetre))) +
  geom_ribbon(aes(ymin = `Quantile.0.025(R)`, ymax = `Quantile.0.975(R)`),
              alpha = 0.15, colour = NA) +
  geom_line() + geom_hline(yintercept = 1) +
  labs(colour = "Fenêtre (j)", fill = "Fenêtre (j)", y = "Rt")
# Fenêtre courte : réagit vite mais estimation bruitée ; fenêtre longue : lisse
# mais en retard.

# Exercice 2 ------------------------------------------------------------------
sapply(c(3, 4.5, 6), function(m) {
  r <- estimer_rt(7, mean_si = m, std_si = m * 2.1 / 4.5)
  mean(r$`Mean(R)`[r$t_end %in% 15:30])
})
# Pour un même taux de croissance, un intervalle sériel plus long implique un
# Rt plus élevé : chaque génération met plus de temps à se produire.

# Exercice 3 ------------------------------------------------------------------
seir <- function(t, x, p) {
  with(as.list(c(x, p)), {
    N <- S + E + I + R
    b <- beta * ifelse(t >= 35, 1 - reduction, 1)
    list(c(-b * S * I / N, b * S * I / N - sigma * E, sigma * E - gamma * I, gamma * I,
           sigma * E))   # dernière : cumul des nouveaux cas (E -> I)
  })
}
gamma <- 1 / 2.5; sigma <- 1 / 2   # temps de génération moyen = 2 + 2,5 = 4,5 j
x0 <- c(S = 1e6 - 3, E = 0, I = 3, R = 0, C = 0)
simuler <- function(beta, reduction = 0.61, jours = 0:119) {
  out <- ode(x0, jours, seir, c(beta = beta, sigma = sigma, gamma = gamma,
                                reduction = reduction)) |> as.data.frame()
  c(out$C[1], diff(out$C))
}
beta_vrai <- 2.2 * gamma
resp$seir <- simuler(beta_vrai)
ggplot(resp, aes(date)) +
  geom_col(aes(y = cas), fill = "grey70") +
  geom_line(aes(y = seir), colour = "firebrick", linewidth = 1) +
  labs(y = "Cas quotidiens", subtitle = "Barres : observé ; courbe : SEIR")
# Le SEIR et la simulation par équation de renouvellement ne coïncident pas
# exactement : les durées du SEIR suivent des lois exponentielles, alors que
# l'intervalle sériel simulé suit une loi gamma, plus concentrée. À R0 égal, la
# croissance du SEIR est donc un peu différente.

perte <- function(log_beta) {
  sim <- simuler(exp(log_beta), jours = 0:29)
  sum((log1p(sim) - log1p(resp$cas[1:30]))^2)
}
fit <- optimize(perte, interval = log(c(0.2, 2)))
c(R0_estime = exp(fit$minimum) / gamma, R0_simule = 2.2)
# L'écart résiduel vient de la forme de la distribution des délais : un
# modèle mal spécifié donne un R0 biaisé même avec des données parfaites.

# Exercice 4 ------------------------------------------------------------------
salmo <- read_csv(here::here("donnees", "surveillance_salmonellose.csv"), show_col_types = FALSE) |>
  mutate(t = row_number())
ref <- salmo$annee <= 2020
evaluer <- function(alerte, verite) {
  c(sensibilite = mean(alerte[verite == 1]),
    specificite = mean(!alerte[verite == 0]),
    fausses_alertes_an = sum(alerte & verite == 0) / (length(alerte) / 52))
}
serfling <- function(k) {
  harm <- paste(sprintf("sin(2*pi*%d*t/52) + cos(2*pi*%d*t/52)", 1:k, 1:k), collapse = " + ")
  f <- as.formula(paste("cas ~ t +", harm))
  m <- glm(f, family = quasipoisson, data = salmo[ref, ])
  mu <- predict(m, salmo, type = "response")
  list(seuil = mu + qnorm(0.975) * sqrt(summary(m)$dispersion * mu),
       aic = AIC(glm(f, family = poisson, data = salmo[ref, ])))
}
s1 <- serfling(1); s2 <- serfling(2)
c(aic_1 = s1$aic, aic_2 = s2$aic)
evaluer((salmo$cas > s1$seuil)[!ref], salmo$epidemie_injectee[!ref])

# Exercice 5 ------------------------------------------------------------------
sts_salmo <- sts(observed = salmo$cas, start = c(2018, 1), frequency = 52)
plage <- which(!ref)
verite <- salmo$epidemie_injectee[plage]
debuts <- which(diff(c(0, verite)) == 1)
delai_moyen <- function(alerte) {
  mean(sapply(debuts, function(d) {
    a <- which(alerte[d:min(length(alerte), d + 5)])
    if (length(a) == 0) NA else a[1] - 1
  }), na.rm = TRUE)
}
sapply(c(0.001, 0.01, 0.05), function(a) {
  f <- farringtonFlexible(sts_salmo, control = list(
    range = plage, b = 2, w = 3, noPeriods = 10, weightsThreshold = 2.58,
    pastWeeksNotIncluded = 26, thresholdMethod = "nbPlugin", alpha = a,
    populationOffset = FALSE))
  al <- as.logical(alarms(f))
  c(alpha = a, evaluer(al, verite), delai_moyen_semaines = delai_moyen(al))
}) |> t() |> round(3)
# Maladie grave mais investigation coûteuse : alpha intermédiaire (0,01), à
# ajuster après une période d'essai selon le nombre d'alertes traitables.

# Exercice 6 ------------------------------------------------------------------
source(here::here("palier-3-expert", "projet", "package-episurv", "R", "detection.R"))
res <- detecter_exces(salmo$cas, reference = ref)
identical(res$alerte, as.vector(salmo$cas > s1$seuil))

evaluer_alertes <- function(alerte, verite, periode = 52) {
  stopifnot(is.logical(alerte), length(alerte) == length(verite))
  debuts <- which(diff(c(0, verite)) == 1)
  delais <- vapply(debuts, function(d) {
    fin <- d; while (fin < length(verite) && verite[fin + 1] == 1) fin <- fin + 1
    a <- which(alerte[d:fin]); if (length(a) == 0) NA_real_ else a[1] - 1
  }, numeric(1))
  data.frame(
    sensibilite = mean(alerte[verite == 1]),
    specificite = mean(!alerte[verite == 0]),
    fausses_alertes_par_cycle = sum(alerte & verite == 0) / (length(alerte) / periode),
    epidemies_detectees = mean(!is.na(delais)),
    delai_moyen = mean(delais, na.rm = TRUE)
  )
}
evaluer_alertes(res$alerte[!ref], salmo$epidemie_injectee[!ref])
# Dans le package : ajouter cette fonction dans R/detection.R avec ses balises
# roxygen (@param, @return, @examples, @export) et des tests du type :
#   expect_equal(evaluer_alertes(c(FALSE, TRUE, TRUE), c(0, 1, 1))$sensibilite, 1)


# ############################################################################
# Palier 3 · Expert — J7 — Gros volumes et bases de données
# ############################################################################
# ============================================================================
# 1. Cours — J7-gros-volumes.qmd
# ============================================================================

# Diapositive : Objectifs de la journée --------------------------------------
library(dplyr)
library(data.table)
library(DBI)

# Diapositive : Simuler une base de séjours ----------------------------------
set.seed(2026)
n <- 2e6
sejours <- data.table(
  id_sejour = seq_len(n),
  id_patient = sample(6e5, n, replace = TRUE),
  etablissement = sprintf("ETAB%03d", sample(120, n, replace = TRUE)),
  region = sample(c("Nord", "Sud", "Est", "Ouest", "Centre"), n, replace = TRUE,
                  prob = c(.28, .2, .16, .24, .12)),
  date_entree = as.Date("2022-01-01") + sample(0:1094, n, replace = TRUE),
  age = pmin(105L, as.integer(rgamma(n, shape = 4, scale = 14))),
  sexe = sample(c("F", "H"), n, replace = TRUE),
  diag_principal = sample(c("I21", "I50", "J18", "J44", "N39", "S72", "K35", "C34", "E11", "Z51"),
                          n, replace = TRUE, prob = c(4, 7, 9, 6, 8, 5, 4, 3, 4, 50))
)
sejours[, duree := rpois(n, ifelse(diag_principal %in% c("I50", "S72", "C34"), 9, 4))]
sejours[, deces := rbinom(n, 1, plogis(-6 + 0.05 * age + 1.2 * (diag_principal %in% c("I21", "C34"))))]
format(object.size(sejours), units = "MB")

# Diapositive : Écrire dans DuckDB -------------------------------------------
library(duckdb)
library(dbplyr)   # traduction dplyr -> SQL : show_query(), sql()
fichier_db <- file.path(tempdir(), "sejours.duckdb")
con <- dbConnect(duckdb(), dbdir = fichier_db)
dbWriteTable(con, "sejours", sejours, overwrite = TRUE)
dbListTables(con)

# Diapositive : Interroger en SQL --------------------------------------------
dbGetQuery(con, "
  SELECT region, COUNT(*) AS n, AVG(duree) AS duree_moyenne,
         100.0 * AVG(deces) AS mortalite_pct
  FROM sejours
  GROUP BY region
  ORDER BY n DESC")

# Diapositive : Interroger avec dplyr : `dbplyr` -----------------------------
tbl_sejours <- tbl(con, "sejours")    # aucune donnée chargée : une référence
requete <- tbl_sejours |>
  filter(diag_principal == "I21", age >= 18) |>
  group_by(region, sexe) |>
  summarise(n = n(), age_moyen = mean(age, na.rm = TRUE),
            mortalite = mean(deces, na.rm = TRUE), .groups = "drop") |>
  arrange(region, sexe)
show_query(requete)

# Diapositive : Ramener le résultat dans R -----------------------------------
resultat <- collect(requete)
resultat

# Diapositive : Indicateurs par mois -----------------------------------------
tbl_sejours |>
  mutate(mois = date_trunc("month", date_entree)) |>
  filter(diag_principal == "J18") |>
  count(mois) |>
  arrange(mois) |>
  collect() |>
  head()

# Diapositive : Réhospitalisations à 30 jours : une fonction fenêtre ---------
readmissions <- tbl_sejours |>
  group_by(id_patient) |>
  mutate(prochaine = lead(date_entree, order_by = date_entree)) |>
  ungroup() |>
  mutate(rehosp_30j = !is.na(prochaine) & (prochaine - date_entree) <= 30) |>
  group_by(diag_principal) |>
  summarise(taux_rehosp = mean(as.integer(rehosp_30j), na.rm = TRUE), n = n()) |>
  arrange(desc(taux_rehosp)) |>
  collect()
head(readmissions)

# Diapositive : Parquet : le format colonnes ---------------------------------
library(arrow)
dossier_parquet <- file.path(tempdir(), "sejours_parquet")
write_dataset(sejours, dossier_parquet, partitioning = "region", format = "parquet")
list.files(dossier_parquet, recursive = TRUE)

# Diapositive : Interroger des fichiers Parquet sans tout charger ------------
ds <- open_dataset(dossier_parquet)
ds |>
  filter(region == "Nord", age >= 75) |>
  group_by(diag_principal) |>
  summarise(n = n(), duree_moyenne = mean(duree)) |>
  arrange(desc(n)) |>
  collect() |>
  head()

# Diapositive : DuckDB lit aussi directement le Parquet ----------------------
dbGetQuery(con, sprintf("
  SELECT diag_principal, COUNT(*) AS n
  FROM read_parquet('%s/**/*.parquet', hive_partitioning = true)
  WHERE region = 'Sud'
  GROUP BY diag_principal ORDER BY n DESC LIMIT 3", dossier_parquet))

# Diapositive : Comparer les performances ------------------------------------
bench::mark(
  data.table = sejours[diag_principal == "I50", .(n = .N, duree = mean(duree)), by = region],
  duckdb = dbGetQuery(con, "SELECT region, COUNT(*) AS n, AVG(duree) AS duree FROM sejours
                            WHERE diag_principal = 'I50' GROUP BY region"),
  arrow = open_dataset(dossier_parquet) |> filter(diag_principal == "I50") |>
    group_by(region) |> summarise(n = n(), duree = mean(duree)) |> collect(),
  check = FALSE, iterations = 5
)[, c("expression", "median", "mem_alloc")]

# Diapositive : Se connecter à une base de production ------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# con_pg <- dbConnect(
#   RPostgres::Postgres(),
#   host = Sys.getenv("PG_HOTE"),
#   dbname = Sys.getenv("PG_BASE"),
#   user = Sys.getenv("PG_UTILISATEUR"),
#   password = Sys.getenv("PG_MOT_DE_PASSE")
# )

# Diapositive : Données de santé : règles ------------------------------------
dbDisconnect(con, shutdown = TRUE)


# ============================================================================
# 2. Corrigé des exercices — J7-corrige.R
# ============================================================================

# J7 — Corrigé : gros volumes et bases de données
# Palier 3 · Expert
library(dplyr)
library(data.table)
library(DBI)
library(duckdb)
library(dbplyr)   # window_order()
library(arrow)

# Simulation (identique au cours, en plus petit pour aller vite)
set.seed(2026)
n <- 5e5
sejours <- data.table(
  id_sejour = seq_len(n),
  id_patient = sample(1.5e5, n, replace = TRUE),
  etablissement = sprintf("ETAB%03d", sample(120, n, replace = TRUE)),
  date_entree = as.Date("2022-01-01") + sample(0:1094, n, replace = TRUE),
  age = pmin(105L, as.integer(rgamma(n, shape = 4, scale = 14))),
  sexe = sample(c("F", "H"), n, replace = TRUE),
  diag_principal = sample(c("I21", "I50", "J18", "J44", "N39", "S72", "K35", "C34", "E11", "Z51"),
                          n, replace = TRUE, prob = c(4, 7, 9, 6, 8, 5, 4, 3, 4, 50))
)
sejours[, duree := rpois(n, ifelse(diag_principal %in% c("I50", "S72", "C34"), 9, 4))]
sejours[, deces := rbinom(n, 1, plogis(-6 + 0.05 * age + 1.2 * (diag_principal %in% c("I21", "C34")) +
                                         0.5 * (etablissement %in% c("ETAB007", "ETAB042"))))]

# Exercice 1 ------------------------------------------------------------------
con <- dbConnect(duckdb(), dbdir = file.path(tempdir(), "ex_sejours.duckdb"))
dbWriteTable(con, "sejours", sejours, overwrite = TRUE)
dbGetQuery(con, "
  SELECT etablissement, COUNT(*) AS n, AVG(duree) AS dms, AVG(deces) AS mortalite
  FROM sejours GROUP BY etablissement ORDER BY n DESC LIMIT 10")
t <- tbl(con, "sejours")
top <- t |>
  group_by(etablissement) |>
  summarise(n = n(), dms = mean(duree, na.rm = TRUE), mortalite = mean(deces, na.rm = TRUE)) |>
  slice_max(n, n = 10)
show_query(top)
collect(top)

# Exercice 2 ------------------------------------------------------------------
idm <- t |>
  filter(diag_principal == "I21") |>
  mutate(classe_age = case_when(age < 50 ~ "<50", age < 65 ~ "50-64",
                                age < 80 ~ "65-79", TRUE ~ "80+"))
taux_ref <- idm |>
  group_by(classe_age, sexe) |>
  summarise(taux_ref = mean(deces, na.rm = TRUE), .groups = "drop")
smr <- idm |>
  left_join(taux_ref, by = c("classe_age", "sexe")) |>
  group_by(etablissement) |>
  summarise(n = n(), observes = sum(deces, na.rm = TRUE), attendus = sum(taux_ref, na.rm = TRUE)) |>
  collect() |>
  mutate(smr = observes / attendus)
smr$ic_bas <- mapply(\(o, e) poisson.test(o, e)$conf.int[1], smr$observes, smr$attendus)
smr$ic_haut <- mapply(\(o, e) poisson.test(o, e)$conf.int[2], smr$observes, smr$attendus)
smr |> filter(ic_bas > 1) |> arrange(desc(smr))
# ETAB007 et ETAB042 (surmortalité simulée) doivent apparaître.

# Exercice 3 ------------------------------------------------------------------
sejours[, annee := as.integer(format(date_entree, "%Y"))]
dossier_pq <- file.path(tempdir(), "sejours_annee")
write_dataset(sejours, dossier_pq, partitioning = "annee", format = "parquet")
csv <- file.path(tempdir(), "sejours.csv")
fwrite(sejours, csv)
c(parquet_Mo = sum(file.size(list.files(dossier_pq, recursive = TRUE, full.names = TRUE))) / 1e6,
  csv_Mo = file.size(csv) / 1e6)
bench::mark(
  parquet = open_dataset(dossier_pq) |> filter(annee == 2024) |> count(diag_principal) |> collect(),
  csv = readr::read_csv(csv, show_col_types = FALSE) |> filter(annee == 2024) |> count(diag_principal),
  check = FALSE, iterations = 2
)[, c("expression", "median", "mem_alloc")]

# Exercice 4 ------------------------------------------------------------------
parcours <- t |>
  group_by(id_patient) |>
  window_order(date_entree) |>
  mutate(rang = row_number(),
         delai = lead(date_entree) - date_entree) |>
  ungroup()
rehosp <- parcours |>
  filter(rang == 1) |>
  group_by(diag_principal) |>
  summarise(n = n(), rehosp_30j = sum(as.integer(!is.na(delai) & delai <= 30), na.rm = TRUE)) |>
  collect() |>
  mutate(pct = ifelse(n < 11 | rehosp_30j < 11, NA, round(100 * rehosp_30j / n, 1)),
         rehosp_30j = ifelse(rehosp_30j < 11, NA, rehosp_30j)) |>
  arrange(desc(pct))
rehosp

dbDisconnect(con, shutdown = TRUE)


# ############################################################################
# Palier 3 · Expert — J8 — Inférence causale et apprentissage automatique
# ############################################################################
# ============================================================================
# 1. Cours — J8-causalite-apprentissage.qmd
# ============================================================================

# Diapositive : Expliquer ou prédire ? ---------------------------------------
library(dplyr)
library(readr)
library(ggplot2)
library(broom)
patients <- read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE) |>
  filter(!is.na(tabac), !is.na(imc)) |>
  mutate(fumeur = as.integer(tabac == "Actuel"),
         sexe = factor(sexe), activite_physique = factor(activite_physique))

# Diapositive : Les graphes acycliques orientés (DAG) ------------------------
library(dagitty)
dag <- dagitty("dag {
  tabac -> evenement_cv
  tabac -> pas -> evenement_cv
  age -> tabac ; age -> pas ; age -> evenement_cv ; age -> diabete
  sexe -> tabac ; sexe -> evenement_cv
  activite -> imc -> diabete -> evenement_cv
  activite -> tabac
  imc -> pas
}")
exposures(dag) <- "tabac"; outcomes(dag) <- "evenement_cv"
adjustmentSets(dag, effect = "total")

# Diapositive : Visualiser le DAG --------------------------------------------
library(ggdag)
ggdag_adjustment_set(tidy_dagitty(dag, seed = 3), shadow = TRUE) +
  theme_dag() + theme(legend.position = "bottom")

# Diapositive : G-computation (standardisation) ------------------------------
library(marginaleffects)
m <- glm(evenement_cv ~ fumeur + age + sexe + activite_physique, data = patients,
         family = binomial)
avg_comparisons(m, variables = "fumeur")                          # différence de risques
avg_comparisons(m, variables = "fumeur", comparison = "ratio")    # rapport de risques

# Diapositive : Appariement sur le score de propension -----------------------
library(MatchIt)
appariement <- matchit(fumeur ~ age + sexe + activite_physique, data = patients,
                       method = "nearest", distance = "glm", ratio = 2, caliper = 0.1)
summary(appariement)$sum.matched[, c("Means Treated", "Means Control", "Std. Mean Diff.")]

apparies <- match.data(appariement)
glm(evenement_cv ~ fumeur, data = apparies, family = quasibinomial, weights = weights) |>
  tidy(exponentiate = TRUE, conf.int = TRUE) |> filter(term == "fumeur")

# Diapositive : Pondération et diagnostic d'équilibre ------------------------
library(WeightIt)
library(cobalt)
w <- weightit(fumeur ~ age + sexe + activite_physique, data = patients,
              method = "glm", estimand = "ATE", stabilize = TRUE)
summary(w)$effective.sample.size
bal.tab(w, stats = c("m", "ks"), thresholds = c(m = 0.1))

# Diapositive : Graphique d'équilibre (love plot) ----------------------------
love.plot(w, thresholds = c(m = 0.1), abs = TRUE, var.order = "unadjusted",
          title = "Équilibre des covariables avant et après pondération")

# Diapositive : Estimer l'effet après pondération ----------------------------
library(survival)
coxph(Surv(delai_suivi_jours, evenement_cv) ~ fumeur, data = patients,
      weights = w$weights, robust = TRUE) |>
  tidy(exponentiate = TRUE, conf.int = TRUE)

# Diapositive : Sensibilité à la confusion non mesurée : E-value -------------
evalue_hr <- function(est, lo, hi, rare = FALSE) {
  vers_rr <- function(hr) if (rare) hr else (1 - 0.5^sqrt(hr)) / (1 - 0.5^sqrt(1 / hr))
  e <- function(rr) {
    rr <- ifelse(rr < 1, 1 / rr, rr)        # effet protecteur : on inverse
    rr + sqrt(rr * (rr - 1))
  }
  # borne de l'IC la plus proche de 1 ; si l'IC contient 1, l'E-value vaut 1
  borne <- if (lo <= 1 && hi >= 1) 1 else if (est > 1) lo else hi
  c(point = e(vers_rr(est)), ic = if (borne == 1) 1 else e(vers_rr(borne)))
}
evalue_hr(est = 1.6, lo = 1.2, hi = 2.1)

# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# library(EValue)
# evalues.HR(est = 1.6, lo = 1.2, hi = 2.1, rare = FALSE)

# Diapositive : Séparer et préparer ------------------------------------------
library(tidymodels)
tidymodels_prefer()
d <- patients |>
  mutate(evenement = factor(evenement_cv, 0:1, c("non", "oui")),
         tabac = factor(tabac), region = factor(region)) |>
  select(evenement, age, sexe, region, imc, pas, cholesterol, diabete, tabac, activite_physique)
set.seed(2026)
decoupe <- initial_split(d, prop = 0.75, strata = evenement)
apprentissage <- training(decoupe); test <- testing(decoupe)
plis <- vfold_cv(apprentissage, v = 5, strata = evenement)

recette <- recipe(evenement ~ ., data = apprentissage) |>
  step_impute_median(all_numeric_predictors()) |>
  step_dummy(all_nominal_predictors()) |>
  step_normalize(all_numeric_predictors())

# Diapositive : Trois modèles ------------------------------------------------
logistique <- logistic_reg() |> set_engine("glm")
lasso <- logistic_reg(penalty = tune(), mixture = 1) |> set_engine("glmnet")
foret <- rand_forest(mtry = tune(), min_n = tune(), trees = 500) |>
  set_engine("ranger") |> set_mode("classification")

modeles <- workflow_set(preproc = list(base = recette),
                        models = list(logistique = logistique, lasso = lasso, foret = foret))

# Diapositive : Validation croisée -------------------------------------------
set.seed(1)
resultats <- modeles |>
  workflow_map("tune_grid", resamples = plis, grid = 10,
               metrics = metric_set(roc_auc, brier_class), verbose = FALSE)
rank_results(resultats, rank_metric = "roc_auc", select_best = TRUE) |>
  select(wflow_id, .metric, mean, std_err)

# Diapositive : Évaluer sur le jeu de test -----------------------------------
meilleur <- extract_workflow_set_result(resultats, "base_lasso") |>
  select_best(metric = "roc_auc")
final <- resultats |>
  extract_workflow("base_lasso") |>
  finalize_workflow(meilleur) |>
  last_fit(decoupe, metrics = metric_set(roc_auc, brier_class))
collect_metrics(final)

# Diapositive : Calibration --------------------------------------------------
collect_predictions(final) |>
  mutate(decile = ntile(.pred_oui, 10)) |>
  group_by(decile) |>
  summarise(predit = mean(.pred_oui), observe = mean(evenement == "oui")) |>
  ggplot(aes(predit, observe)) +
  geom_abline(linetype = "dashed") + geom_point(size = 3) + geom_line() +
  coord_equal(xlim = c(0, 0.7), ylim = c(0, 0.7)) +
  labs(x = "Risque prédit", y = "Proportion observée", title = "Calibration sur le jeu de test")

# Diapositive : Interpréter un modèle ----------------------------------------
final |>
  extract_fit_parsnip() |>
  tidy() |>
  filter(term != "(Intercept)", estimate != 0) |>
  arrange(desc(abs(estimate)))


# ============================================================================
# 2. Corrigé des exercices — J8-corrige.R
# ============================================================================

# J8 — Corrigé : inférence causale et apprentissage automatique
# Palier 3 · Expert
library(dplyr)
library(readr)
library(ggplot2)
library(broom)
library(survival)
library(dagitty)
library(marginaleffects)
library(MatchIt)
library(WeightIt)
library(cobalt)
library(tidymodels)
tidymodels_prefer()

patients <- read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE) |>
  filter(!is.na(tabac), !is.na(imc)) |>
  mutate(ap_elevee = as.integer(activite_physique == "Elevee"),
         sexe = factor(sexe), tabac = factor(tabac))

# Exercice 1 ------------------------------------------------------------------
dag <- dagitty("dag {
  activite -> imc -> diabete -> evenement
  imc -> pas -> evenement
  activite -> evenement
  activite -> tabac -> evenement
  age -> activite ; age -> evenement ; age -> pas ; age -> diabete
  sexe -> activite ; sexe -> tabac ; sexe -> evenement
}")
exposures(dag) <- "activite"; outcomes(dag) <- "evenement"
adjustmentSets(dag, effect = "total")
# L'IMC est un médiateur (activité -> IMC -> diabète -> événement) : l'ajuster
# retirerait une partie de l'effet que l'on veut estimer.
implications <- impliedConditionalIndependencies(dag)
head(implications)
# Exemple : le sexe est indépendant de l'IMC conditionnellement à l'activité
cor.test(patients$imc, as.numeric(patients$sexe == "H"))

# Exercice 2 ------------------------------------------------------------------
m <- glm(evenement_cv ~ ap_elevee + age + sexe, data = patients, family = binomial)
avg_comparisons(m, variables = "ap_elevee")
avg_comparisons(m, variables = "ap_elevee", comparison = "ratio")
exp(coef(m)["ap_elevee"])
# L'OR est conditionnel (à âge et sexe fixés) et non collapsible ; la
# g-computation donne un effet marginal moyen sur la population, en différence
# ou en rapport de risques.

# Exercice 3 ------------------------------------------------------------------
w <- weightit(ap_elevee ~ age + sexe, data = patients, method = "glm",
              estimand = "ATE", stabilize = TRUE)
bal.tab(w, thresholds = c(m = 0.1))
hr <- coxph(Surv(delai_suivi_jours, evenement_cv) ~ ap_elevee, data = patients,
            weights = w$weights, robust = TRUE) |>
  tidy(exponentiate = TRUE, conf.int = TRUE)
hr
# E-value (VanderWeele et Ding) : HR converti en RR car l'événement n'est pas rare
evalue_hr <- function(est, lo, hi, rare = FALSE) {
  vers_rr <- function(hr) if (rare) hr else (1 - 0.5^sqrt(hr)) / (1 - 0.5^sqrt(1 / hr))
  e <- function(rr) {
    rr <- ifelse(rr < 1, 1 / rr, rr)
    rr + sqrt(rr * (rr - 1))
  }
  borne <- if (lo <= 1 && hi >= 1) 1 else if (est > 1) lo else hi
  c(point = e(vers_rr(est)), ic = if (borne == 1) 1 else e(vers_rr(borne)))
}
evalue_hr(hr$estimate, hr$conf.low, hr$conf.high)
# Équivalent avec le package : EValue::evalues.HR(est, lo, hi, rare = FALSE)

app <- matchit(ap_elevee ~ age + sexe, data = patients, method = "nearest", ratio = 2)
hr_app <- coxph(Surv(delai_suivi_jours, evenement_cv) ~ ap_elevee, data = match.data(app),
                weights = weights, robust = TRUE) |> tidy(exponentiate = TRUE, conf.int = TRUE)
rbind(appariement = hr_app[, c("estimate", "conf.low", "conf.high")],
      ponderation = hr[, c("estimate", "conf.low", "conf.high")])

# Exercice 4 ------------------------------------------------------------------
d <- patients |>
  mutate(evenement = factor(evenement_cv, 0:1, c("non", "oui")),
         region = factor(region), activite_physique = factor(activite_physique)) |>
  select(evenement, age, sexe, region, imc, pas, cholesterol, diabete, tabac, activite_physique)
set.seed(2026)
decoupe <- initial_split(d, prop = 0.75, strata = evenement)
plis <- vfold_cv(training(decoupe), v = 10, strata = evenement)
recette <- recipe(evenement ~ ., data = training(decoupe)) |>
  step_impute_median(all_numeric_predictors()) |>
  step_dummy(all_nominal_predictors()) |>
  step_interact(~ age:starts_with("sexe_")) |>
  step_normalize(all_numeric_predictors())
ws <- workflow_set(
  preproc = list(r = recette),
  models = list(
    logistique = logistic_reg(),
    lasso = logistic_reg(penalty = tune(), mixture = 1) |> set_engine("glmnet"),
    foret = rand_forest(mtry = tune(), min_n = tune(), trees = 500) |>
      set_engine("ranger", importance = "permutation") |> set_mode("classification")
  )
)
set.seed(3)
res <- workflow_map(ws, "tune_grid", resamples = plis, grid = 8,
                    metrics = metric_set(roc_auc, brier_class), verbose = FALSE)
rank_results(res, rank_metric = "roc_auc", select_best = TRUE) |>
  select(wflow_id, .metric, mean, std_err)

# Exercice 5 ------------------------------------------------------------------
meilleur_id <- rank_results(res, rank_metric = "roc_auc", select_best = TRUE)$wflow_id[1]
param <- extract_workflow_set_result(res, meilleur_id) |> select_best(metric = "roc_auc")
final <- extract_workflow(res, meilleur_id) |>
  finalize_workflow(param) |>
  last_fit(decoupe, metrics = metric_set(roc_auc, brier_class))
collect_metrics(final)
pred <- collect_predictions(final)
set.seed(4)
boot_auc <- replicate(500, {
  i <- sample(nrow(pred), replace = TRUE)
  roc_auc_vec(pred$evenement[i], pred$.pred_oui[i], event_level = "second")
})
quantile(boot_auc, c(0.025, 0.975))
pred |> roc_curve(evenement, .pred_oui, event_level = "second") |> autoplot()
pred |>
  mutate(decile = ntile(.pred_oui, 10)) |>
  group_by(decile) |>
  summarise(predit = mean(.pred_oui), observe = mean(evenement == "oui")) |>
  ggplot(aes(predit, observe)) + geom_abline(linetype = "dashed") + geom_point() + geom_line()

foret_final <- extract_workflow(res, "r_foret") |>
  finalize_workflow(extract_workflow_set_result(res, "r_foret") |> select_best(metric = "roc_auc")) |>
  fit(training(decoupe))
imp <- extract_fit_engine(foret_final)$variable.importance
head(sort(imp, decreasing = TRUE), 5)
# Limites : événement traité en binaire malgré la censure (un modèle de survie
# serait plus juste) ; validation interne seulement ; données simulées sur une
# seule population, à valider sur une cohorte externe avant tout usage.

