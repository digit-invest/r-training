# ============================================================================
# Palier 2 · Intermédiaire — J1 — Nettoyer et restructurer les données
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-2-intermediaire/cours/J1-nettoyage.qmd
#   palier-2-intermediaire/corriges/J1-corrige.R
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

# ============================================================================
# 1. Cours — J1-nettoyage.qmd
# ============================================================================

# Diapositive : Objectifs de la journée --------------------------------------
library(dplyr)
library(tidyr)
library(readr)
library(stringr)
library(lubridate)

# Diapositive : Format large -------------------------------------------------
essai <- read_csv(here::here("donnees", "essai_hta.csv"), show_col_types = FALSE)
head(essai, 3)

# Diapositive : `pivot_longer()` : du large au long --------------------------
essai_long <- essai |>
  pivot_longer(
    cols = starts_with("pas_m"),
    names_to = "mois",
    names_prefix = "pas_m",
    names_transform = list(mois = as.integer),
    values_to = "pas"
  )
head(essai_long, 5)

# Diapositive : `pivot_wider()` : du long au large ---------------------------
essai_long |>
  group_by(bras, mois) |>
  summarise(pas = round(mean(pas, na.rm = TRUE), 1), .groups = "drop") |>
  pivot_wider(names_from = mois, values_from = pas, names_prefix = "M")

# Diapositive : Nettoyer du texte : `stringr` --------------------------------
epi <- read_csv(here::here("donnees", "epidemie_gastro.csv"), show_col_types = FALSE,
                col_types = readr::cols(date_heure_debut = readr::col_character()))
table(epi$sexe)

epi <- epi |>
  mutate(sexe = str_to_upper(str_trim(sexe)),
         sexe = str_sub(sexe, 1, 1),
         sexe = recode(sexe, M = "H"))
table(epi$sexe)

# Diapositive : Fonctions `stringr` utiles -----------------------------------
x <- c("Diarrhee;Fievre", " vomissements ", "DIARRHEE")
str_to_lower(x)
str_trim(x)
str_detect(str_to_lower(x), "diarrhee")
str_replace_all("a-b-c", "-", "_")
str_split("diarrhee;fievre", ";")[[1]]

# Diapositive : Dates et heures : `lubridate` --------------------------------
d <- ymd("2025-06-14")
d + days(3)
wday(d, label = TRUE)
isoweek(d)
dh <- ymd_hm("2025-06-15 18:40")
as.numeric(difftime(dh, ymd_hm("2025-06-14 12:30"), units = "hours"))

# Diapositive : Incubation de l'épidémie -------------------------------------
epi <- epi |>
  mutate(
    debut = ymd_hm(date_heure_debut),
    incubation_h = as.numeric(difftime(debut, ymd_hm("2025-06-14 12:30"),
                                       units = "hours"))
  )
summary(epi$incubation_h)

# Diapositive : Valeurs aberrantes -------------------------------------------
summary(epi$age)
epi |> filter(age < 0 | age > 110 | is.na(age)) |> select(id, age)

epi <- epi |> mutate(age = if_else(age < 0 | age > 110, NA_real_, age))
summary(epi$age)

# Diapositive : Valeurs manquantes avec `tidyr` ------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# drop_na(df, age, sexe)                # retire les lignes avec NA dans ces colonnes
# replace_na(df, list(hospitalise = 0)) # remplace les NA
# fill(df, centre, .direction = "down") # recopie la dernière valeur connue


# ============================================================================
# 2. Corrigé des exercices — J1-corrige.R
# ============================================================================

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

