# ============================================================================
# Palier 3 · Expert — J8 — Inférence causale et apprentissage automatique
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-3-expert/cours/J8-causalite-apprentissage.qmd
#   palier-3-expert/corriges/J8-corrige.R
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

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

