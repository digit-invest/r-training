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
