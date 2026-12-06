# ============================================================================
# Palier 3 · Expert — J4 — Modèles avancés
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-3-expert/cours/J4-modeles-avances.qmd
#   palier-3-expert/corriges/J4-corrige.R
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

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

