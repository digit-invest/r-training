# J1 — Corrigé : nettoyer et restructurer
# Palier 2 · Intermédiaire
library(dplyr)
library(tidyr)
library(readr)
library(stringr)
library(lubridate)
library(ggplot2)

# Exercice 1 ------------------------------------------------------------------
epi <- read_csv(here::here("donnees", "epidemie_gastro.csv"), show_col_types = FALSE,
                col_types = readr::cols(date_heure_debut = readr::col_character()))
table(epi$sexe, useNA = "ifany")
epi <- epi |>
  mutate(sexe = str_to_upper(str_trim(sexe)),
         sexe = case_when(
           str_starts(sexe, "F") ~ "F",
           str_starts(sexe, "H") | sexe == "M" ~ "H",
           TRUE ~ NA_character_
         ))
table(epi$sexe, useNA = "ifany")

aberrants <- epi$age < 0 | epi$age > 110
sum(aberrants, na.rm = TRUE)     # 2 corrections (le NA initial reste NA)
epi <- epi |> mutate(age = if_else(age < 0 | age > 110, NA_real_, age))

repas <- ymd_hm("2025-06-14 12:30", tz = "Europe/Paris")
epi <- epi |>
  mutate(debut = ymd_hm(date_heure_debut, tz = "Europe/Paris"),
         incubation_h = as.numeric(difftime(debut, repas, units = "hours")))
summary(epi$incubation_h[epi$malade == 1])

epi |> count(malade, date_manquante = is.na(debut))
# Tous les malades ont une date de début ; aucun non-malade n'en a.

# Exercice 2 ------------------------------------------------------------------
epi <- epi |>
  mutate(
    diarrhee     = str_detect(symptomes, "diarrhee"),
    vomissements = str_detect(symptomes, "vomissements"),
    fievre       = str_detect(symptomes, "fievre")
  )
epi |>
  filter(malade == 1) |>
  summarise(across(c(diarrhee, vomissements, fievre), mean))

epi |>
  filter(malade == 1) |>
  separate_longer_delim(symptomes, delim = ";") |>
  count(symptomes, sort = TRUE)

# Exercice 3 ------------------------------------------------------------------
essai <- read_csv(here::here("donnees", "essai_hta.csv"), show_col_types = FALSE)
essai_long <- essai |>
  pivot_longer(starts_with("pas_m"), names_to = "mois", names_prefix = "pas_m",
               names_transform = list(mois = as.integer), values_to = "pas")

essai_long |>
  group_by(bras, mois) |>
  summarise(pas = mean(pas, na.rm = TRUE), .groups = "drop") |>
  pivot_wider(names_from = mois, values_from = pas, names_prefix = "M")

essai_long |> group_by(mois) |> summarise(manquantes = sum(is.na(pas)))

# Exercice 4 ------------------------------------------------------------------
centres <- tibble(
  centre = sprintf("C%02d", 1:10),
  ville = c("Lille", "Marseille", "Strasbourg", "Nantes", "Tours",
            "Amiens", "Nice", "Metz", "Rennes", "Orléans")
)
essai_villes <- essai |> left_join(centres, by = "centre")
sum(is.na(essai_villes$ville))
essai |> anti_join(centres, by = "centre") |> distinct(centre)   # C11 et C12

# Exercice 5 ------------------------------------------------------------------
variation <- essai_long |>
  filter(mois %in% c(0, 12)) |>
  pivot_wider(names_from = mois, values_from = pas, names_prefix = "m") |>
  mutate(delta = m12 - m0)
t.test(delta ~ bras, data = variation)

essai_long |>
  group_by(bras, mois) |>
  summarise(moy = mean(pas, na.rm = TRUE),
            se = sd(pas, na.rm = TRUE) / sqrt(sum(!is.na(pas))),
            .groups = "drop") |>
  ggplot(aes(mois, moy, colour = bras)) +
  geom_line() + geom_point() +
  geom_errorbar(aes(ymin = moy - 1.96 * se, ymax = moy + 1.96 * se), width = 0.3) +
  scale_x_continuous(breaks = c(0, 3, 6, 12)) +
  labs(x = "Mois", y = "PAS moyenne (mmHg)", colour = "Bras")
