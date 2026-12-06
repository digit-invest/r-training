# J2 bis — Corrigé : importer les fichiers du monde réel
# Palier 1 · Initiation
library(dplyr)
library(readr)
library(readxl)
library(haven)
chemin <- function(f) here::here("donnees", "formats", f)

# Exercice 1 ------------------------------------------------------------------
excel_sheets(chemin("passages_urgences.xlsx"))
read_excel(chemin("passages_urgences.xlsx"), sheet = "Notes", col_names = FALSE)
urg <- read_excel(chemin("passages_urgences.xlsx"), sheet = "Donnees", skip = 3) |>
  mutate(semaine = as.Date(semaine, format = "%d/%m/%Y"),
         across(c(passages_bronchiolite, passages_total, hospitalisations), as.numeric),
         part_bronchiolite = 100 * passages_bronchiolite / passages_total)
pics <- urg |>
  group_by(departement) |>
  slice_max(part_bronchiolite, n = 1, with_ties = FALSE) |>
  select(departement, semaine, part_bronchiolite)
pics

# Exercice 2 ------------------------------------------------------------------
nettoyer_noms <- function(x) {
  x |> iconv(from = "UTF-8", to = "ASCII//TRANSLIT") |> tolower() |>
    gsub(pattern = "[^a-z0-9]+", replacement = "_") |>
    gsub(pattern = "^_|_$", replacement = "")
}
ind <- read_csv2(chemin("indicateurs_departements.csv"),
                 locale = locale(encoding = "latin1", decimal_mark = ",", grouping_mark = " "),
                 na = c("", "n.d."), show_col_types = FALSE)
names(ind) <- nettoyer_noms(names(ind))
names(ind)
ind |> slice_min(taux_de_vaccination_grippe_65, n = 1)
ind |> filter(is.na(taux_de_vaccination_grippe_65)) |> pull(departement)

# Exercice 3 ------------------------------------------------------------------
enq <- read_dta(chemin("enquete_sante.dta"))
sapply(enq, \(x) if (is.null(attr(x, "label"))) "" else attr(x, "label"))
preparer <- function(d) {
  d |>
    mutate(across(c(sexe, etat_sante, renoncement_soins), as_factor),
           etat_sante = droplevels(na_if(etat_sante, "Ne sait pas")))
}
enq <- preparer(enq)
tab_dta <- enq |>
  filter(!is.na(etat_sante)) |>
  group_by(etat_sante) |>
  summarise(n = n(), renoncement_pct = 100 * mean(renoncement_soins == "Oui"))
tab_dta
tab_sav <- preparer(read_sav(chemin("enquete_sante.sav"))) |>
  filter(!is.na(etat_sante)) |>
  group_by(etat_sante) |>
  summarise(n = n(), renoncement_pct = 100 * mean(renoncement_soins == "Oui"))
all.equal(tab_dta, tab_sav)

# Exercice 4 ------------------------------------------------------------------
fichier <- file.path(tempdir(), "synthese.xlsx")     # en formation : "resultats/synthese.xlsx"
writexl::write_xlsx(list(pic_bronchiolite = pics, renoncement = tab_dta), fichier)
excel_sheets(fichier)

# Exercice 5 ------------------------------------------------------------------
# Nécessite une connexion internet ; non exécuté dans la vérification automatique.
if (FALSE) {
  source(here::here("donnees", "ouvertes", "telecharger_donnees_ouvertes.R"))
  f <- here::here("donnees", "ouvertes", "sentinelles_syndromes_grippaux.csv")
  readLines(f, n = 5)
  senti <- read_csv(f, skip = 1, na = c("", "-"), show_col_types = FALSE) |>
    mutate(annee = week %/% 100, num_semaine = week %% 100,
           date = as.Date(paste0(annee, "-W", sprintf("%02d", num_semaine), "-1"), "%Y-W%W-%u"))
  library(ggplot2)
  senti |>
    filter(date >= max(date) - 3650, geo_insee == "FR" | is.na(geo_insee)) |>
    ggplot(aes(date, inc100)) + geom_line() +
    labs(y = "Incidence pour 100 000", x = NULL,
         caption = "Source : Réseau Sentinelles, Inserm, Sorbonne Université")
}
