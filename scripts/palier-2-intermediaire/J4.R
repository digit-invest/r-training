# ============================================================================
# Palier 2 · Intermédiaire — J4 — Méthodes épidémiologiques
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-2-intermediaire/cours/J4-epidemiologie.qmd
#   palier-2-intermediaire/corriges/J4-corrige.R
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

# ============================================================================
# 1. Cours — J4-epidemiologie.qmd
# ============================================================================

# Diapositive : Objectifs de la journée --------------------------------------
library(dplyr)
library(tidyr)
library(readr)
library(ggplot2)
library(lubridate)
library(survival)

# Diapositive : Standardisation directe --------------------------------------
taux_age <- data.frame(
  region = rep(c("A", "B"), each = 3),
  classe = rep(c("<45", "45-64", "65+"), 2),
  cas = c(10, 40, 120, 8, 35, 60),
  pop = c(50000, 40000, 20000, 30000, 25000, 10000)
)
reference <- data.frame(classe = c("<45", "45-64", "65+"), pop_ref = c(0.5, 0.3, 0.2))

taux_age |>
  left_join(reference, by = "classe") |>
  group_by(region) |>
  summarise(brut = 1e5 * sum(cas) / sum(pop),
            standardise = 1e5 * sum(cas / pop * pop_ref))

# Diapositive : Courbe épidémique --------------------------------------------
epi <- read_csv(here::here("donnees", "epidemie_gastro.csv"), show_col_types = FALSE,
                col_types = readr::cols(date_heure_debut = readr::col_character())) |>
  mutate(debut = ymd_hm(date_heure_debut))

epi |>
  filter(malade == 1) |>
  mutate(tranche = floor_date(debut, "6 hours")) |>
  count(tranche) |>
  ggplot(aes(tranche, n)) +
  geom_col(fill = "firebrick", width = 6 * 3600 * 0.9) +
  labs(x = "Date et heure de début des symptômes (par 6 h)", y = "Nombre de cas")

# Diapositive : Taux d'attaque et risque relatif par aliment -----------------
aliments <- c("salade_composee", "poulet_basquaise", "mousse_chocolat", "eau_robinet")
epi |>
  pivot_longer(all_of(aliments), names_to = "aliment", values_to = "expose") |>
  group_by(aliment) |>
  summarise(
    ta_expose = mean(malade[expose == 1]),
    ta_non_expose = mean(malade[expose == 0]),
    rr = ta_expose / ta_non_expose
  ) |>
  arrange(desc(rr))

# Diapositive : Données de survie --------------------------------------------
patients <- read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE) |>
  mutate(annees = delai_suivi_jours / 365.25,
         tabac = factor(tabac, levels = c("Jamais", "Ancien", "Actuel")))
head(Surv(patients$annees, patients$evenement_cv))

# Diapositive : Kaplan-Meier -------------------------------------------------
km <- survfit(Surv(annees, evenement_cv) ~ 1, data = patients)
summary(km, times = 1:5)

# Diapositive : Courbes de survie par groupe ---------------------------------
km_tabac <- survfit(Surv(annees, evenement_cv) ~ tabac, data = patients)
plot(km_tabac, col = 1:3, lwd = 2, xlab = "Années", ylab = "Survie sans événement CV")
legend("bottomleft", legend = levels(patients$tabac), col = 1:3, lwd = 2)

# Diapositive : Test du log-rank ---------------------------------------------
survdiff(Surv(annees, evenement_cv) ~ tabac, data = patients)

# Diapositive : Modèle de Cox ------------------------------------------------
cox <- coxph(Surv(annees, evenement_cv) ~ age + sexe + tabac + pas + diabete,
             data = patients)
broom::tidy(cox, exponentiate = TRUE, conf.int = TRUE) |>
  mutate(across(where(is.numeric), \(x) round(x, 3)))

# Diapositive : Hypothèse des risques proportionnels -------------------------
cox.zph(cox)


# ============================================================================
# 2. Corrigé des exercices — J4-corrige.R
# ============================================================================

# J4 — Corrigé : méthodes épidémiologiques
# Palier 2 · Intermédiaire
library(dplyr)
library(tidyr)
library(readr)
library(ggplot2)
library(lubridate)
library(survival)
library(broom)

# Exercice 1 ------------------------------------------------------------------
grippe  <- read_csv(here::here("donnees", "surveillance_grippe.csv"), show_col_types = FALSE)
regions <- read_csv(here::here("donnees", "regions.csv"), show_col_types = FALSE)
grippe |>
  filter(saison == "2024-2025") |>
  group_by(region) |>
  summarise(cas = sum(cas), population = first(population)) |>
  mutate(ta_100000 = cas / population * 1e5) |>
  left_join(regions |> select(region, part_plus_65ans), by = "region")
# Les régions n'ont pas la même structure d'âge (part des 65 ans et plus).
# Si le risque diffère selon l'âge, les taux bruts mélangent effet « région »
# et effet « structure d'âge » : il faut standardiser.

# Exercice 2 ------------------------------------------------------------------
patients <- read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE) |>
  mutate(classe_age = cut(age, c(0, 45, 65, 75, Inf), right = FALSE,
                          labels = c("<45", "45-64", "65-74", "75+")),
         pa = delai_suivi_jours / 365.25)

strates <- patients |>
  group_by(region, classe_age) |>
  summarise(evt = sum(evenement_cv), pa = sum(pa), .groups = "drop")

reference <- patients |>
  group_by(classe_age) |>
  summarise(pa_ref = sum(pa)) |>
  mutate(poids = pa_ref / sum(pa_ref))

standard <- strates |>
  left_join(reference, by = "classe_age") |>
  group_by(region) |>
  summarise(taux_brut = 1000 * sum(evt) / sum(pa),
            taux_standardise = 1000 * sum(evt / pa * poids)) |>
  mutate(rang_brut = rank(-taux_brut), rang_std = rank(-taux_standardise))
standard

# Exercice 3 ------------------------------------------------------------------
epi <- read_csv(here::here("donnees", "epidemie_gastro.csv"), show_col_types = FALSE,
                col_types = readr::cols(date_heure_debut = readr::col_character())) |>
  mutate(debut = ymd_hm(date_heure_debut, tz = "Europe/Paris"),
         incubation_h = as.numeric(difftime(debut, ymd_hm("2025-06-14 12:30",
                                                          tz = "Europe/Paris"),
                                            units = "hours")))
epi |>
  filter(malade == 1) |>
  mutate(tranche = floor_date(debut, "4 hours")) |>
  count(tranche) |>
  ggplot(aes(tranche, n)) +
  geom_col(fill = "firebrick") +
  labs(x = "Début des symptômes (tranches de 4 h)", y = "Cas")

epi |>
  filter(malade == 1) |>
  summarise(mediane = median(incubation_h), min = min(incubation_h),
            max = max(incubation_h))

risque_relatif <- function(a, b, c, d) {
  rr <- (a / (a + b)) / (c / (c + d))
  se <- sqrt(1 / a - 1 / (a + b) + 1 / c - 1 / (c + d))
  data.frame(rr = rr, ic_bas = exp(log(rr) - 1.96 * se),
             ic_haut = exp(log(rr) + 1.96 * se))
}
aliments <- c("salade_composee", "poulet_basquaise", "mousse_chocolat", "eau_robinet")
epi |>
  pivot_longer(all_of(aliments), names_to = "aliment", values_to = "expose") |>
  group_by(aliment) |>
  summarise(a = sum(expose == 1 & malade == 1), b = sum(expose == 1 & malade == 0),
            c = sum(expose == 0 & malade == 1), d = sum(expose == 0 & malade == 0)) |>
  rowwise() |>
  mutate(ta_exp = a / (a + b), ta_non_exp = c / (c + d), risque_relatif(a, b, c, d)) |>
  ungroup() |>
  arrange(desc(rr))

glm(malade ~ salade_composee + poulet_basquaise + mousse_chocolat + eau_robinet,
    data = epi, family = binomial) |>
  tidy(exponentiate = TRUE, conf.int = TRUE)

# Exercice 4 ------------------------------------------------------------------
km <- survfit(Surv(pa, evenement_cv) ~ 1, data = patients)
summary(km, times = c(1, 3, 5))

km_diab <- survfit(Surv(pa, evenement_cv) ~ diabete, data = patients)
survdiff(Surv(pa, evenement_cv) ~ diabete, data = patients)

tidy(km_diab) |>
  ggplot(aes(time, estimate, colour = strata, fill = strata)) +
  geom_step(linewidth = 1) +
  geom_ribbon(aes(ymin = conf.low, ymax = conf.high), alpha = 0.15,
              colour = NA, stat = "identity") +
  labs(x = "Années de suivi", y = "Survie sans événement CV",
       colour = NULL, fill = NULL) +
  theme_minimal()

# Exercice 5 ------------------------------------------------------------------
patients <- patients |>
  mutate(tabac = factor(tabac, levels = c("Jamais", "Ancien", "Actuel")),
         activite_physique = factor(activite_physique,
                                    levels = c("Faible", "Moderee", "Elevee")),
         pas10 = pas / 10)
cox <- coxph(Surv(pa, evenement_cv) ~ age + sexe + tabac + pas10 + diabete +
               cholesterol + activite_physique, data = patients)
tidy(cox, exponentiate = TRUE, conf.int = TRUE) |>
  mutate(across(where(is.numeric), \(x) round(x, 3)))
cox.zph(cox)

cox_brut <- coxph(Surv(pa, evenement_cv) ~ tabac, data = patients)
exp(coef(cox_brut)["tabacActuel"])
exp(coef(cox)["tabacActuel"])
# Si les deux HR sont proches, l'âge, le sexe et les autres facteurs ne
# confondent pas beaucoup l'association tabac / événement CV dans ces données.

