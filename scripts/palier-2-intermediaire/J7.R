# ============================================================================
# Palier 2 · Intermédiaire — J7 — Enquêtes, cas-témoins et tests diagnostiques
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-2-intermediaire/cours/J7-methodes-complementaires.qmd
#   palier-2-intermediaire/corriges/J7-corrige.R
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

# ============================================================================
# 1. Cours — J7-methodes-complementaires.qmd
# ============================================================================

# Diapositive : Objectifs de la journée --------------------------------------
library(dplyr)
library(readr)
library(broom)
library(survival)
lire <- function(f) read_csv(here::here("donnees", f), show_col_types = FALSE)

# Diapositive : Les données --------------------------------------------------
enq <- lire("enquete_ponderee.csv")
enq |> group_by(region) |> summarise(n = n(), poids = first(poids), obesite = mean(obesite))

# Diapositive : Déclarer le plan de sondage ----------------------------------
library(survey)
plan <- svydesign(ids = ~ commune, strata = ~ region, weights = ~ poids, data = enq)
plan

# Diapositive : Estimer une prévalence ---------------------------------------
naif <- binom.test(sum(enq$obesite), nrow(enq))
pondere <- svyciprop(~ obesite, plan, method = "logit")
data.frame(
  methode = c("Sans poids ni plan", "Plan de sondage"),
  prevalence = c(naif$estimate, coef(pondere)),
  ic_bas = c(naif$conf.int[1], confint(pondere)[1]),
  ic_haut = c(naif$conf.int[2], confint(pondere)[2])
) |> mutate(across(where(is.numeric), \(x) round(100 * x, 1)))

# Diapositive : Par sous-groupe et effet de plan -----------------------------
svyby(~ obesite, ~ sexe, plan, svymean)
svymean(~ obesite, plan, deff = TRUE)

# Diapositive : Régression pondérée ------------------------------------------
svyglm(renoncement_soins ~ obesite + age + sexe, design = plan, family = quasibinomial) |>
  tidy(exponentiate = TRUE, conf.int = TRUE)

# Diapositive : Odds ratio ou risque relatif ? -------------------------------
epi <- lire("epidemie_gastro.csv")
or <- glm(malade ~ mousse_chocolat, data = epi, family = binomial) |>
  tidy(exponentiate = TRUE) |> filter(term == "mousse_chocolat")
rr_brut <- with(epi, mean(malade[mousse_chocolat == 1]) / mean(malade[mousse_chocolat == 0]))
c(OR = or$estimate, RR = rr_brut)

# Diapositive : Régression log-binomiale -------------------------------------
lb <- glm(malade ~ mousse_chocolat + salade_composee + poulet_basquaise, data = epi,
          family = binomial(link = "log"))
tidy(lb, exponentiate = TRUE, conf.int = TRUE)

# Diapositive : Poisson robuste (Zou, 2004) ----------------------------------
library(sandwich)
library(lmtest)
pr <- glm(malade ~ mousse_chocolat + salade_composee + poulet_basquaise, data = epi,
          family = poisson)
coeftest(pr, vcov = vcovHC(pr, type = "HC0")) |>
  tidy(conf.int = TRUE) |>
  mutate(rr = exp(estimate), ic_bas = exp(conf.low), ic_haut = exp(conf.high)) |>
  select(term, rr, ic_bas, ic_haut, p.value)

# Diapositive : Le principe --------------------------------------------------
ct <- lire("cas_temoins_apparies.csv")
head(ct, 8)

# Diapositive : Régression logistique conditionnelle -------------------------
clr <- clogit(cas ~ tour_2km + tabac + diabete + strata(paire), data = ct)
tidy(clr, exponentiate = TRUE, conf.int = TRUE)

# Diapositive : Erreur à éviter ----------------------------------------------
glm(cas ~ tour_2km + tabac + diabete, data = ct, family = binomial) |>
  tidy(exponentiate = TRUE) |> filter(term == "tour_2km")

# Diapositive : Le tableau 2 × 2 ---------------------------------------------
td <- lire("test_diagnostique.csv")
tab <- table(Test = factor(td$test_positif, 1:0, c("Positif", "Négatif")),
             PCR = factor(td$pcr, 1:0, c("Malade", "Non malade")))
tab

# Diapositive : Calcul avec IC -----------------------------------------------
library(epiR)
epi.tests(tab, conf.level = 0.95, method = "exact")

# Diapositive : Valeurs prédictives et prévalence ----------------------------
se <- tab[1, 1] / sum(tab[, 1]); sp <- tab[2, 2] / sum(tab[, 2])
prev <- c(0.01, 0.05, 0.25, 0.5)
data.frame(prevalence = prev,
           VPP = se * prev / (se * prev + (1 - sp) * (1 - prev)),
           VPN = sp * (1 - prev) / (sp * (1 - prev) + (1 - se) * prev)) |>
  mutate(across(everything(), \(x) round(x, 3)))

# Diapositive : Courbe ROC et choix du seuil ---------------------------------
library(pROC)
roc_obj <- roc(td$pcr, td$score_rapide, quiet = TRUE)
auc(roc_obj); ci.auc(roc_obj)
coords(roc_obj, "best", best.method = "youden", ret = c("threshold", "sensitivity", "specificity"))

plot(roc_obj, print.auc = TRUE, legacy.axes = TRUE)

# Diapositive : Avec `pwr` ---------------------------------------------------
library(pwr)
# Comparer deux proportions : 20 % contre 30 %
pwr.2p.test(h = ES.h(0.30, 0.20), sig.level = 0.05, power = 0.8)
# Comparer deux moyennes : 5 mmHg de différence de PAS, écart-type 15
pwr.t.test(d = 5 / 15, sig.level = 0.05, power = 0.9)

# Diapositive : Avec R de base -----------------------------------------------
power.prop.test(p1 = 0.20, p2 = 0.30, power = 0.8)$n
power.t.test(delta = 5, sd = 15, power = 0.9)$n


# ============================================================================
# 2. Corrigé des exercices — J7-corrige.R
# ============================================================================

# J7 — Corrigé : enquêtes, cas-témoins et tests diagnostiques
# Palier 2 · Intermédiaire
library(dplyr)
library(readr)
library(broom)
library(survival)
library(survey)
library(sandwich)
library(lmtest)
library(epiR)
library(pROC)
library(pwr)
lire <- function(f) read_csv(here::here("donnees", f), show_col_types = FALSE)

# Exercice 1 ------------------------------------------------------------------
enq <- lire("enquete_ponderee.csv")
plan <- svydesign(ids = ~ commune, strata = ~ region, weights = ~ poids, data = enq)
p <- svyciprop(~ obesite, plan, method = "logit")
c(estimation = coef(p), confint(p))
mean(enq$obesite)        # sans poids : sous-estime (le Nord, plus touché, est sous-représenté)
svyby(~ obesite, ~ region, plan, svyciprop, vartype = "ci", method = "logit")

d <- svymean(~ obesite, plan, deff = TRUE)
deff <- attr(d, "deff")[1, 1]
deff
nrow(enq) / deff         # taille équivalente d'un sondage aléatoire simple

svyglm(renoncement_soins ~ obesite + age + sexe, design = plan, family = quasibinomial) |>
  tidy(exponentiate = TRUE, conf.int = TRUE)

# Exercice 2 ------------------------------------------------------------------
pat <- lire("patients.csv") |>
  mutate(fumeur = as.integer(tabac == "Actuel")) |>
  filter(!is.na(fumeur))
f <- evenement_cv ~ fumeur + age + sexe
or <- glm(f, data = pat, family = binomial)
lb <- suppressWarnings(glm(f, data = pat, family = binomial(link = "log"),
                          start = c(log(mean(pat$evenement_cv)), 0, 0, 0)))
c(convergence = lb$converged, proba_max = max(fitted(lb)))
# La log-binomiale ne converge pas : chez les patients les plus âgés, la
# probabilité prédite atteint 1 (frontière de l'espace des paramètres).
# Son estimation n'est pas fiable ici : on retient le Poisson robuste.
pr <- glm(f, data = pat, family = poisson)
pr_rob <- coeftest(pr, vcov = vcovHC(pr, type = "HC0"))
rbind(
  OR_logistique = exp(c(coef(or)["fumeur"], confint.default(or)["fumeur", ])),
  RR_log_binomiale = exp(c(coef(lb)["fumeur"], confint.default(lb)["fumeur", ])),
  RR_poisson_robuste = exp(c(pr_rob["fumeur", 1],
                             pr_rob["fumeur", 1] + c(-1.96, 1.96) * pr_rob["fumeur", 2]))
) |> round(2)
# Avec un événement fréquent (25 %), la cote s'éloigne de la probabilité :
# l'OR (1,85) exagère l'association par rapport au RR (1,47, Poisson robuste).

# Exercice 3 ------------------------------------------------------------------
ct <- lire("cas_temoins_apparies.csv")
ct |> group_by(cas) |> summarise(n = n(), expose_pct = 100 * mean(tour_2km))
clogit(cas ~ tour_2km + strata(paire), data = ct) |> tidy(exponentiate = TRUE, conf.int = TRUE)
ajuste <- clogit(cas ~ tour_2km + tabac + diabete + strata(paire), data = ct)
tidy(ajuste, exponentiate = TRUE, conf.int = TRUE)
glm(cas ~ tour_2km + tabac + diabete, data = ct, family = binomial) |>
  tidy(exponentiate = TRUE, conf.int = TRUE)
# L'âge est (presque) identique dans chaque groupe apparié : la vraisemblance
# conditionnelle n'apporte aucune information sur son effet. L'appariement a
# déjà contrôlé ce facteur.

# Exercice 4 ------------------------------------------------------------------
td <- lire("test_diagnostique.csv")
tab <- table(Test = factor(td$test_positif, 1:0), PCR = factor(td$pcr, 1:0))
perf <- epi.tests(tab, conf.level = 0.95, method = "exact")
perf
roc_obj <- roc(td$pcr, td$score_rapide, quiet = TRUE)
ci.auc(roc_obj)
plot(roc_obj, print.auc = TRUE, legacy.axes = TRUE)
coords(roc_obj, "best", best.method = "youden",
       ret = c("threshold", "sensitivity", "specificity"))
seuils <- coords(roc_obj, "all", ret = c("threshold", "sensitivity", "specificity"))
seuils |> filter(sensitivity >= 0.95) |> slice_max(specificity, n = 1)

se <- mean(td$test_positif[td$pcr == 1]); sp <- mean(td$test_positif[td$pcr == 0] == 0)
prev <- 0.02
se * prev / (se * prev + (1 - sp) * (1 - prev))     # VPP à 2 % de prévalence

# Exercice 5 ------------------------------------------------------------------
ceiling(power.t.test(delta = 8, sd = 16, power = 0.9)$n)
n_simple <- ceiling(pwr.2p.test(h = ES.h(0.20, 0.15), power = 0.8)$n)
n_simple
ceiling(n_simple * 1.8 / (1 - 0.15))   # effet de plan et non-réponse

