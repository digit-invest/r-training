# ============================================================================
# Palier 2 · Intermédiaire — Projet de synthèse
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-2-intermediaire/projet/projet-intermediaire-corrige.qmd
#
# Ces fichiers sont faits pour être utilisés séparément, à leur place dans le
# dépôt : ce récapitulatif sert à les lire d'un bloc, pas à être exécuté tel quel.
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

# ============================================================================
# Fichier palier-2-intermediaire/projet/projet-intermediaire-corrige.qmd
# ============================================================================

library(dplyr)
library(tidyr)
library(ggplot2)
library(lubridate)
library(stringr)
library(broom)

# Fonctions (dans un vrai projet : source("R/fonctions.R"))
nettoyer_sexe <- function(x) {
  x <- str_to_upper(str_trim(x))
  case_when(str_starts(x, "F") ~ "F",
            str_starts(x, "H") | x == "M" ~ "H",
            TRUE ~ NA_character_)
}
risque_relatif <- function(a, b, c, d) {
  rr <- (a / (a + b)) / (c / (c + d))
  se <- sqrt(1 / a - 1 / (a + b) + 1 / c - 1 / (c + d))
  tibble(rr = rr, ic_bas = exp(log(rr) - 1.96 * se), ic_haut = exp(log(rr) + 1.96 * se))
}
fmt_pct <- function(x) sprintf("%.1f %%", 100 * x)

repas <- ymd_hm(params$date_repas, tz = "Europe/Paris")
brut <- readr::read_csv(here::here("donnees", "epidemie_gastro.csv"), show_col_types = FALSE,
                col_types = readr::cols(date_heure_debut = readr::col_character()))

epi <- brut |>
  mutate(
    sexe = nettoyer_sexe(sexe),
    age = if_else(age < 0 | age > 110, NA_real_, age),
    classe_age = cut(age, c(0, 15, 40, 65, Inf), right = FALSE,
                     labels = c("<15", "15-39", "40-64", "65+")),
    debut = ymd_hm(date_heure_debut, tz = "Europe/Paris"),
    incubation_h = as.numeric(difftime(debut, repas, units = "hours")),
    diarrhee = str_detect(symptomes, "diarrhee"),
    vomissements = str_detect(symptomes, "vomissements"),
    fievre = str_detect(symptomes, "fievre")
  )
n_corr_age <- sum(brut$age < 0 | brut$age > 110, na.rm = TRUE)
cas <- filter(epi, malade == 1)
aliments <- c(salade_composee = "Salade composée", poulet_basquaise = "Poulet basquaise",
              mousse_chocolat = "Mousse au chocolat", eau_robinet = "Eau du robinet")

# Section : Description ------------------------------------------------------
bind_rows(
  epi |> group_by(Groupe = paste("Sexe :", sexe)) |> summarise(Convives = n(), Cas = sum(malade)),
  epi |> group_by(Groupe = paste("Âge :", classe_age)) |> summarise(Convives = n(), Cas = sum(malade))
) |>
  mutate(`Taux d'attaque` = fmt_pct(Cas / Convives)) |>
  knitr::kable()

cas |>
  mutate(tranche = floor_date(debut, "4 hours")) |>
  count(tranche) |>
  ggplot(aes(tranche, n)) +
  geom_col(fill = "firebrick") +
  geom_vline(xintercept = repas, linetype = "dashed") +
  annotate("text", x = repas, y = Inf, label = "Repas", vjust = 1.5, hjust = -0.1) +
  labs(x = "Début des symptômes", y = "Nombre de cas") +
  theme_minimal()

# Section : Recherche de la source -------------------------------------------
tab_rr <- epi |>
  pivot_longer(all_of(names(aliments)), names_to = "aliment", values_to = "expose") |>
  group_by(aliment) |>
  summarise(a = sum(expose == 1 & malade == 1), b = sum(expose == 1 & malade == 0),
            c = sum(expose == 0 & malade == 1), d = sum(expose == 0 & malade == 0)) |>
  rowwise() |> mutate(risque_relatif(a, b, c, d)) |> ungroup() |>
  arrange(desc(rr))

tab_rr |>
  transmute(Aliment = aliments[aliment],
            `TA exposés` = fmt_pct(a / (a + b)),
            `TA non exposés` = fmt_pct(c / (c + d)),
            `RR [IC 95 %]` = sprintf("%.2f [%.2f ; %.2f]", rr, ic_bas, ic_haut)) |>
  knitr::kable()

glm(reformulate(names(aliments), "malade"), data = epi, family = binomial) |>
  tidy(exponentiate = TRUE, conf.int = TRUE) |>
  filter(term != "(Intercept)") |>
  transmute(Aliment = aliments[term],
            `OR ajusté [IC 95 %]` = sprintf("%.2f [%.2f ; %.2f]", estimate, conf.low, conf.high),
            p = format.pval(p.value, digits = 2, eps = 1e-4)) |>
  knitr::kable()

pct_expliques <- mean(cas$mousse_chocolat == 1)

