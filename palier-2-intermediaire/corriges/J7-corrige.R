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
