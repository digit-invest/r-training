# ============================================================================
# Palier 2 · Intermédiaire — J5 — Rapports reproductibles avec Quarto
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-2-intermediaire/cours/J5-rapports.qmd
#   palier-2-intermediaire/corriges/J5-corrige.qmd
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

# ============================================================================
# 1. Cours — J5-rapports.qmd
# ============================================================================

# Diapositive : Tableaux -----------------------------------------------------
library(dplyr)
patients <- readr::read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE)
patients |>
  group_by(region) |>
  summarise(n = n(), `Âge moyen` = mean(age), `Diabète (%)` = 100 * mean(diabete)) |>
  knitr::kable(digits = 1, caption = "Caractéristiques par région")


# ============================================================================
# 2. Corrigé des exercices — J5-corrige.qmd
# ============================================================================

library(dplyr)
library(ggplot2)
patients <- readr::read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE)
if (params$region != "Toutes") patients <- filter(patients, region == params$region)

# Section : Population -------------------------------------------------------
patients |>
  group_by(Sexe = sexe) |>
  summarise(
    N = n(),
    `Âge moyen` = mean(age),
    `PAS moyenne` = mean(pas),
    `Diabète (%)` = 100 * mean(diabete),
    `Événement CV (%)` = 100 * mean(evenement_cv)
  ) |>
  knitr::kable(digits = 1)

ggplot(patients, aes(age, pas, colour = sexe)) +
  geom_point(alpha = 0.4) +
  geom_smooth(method = "lm", formula = y ~ x) +
  labs(x = "Âge (années)", y = "PAS (mmHg)", colour = "Sexe") +
  theme_minimal()

