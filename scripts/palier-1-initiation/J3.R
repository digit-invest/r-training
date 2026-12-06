# ============================================================================
# Palier 1 · Initiation — J3 — Manipuler les données avec dplyr
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-1-initiation/cours/J3-dplyr.qmd
#   palier-1-initiation/corriges/J3-corrige.R
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

# ============================================================================
# 1. Cours — J3-dplyr.qmd
# ============================================================================

# Diapositive : Objectifs de la journée --------------------------------------
library(dplyr)
library(readr)
patients <- read_csv(here::here("donnees", "patients.csv"))

# Diapositive : Le pipe `|>` -------------------------------------------------
# Sans pipe : se lit de l'intérieur vers l'extérieur
round(mean(patients$age), 1)

# Avec pipe : se lit de gauche à droite
patients$age |> mean() |> round(1)

# Diapositive : `filter()` : choisir des lignes ------------------------------
patients |>
  filter(age >= 65, sexe == "F") |>
  nrow()

patients |>
  filter(region %in% c("Nord", "Sud") | diabete == 1) |>
  nrow()

patients |> filter(!is.na(imc)) |> nrow()

# Diapositive : `select()` : choisir des colonnes ----------------------------
patients |> select(id_patient, age, sexe) |> head(3)
patients |> select(-date_inclusion, -region) |> names()
patients |> select(starts_with("e")) |> names()

# Diapositive : `mutate()` : créer des variables -----------------------------
patients <- patients |>
  mutate(
    obese = imc >= 30,
    suivi_annees = delai_suivi_jours / 365.25,
    hta = pas >= 140
  )
patients |> select(imc, obese, pas, hta) |> head(4)

# Diapositive : `case_when()` : recoder en classes ---------------------------
patients <- patients |>
  mutate(classe_age = case_when(
    age < 45 ~ "30-44",
    age < 65 ~ "45-64",
    age < 75 ~ "65-74",
    TRUE     ~ "75+"
  ))
count(patients, classe_age)

# Diapositive : `arrange()` : trier ------------------------------------------
patients |>
  arrange(desc(pas)) |>
  select(id_patient, age, pas) |>
  head(5)

# Diapositive : `summarise()` : résumer --------------------------------------
patients |>
  summarise(
    n = n(),
    age_moyen = mean(age),
    pas_mediane = median(pas),
    prop_diabete = mean(diabete),
    imc_moyen = mean(imc, na.rm = TRUE)
  )

# Diapositive : `group_by()` + `summarise()` : résumer par groupe ------------
patients |>
  group_by(region) |>
  summarise(
    n = n(),
    prop_diabete = round(100 * mean(diabete), 1),
    evenements = sum(evenement_cv)
  ) |>
  arrange(desc(prop_diabete))

# Diapositive : `count()` : compter ------------------------------------------
patients |> count(sexe, tabac)

# Diapositive : Un taux d'incidence par région -------------------------------
patients |>
  group_by(region) |>
  summarise(
    evenements = sum(evenement_cv),
    personnes_annees = sum(delai_suivi_jours) / 365.25
  ) |>
  mutate(taux_1000_pa = round(1000 * evenements / personnes_annees, 1))

# Diapositive : Joindre deux tables ------------------------------------------
regions <- read_csv(here::here("donnees", "regions.csv"))
patients |>
  count(region) |>
  left_join(regions, by = "region") |>
  mutate(inclus_pour_100000 = round(n / population * 1e5, 1))


# ============================================================================
# 2. Corrigé des exercices — J3-corrige.R
# ============================================================================

# J3 — Corrigé : manipuler avec dplyr
# Palier 1 · Initiation
library(dplyr)
library(readr)

patients <- read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE)
regions  <- read_csv(here::here("donnees", "regions.csv"), show_col_types = FALSE)

# Exercice 1 ------------------------------------------------------------------
patients |> filter(sexe == "F", age >= 70) |> nrow()
patients |> filter(region %in% c("Est", "Ouest"), pas >= 140)
patients |> select(id_patient, age, imc, contains("suivi"))
patients |> filter(!is.na(imc))

# Exercice 2 ------------------------------------------------------------------
patients <- patients |>
  mutate(
    classe_imc = case_when(
      is.na(imc)  ~ NA_character_,
      imc < 18.5  ~ "Maigreur",
      imc < 25    ~ "Normal",
      imc < 30    ~ "Surpoids",
      TRUE        ~ "Obésité"
    ),
    hta_grade = case_when(
      pas < 140 ~ "Normale",
      pas < 160 ~ "Grade 1",
      pas < 180 ~ "Grade 2",
      TRUE      ~ "Grade 3"
    )
  )
patients |> count(classe_imc)

# Exercice 3 ------------------------------------------------------------------
patients |>
  group_by(sexe) |>
  summarise(
    n = n(),
    age_moyen = mean(age),
    pas_moyenne = mean(pas),
    pct_diabete = 100 * mean(diabete)
  )

patients |>
  group_by(region, sexe) |>
  summarise(
    evenements = sum(evenement_cv),
    pa = sum(delai_suivi_jours) / 365.25,
    .groups = "drop"
  ) |>
  mutate(taux_1000_pa = 1000 * evenements / pa) |>
  arrange(desc(taux_1000_pa))

patients |>
  filter(!is.na(tabac)) |>
  group_by(tabac) |>
  summarise(prop_evenement = mean(evenement_cv))

# Exercice 4 ------------------------------------------------------------------
inclusions <- patients |>
  count(region, name = "inclus") |>
  left_join(regions, by = "region") |>
  mutate(inclus_100000 = inclus / population * 1e5) |>
  arrange(desc(inclus_100000))
inclusions
# La région en tête du tableau est la plus représentée.

# Exercice 5 ------------------------------------------------------------------
grippe <- read_csv(here::here("donnees", "surveillance_grippe.csv"),
                   show_col_types = FALSE) |>
  mutate(incidence = cas / population * 1e5)

grippe |>
  group_by(saison, region) |>
  slice_max(incidence, n = 1, with_ties = FALSE) |>
  select(saison, region, semaine, incidence)

grippe |>
  group_by(saison) |>
  summarise(
    cas = sum(cas),
    population = sum(unique(population))   # une population par région
  ) |>
  mutate(taux_attaque_100000 = cas / population * 1e5)

grippe |>
  filter(region == "Nord", incidence > 200) |>
  count(saison, name = "semaines_au_dessus_200")

