# ============================================================================
# Palier 2 · Intermédiaire — J3 — Modèles de régression
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-2-intermediaire/cours/J3-regression.qmd
#   palier-2-intermediaire/corriges/J3-corrige.R
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

# ============================================================================
# 1. Cours — J3-regression.qmd
# ============================================================================

# Diapositive : Objectifs de la journée --------------------------------------
library(dplyr)
library(readr)
library(broom)
library(ggplot2)
patients <- read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE) |>
  mutate(tabac = factor(tabac, levels = c("Jamais", "Ancien", "Actuel")),
         sexe = factor(sexe, levels = c("F", "H")))

# Diapositive : Régression linéaire simple -----------------------------------
m1 <- lm(pas ~ age, data = patients)
summary(m1)

# Diapositive : Régression linéaire multiple ---------------------------------
m2 <- lm(pas ~ age + sexe + imc + diabete + tabac, data = patients)
tidy(m2, conf.int = TRUE) |> mutate(across(where(is.numeric), \(x) round(x, 3)))

# Diapositive : Variables catégorielles --------------------------------------
# Les deux modèles doivent être ajustés sur les mêmes observations
m2_reduit <- lm(pas ~ age + sexe + imc + diabete, data = model.frame(m2))
anova(m2_reduit, m2)

# Diapositive : Diagnostic ---------------------------------------------------
par(mfrow = c(2, 2))
plot(m2)

# Diapositive : Qualité d'ajustement -----------------------------------------
glance(m2) |> select(r.squared, adj.r.squared, AIC, nobs)

# Diapositive : Régression logistique ----------------------------------------
m3 <- glm(diabete ~ age + sexe + imc, data = patients, family = binomial)
tidy(m3, exponentiate = TRUE, conf.int = TRUE)

# Diapositive : Interaction --------------------------------------------------
m4 <- lm(pas ~ age * sexe, data = patients)
tidy(m4)

# Diapositive : Prédictions --------------------------------------------------
nouveaux <- data.frame(age = c(50, 70), sexe = factor(c("F", "H"), levels = c("F", "H")),
                       imc = c(24, 31))
predict(m3, newdata = nouveaux, type = "response")   # probabilités

# Diapositive : Visualiser un modèle -----------------------------------------
augment(m1) |>
  ggplot(aes(age, pas)) +
  geom_point(alpha = 0.3) +
  geom_line(aes(y = .fitted), colour = "red", linewidth = 1)


# ============================================================================
# 2. Corrigé des exercices — J3-corrige.R
# ============================================================================

# J3 — Corrigé : modèles de régression
# Palier 2 · Intermédiaire
library(dplyr)
library(readr)
library(broom)
library(ggplot2)

patients <- read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE) |>
  mutate(
    sexe = factor(sexe, levels = c("F", "H")),
    tabac = factor(tabac, levels = c("Jamais", "Ancien", "Actuel")),
    activite_physique = factor(activite_physique, levels = c("Faible", "Moderee", "Elevee")),
    hta = as.integer(pas >= 140),
    age10 = age / 10
  )

# Exercice 1 ------------------------------------------------------------------
m1 <- lm(pas ~ imc, data = patients)
tidy(m1, conf.int = TRUE)
# Chaque point d'IMC supplémentaire est associé à une PAS plus élevée d'environ
# 1 mmHg (voir l'estimation et son IC).
ggplot(patients, aes(imc, pas)) +
  geom_point(alpha = 0.3, na.rm = TRUE) +
  geom_smooth(method = "lm", formula = y ~ x, na.rm = TRUE)

# Exercice 2 ------------------------------------------------------------------
m2 <- lm(pas ~ age + sexe + imc + diabete + tabac + activite_physique, data = patients)
tidy(m2, conf.int = TRUE) |> mutate(across(where(is.numeric), \(x) round(x, 2)))

# Comparer des modèles emboîtés ajustés sur les MÊMES observations
donnees_cc <- model.frame(m2)
m2_sans_ap <- lm(pas ~ age + sexe + imc + diabete + tabac, data = donnees_cc)
anova(m2_sans_ap, m2)

par(mfrow = c(2, 2)); plot(m2); par(mfrow = c(1, 1))

# Exercice 3 ------------------------------------------------------------------
m3 <- glm(hta ~ age10 + sexe + imc + diabete, data = patients, family = binomial)
tidy(m3, exponentiate = TRUE, conf.int = TRUE)
exp(coef(m3)["age10"])        # OR pour 10 ans d'âge
exp(5 * coef(m3)["imc"])      # OR pour 5 points d'IMC
exp(5 * confint.default(m3)["imc", ])   # IC (Wald) correspondant

# Exercice 4 ------------------------------------------------------------------
m4 <- lm(pas ~ age + imc + diabete * sexe, data = patients)
tidy(m4, conf.int = TRUE)
# Le terme diabete:sexeH estime la différence d'effet du diabète entre hommes
# et femmes. Ici l'IC contient 0 : pas d'argument pour une modification d'effet.

# Exercice 5 ------------------------------------------------------------------
pred <- augment(m3, type.predict = "response") |>
  select(hta, .fitted)

calib <- pred |>
  mutate(decile = ntile(.fitted, 10)) |>
  group_by(decile) |>
  summarise(predit = mean(.fitted), observe = mean(hta), n = n())
calib

ggplot(calib, aes(predit, observe)) +
  geom_abline(linetype = "dashed") +
  geom_point(size = 3) + geom_line() +
  coord_equal(xlim = c(0, 1), ylim = c(0, 1)) +
  labs(x = "Probabilité prédite", y = "Proportion observée",
       title = "Courbe de calibration")

p1 <- pred$.fitted[pred$hta == 1]
p0 <- pred$.fitted[pred$hta == 0]
auc <- mean(outer(p1, p0, ">") + 0.5 * outer(p1, p0, "=="))
auc
# Même résultat via la statistique de Mann-Whitney :
unname(wilcox.test(p1, p0)$statistic / (length(p1) * length(p0)))

