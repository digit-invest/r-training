# ============================================================================
# Palier 1 · Initiation — tous les jours
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-1-initiation/cours/ et palier-1-initiation/corriges/
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

# ############################################################################
# Palier 1 · Initiation — J0 — Préparer son poste
# ############################################################################
# ============================================================================
# 1. Cours — J0-installation.qmd
# ============================================================================

# Diapositive : Étape 4 — Installer les packages -----------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# source("installation.R")

# Diapositive : Étape 5 — Vérifier -------------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# source("outils/verifier_installation.R")

# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# palier <- 3
# source("outils/verifier_installation.R")


# ############################################################################
# Palier 1 · Initiation — J1 — Premiers pas avec R
# ############################################################################
# ============================================================================
# 1. Cours — J1-premiers-pas.qmd
# ============================================================================

# Diapositive : R comme calculatrice -----------------------------------------
2 + 3
10 / 4
2^10
sqrt(144)
log(100, base = 10)

# Diapositive : Créer des objets ---------------------------------------------
poids  <- 72      # kg
taille <- 1.75    # m
imc <- poids / taille^2
imc
round(imc, 1)

# Diapositive : Les types de base --------------------------------------------
age <- 45L                 # entier (integer)
temperature <- 38.5        # numérique (double)
diagnostic <- "grippe"     # caractère (character)
hospitalise <- TRUE        # logique (logical)

class(temperature)
class(diagnostic)
is.numeric(age)

# Diapositive : Les vecteurs -------------------------------------------------
cas <- c(12, 25, 40, 31, 18)
semaines <- 1:5
cas * 2
sum(cas)
mean(cas)
length(cas)
cas[3]
cas[cas > 20]

# Diapositive : Les opérateurs -----------------------------------------------
age <- c(15, 34, 67, 72, 8)
age >= 65
age >= 18 & age < 65
c("grippe", "covid") %in% c("covid", "vrs")

# Diapositive : Les fonctions ------------------------------------------------
x <- c(3.14159, 2.71828)
round(x, digits = 2)
round(x, 2)           # arguments par position
seq(from = 0, to = 100, by = 25)
rep("témoin", times = 3)

# Diapositive : Calculer un taux d'incidence ---------------------------------
nouveaux_cas <- 342
population   <- 1250000
taux_100000  <- nouveaux_cas / population * 100000
taux_100000

# Diapositive : Obtenir de l'aide --------------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# ?mean            # page d'aide
# help("round")
# ??"incidence"    # recherche dans toute la documentation
# example(seq)

# Diapositive : Commenter son code -------------------------------------------
# Ceci est un commentaire : R l'ignore.
# Un bon commentaire explique POURQUOI, pas CE QUE fait le code.

# Seuil OMS de l'obésité
seuil_obesite <- 30


# ============================================================================
# 2. Corrigé des exercices — J1-corrige.R
# ============================================================================

# J1 — Corrigé : premiers pas
# Palier 1 · Initiation

# Exercice 1 ------------------------------------------------------------------
17 * 23
2^16
sqrt(2025)
100 %% 7    # reste : 2
100 %/% 7   # quotient entier : 14

# Exercice 2 ------------------------------------------------------------------
poids  <- 68
taille <- 1.62
imc <- poids / taille^2
round(imc, 1)          # 25.9
surpoids <- imc >= 25
surpoids               # TRUE

# Exercice 3 ------------------------------------------------------------------
cas <- c(3, 5, 4, 9, 14, 22, 18, 11)
semaine <- 1:8
sum(cas)               # 86
mean(cas)              # 10.75
max(cas)               # 22
semaine[which.max(cas)]  # semaine 6
semaine[cas > 10]      # semaines 5, 6, 7, 8
diff(cas)

# Exercice 4 ------------------------------------------------------------------
taux <- 1296 / 540000 * 1e5
taux                   # 240 pour 100 000
epidemie <- taux > 180
epidemie               # TRUE

cas_voisins <- c(2100, 1850, 940)
pop_voisins <- c(1250000, 980000, 760000)
round(cas_voisins / pop_voisins * 1e5, 1)   # 168.0 188.8 123.7

# Exercice 5 ------------------------------------------------------------------
class(5)      # "numeric"
class(5L)     # "integer"
class("5")    # "character"
class(TRUE)   # "logical"

c(1, "a", TRUE)
# "1" "a" "TRUE" : un vecteur ne contient qu'un seul type.
# R convertit tout vers le type le plus général (logique < numérique < caractère).

as.numeric("3.5")        # 3.5
as.numeric("trois")      # NA, avec un avertissement
as.logical("TRUE")       # TRUE
sum(c(TRUE, FALSE, TRUE))  # 2 : TRUE vaut 1 et FALSE vaut 0

# Exercice 6 ------------------------------------------------------------------
ages <- c(4, 17, 25, 38, 52, 64, 71, 85, 90, 12)
sum(ages >= 65)          # 3
mean(ages >= 65)         # 0.3, soit 30 %
mean(ages[ages >= 18])   # 60.71
classes <- cut(ages, breaks = c(0, 18, 65, Inf), right = FALSE)
table(classes)
# right = FALSE : intervalles fermés à gauche, [18,65) inclut 18 mais pas 65.
# Par défaut (right = TRUE), les intervalles sont (18,65] : 18 serait exclu.


# ############################################################################
# Palier 1 · Initiation — J2 — Structures de données et import
# ############################################################################
# ============================================================================
# 1. Cours — J2-structures-import.qmd
# ============================================================================

# Diapositive : Les facteurs -------------------------------------------------
tabac <- c("Jamais", "Actuel", "Ancien", "Jamais", "Actuel")
tabac_f <- factor(tabac, levels = c("Jamais", "Ancien", "Actuel"))
tabac_f
levels(tabac_f)
table(tabac_f)

# Diapositive : Les listes ---------------------------------------------------
etude <- list(
  nom = "Cohorte CV",
  effectif = 800,
  regions = c("Nord", "Sud", "Est", "Ouest", "Centre")
)
etude$nom
etude[["regions"]][2]
str(etude)

# Diapositive : Le data frame ------------------------------------------------
df <- data.frame(
  id   = c("A", "B", "C", "D"),
  age  = c(34, 71, 52, 18),
  sexe = c("F", "H", "F", "H"),
  malade = c(TRUE, FALSE, TRUE, FALSE)
)
df
dim(df)
names(df)

# Diapositive : Indexer un data frame ----------------------------------------
df$age                 # une colonne (vecteur)
df[2, ]                # 2e ligne
df[, c("id", "age")]   # deux colonnes
df[df$age > 50, ]      # lignes qui vérifient une condition
mean(df$age)

# Diapositive : Les valeurs manquantes ---------------------------------------
pas <- c(128, 145, NA, 160, 132)
mean(pas)
mean(pas, na.rm = TRUE)
is.na(pas)
sum(is.na(pas))

# Diapositive : Les packages -------------------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# install.packages("readr")   # une seule fois par ordinateur
# library(readr)              # à chaque session

# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# install.packages("tidyverse")
# library(tidyverse)

# Diapositive : Importer un CSV ----------------------------------------------
library(readr)
patients <- read_csv(here::here("donnees", "patients.csv"))

# Diapositive : Explorer les données -----------------------------------------
dim(patients)
head(patients, 3)

# Diapositive : Structure et résumé ------------------------------------------
str(patients[, 1:6])
summary(patients$age)

# Diapositive : Variables catégorielles --------------------------------------
table(patients$region)
table(patients$sexe, patients$diabete)
prop.table(table(patients$tabac, useNA = "ifany"))

# Diapositive : Créer et modifier des colonnes (R de base) -------------------
patients$age_65 <- patients$age >= 65
patients$obese  <- patients$imc >= 30
mean(patients$obese, na.rm = TRUE)   # proportion d'obèses

# Diapositive : Exporter -----------------------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# write_csv(patients, "resultats/patients_enrichi.csv")
# write_csv2(patients, "resultats/patients_excel.csv")  # pour Excel en français
# saveRDS(patients, "resultats/patients.rds")           # format R, garde les types


# ============================================================================
# 2. Corrigé des exercices — J2-corrige.R
# ============================================================================

# J2 — Corrigé : structures et import
# Palier 1 · Initiation
library(readr)

# Exercice 1 ------------------------------------------------------------------
gravite <- c("modéré", "sévère", "léger", "léger", "modéré", "sévère", "léger")
gravite_f <- factor(gravite, levels = c("léger", "modéré", "sévère"))
table(gravite_f)
# Une valeur absente des niveaux devient NA :
factor(c(gravite, "critique"), levels = c("léger", "modéré", "sévère"))

# Exercice 2 ------------------------------------------------------------------
cas <- data.frame(
  id = 1:5,
  age = c(12, 45, 67, 33, 80),
  sexe = c("F", "H", "H", "F", "F"),
  vaccine = c(TRUE, FALSE, FALSE, TRUE, TRUE)
)
cas$age[3]                       # 67
cas[cas$vaccine, ]
mean(cas$age[!cas$vaccine])      # 56
cas$senior <- cas$age >= 65
cas

# Exercice 3 ------------------------------------------------------------------
patients <- read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE)
dim(patients)                    # 800 lignes, 13 colonnes
class(patients$date_inclusion)   # "Date" : readr reconnaît le format AAAA-MM-JJ
colSums(is.na(patients))

# Exercice 4 ------------------------------------------------------------------
summary(patients[, c("age", "imc", "pas")])
tab_region <- table(patients$region)
cbind(n = tab_region, pct = round(100 * prop.table(tab_region), 1))
table(patients$sexe, patients$tabac, useNA = "ifany")
patients$tabac <- factor(patients$tabac, levels = c("Jamais", "Ancien", "Actuel"))
table(patients$sexe, patients$tabac, useNA = "ifany")

# Exercice 5 ------------------------------------------------------------------
mean(patients$age[patients$diabete == 1])
mean(patients$age[patients$diabete == 0])
sum(patients$region == "Centre" & patients$pas >= 160)
mean(patients$evenement_cv)
mean(patients$evenement_cv[patients$tabac == "Actuel"], na.rm = TRUE)

fumeurs <- patients[!is.na(patients$tabac) & patients$tabac == "Actuel", ]
dossier <- file.path(tempdir(), "resultats")   # en formation : "resultats"
dir.create(dossier, showWarnings = FALSE)
write_csv(fumeurs, file.path(dossier, "fumeurs.csv"))
# Remarque : sans !is.na(), les lignes où tabac est NA donneraient des lignes vides.


# ############################################################################
# Palier 1 · Initiation — J2 bis — Importer les fichiers du monde réel
# ############################################################################
# ============================================================================
# 1. Cours — J2bis-import-formats.qmd
# ============================================================================

# Diapositive : Objectifs ----------------------------------------------------
library(dplyr)
library(readr)
library(readxl)
library(haven)
chemin <- function(f) here::here("donnees", "formats", f)

# Diapositive : Excel : regarder avant de lire -------------------------------
excel_sheets(chemin("passages_urgences.xlsx"))
read_excel(chemin("passages_urgences.xlsx"), sheet = "Donnees", col_names = FALSE, n_max = 5)

# Diapositive : Excel : lire correctement ------------------------------------
urg <- read_excel(chemin("passages_urgences.xlsx"), sheet = "Donnees", skip = 3)
glimpse(urg)

# Diapositive : Convertir les types ------------------------------------------
urg <- urg |>
  mutate(
    semaine = as.Date(semaine, format = "%d/%m/%Y"),
    across(starts_with(c("passages", "hosp")), as.numeric)
  )
summary(urg$passages_bronchiolite)

# Diapositive : CSV à la française -------------------------------------------
# (produit volontairement une erreur : décommenter pour la voir)
# # Lecture naïve : accents illisibles, une seule colonne
# read_csv(chemin("indicateurs_departements.csv"), show_col_types = FALSE) |> names()

ind <- read_csv2(
  chemin("indicateurs_departements.csv"),
  locale = locale(encoding = "latin1", decimal_mark = ",", grouping_mark = " "),
  na = c("", "NA", "n.d."),
  show_col_types = FALSE
)
ind

# Diapositive : Identifier l'encodage ----------------------------------------
guess_encoding(chemin("indicateurs_departements.csv"))

# Diapositive : Nettoyer les noms de colonnes --------------------------------
nettoyer_noms <- function(x) {
  x |>
    iconv(from = "UTF-8", to = "ASCII//TRANSLIT") |>   # enlève les accents
    tolower() |>
    gsub(pattern = "[^a-z0-9]+", replacement = "_") |>
    gsub(pattern = "^_|_$", replacement = "")
}
names(ind) <- nettoyer_noms(names(ind))
names(ind)

# Diapositive : Dates françaises ---------------------------------------------
ind <- ind |> mutate(date_de_mise_a_jour = as.Date(date_de_mise_a_jour, format = "%d/%m/%Y"))
ind$date_de_mise_a_jour

# Diapositive : Stata, SPSS : les étiquettes ---------------------------------
enq <- read_dta(chemin("enquete_sante.dta"))
str(enq$etat_sante)

# Diapositive : Utiliser les étiquettes --------------------------------------
enq <- enq |>
  mutate(
    sexe = as_factor(sexe),
    etat_sante = as_factor(etat_sante),
    etat_sante = na_if(etat_sante, "Ne sait pas") |> droplevels()
  )
count(enq, etat_sante)

# Diapositive : SAS ----------------------------------------------------------
sas <- read_xpt(chemin("enquete_sante.xpt"))   # format transport SAS
nrow(sas)

# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# read_sas("table.sas7bdat")                     # table SAS native
# read_sas("table.sas7bdat", catalog_file = "formats.sas7bcat")   # avec ses formats
# read_sav(chemin("enquete_sante.sav"))          # SPSS

# Diapositive : Données ouvertes réelles -------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# source("donnees/ouvertes/telecharger_donnees_ouvertes.R")
# readLines("donnees/ouvertes/sentinelles_syndromes_grippaux.csv", n = 3)


# ============================================================================
# 2. Corrigé des exercices — J2bis-corrige.R
# ============================================================================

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


# ############################################################################
# Palier 1 · Initiation — J3 — Manipuler les données avec dplyr
# ############################################################################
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


# ############################################################################
# Palier 1 · Initiation — J4 — Visualiser avec ggplot2
# ############################################################################
# ============================================================================
# 1. Cours — J4-ggplot2.qmd
# ============================================================================

# Diapositive : Objectifs de la journée --------------------------------------
library(dplyr)
library(readr)
library(ggplot2)
patients <- read_csv(here::here("donnees", "patients.csv"))
grippe   <- read_csv(here::here("donnees", "surveillance_grippe.csv"))

# Diapositive : La grammaire des graphiques ----------------------------------
# (extrait de code présenté sur la diapositive, non exécuté)
# ggplot(data = <DONNÉES>, aes(x = <VAR>, y = <VAR>, colour = <VAR>)) +
#   <GEOM>() +
#   <AUTRES COUCHES>

# Diapositive : Histogramme --------------------------------------------------
ggplot(patients, aes(x = age)) +
  geom_histogram(binwidth = 5, fill = "steelblue", colour = "white")

# Diapositive : Barres -------------------------------------------------------
ggplot(patients, aes(x = region, fill = sexe)) +
  geom_bar(position = "dodge")

# Diapositive : Boîtes à moustaches ------------------------------------------
ggplot(patients, aes(x = tabac, y = pas)) +
  geom_boxplot() +
  labs(x = "Statut tabagique", y = "PAS (mmHg)")

# Diapositive : Nuage de points ----------------------------------------------
ggplot(patients, aes(x = age, y = pas, colour = sexe)) +
  geom_point(alpha = 0.4) +
  geom_smooth(method = "lm", se = TRUE)

# Diapositive : Courbe épidémique de surveillance ----------------------------
grippe_nat <- grippe |>
  group_by(saison, annee, semaine) |>
  summarise(cas = sum(cas), .groups = "drop") |>
  mutate(rang = ifelse(semaine >= 40, semaine - 39, semaine + 13))

ggplot(grippe_nat, aes(x = rang, y = cas, colour = saison)) +
  geom_line(linewidth = 1) +
  labs(x = "Semaines depuis la semaine 40", y = "Cas hebdomadaires")

# Diapositive : Facettes -----------------------------------------------------
grippe |>
  mutate(incidence = cas / population * 1e5,
         rang = ifelse(semaine >= 40, semaine - 39, semaine + 13)) |>
  ggplot(aes(x = rang, y = incidence, colour = saison)) +
  geom_line() +
  facet_wrap(~ region)

# Diapositive : Titres et thème ----------------------------------------------
ggplot(patients, aes(x = imc)) +
  geom_density(fill = "darkorange", alpha = 0.5, na.rm = TRUE) +
  geom_vline(xintercept = 30, linetype = "dashed") +
  labs(title = "Distribution de l'IMC dans la cohorte",
       subtitle = "Ligne pointillée : seuil d'obésité",
       x = "IMC (kg/m²)", y = "Densité",
       caption = "Source : données simulées") +
  theme_minimal(base_size = 14)

# Diapositive : Exporter -----------------------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# g <- ggplot(patients, aes(age)) + geom_histogram()
# ggsave("figures/histogramme_age.png", g, width = 8, height = 5, dpi = 300)


# ============================================================================
# 2. Corrigé des exercices — J4-corrige.R
# ============================================================================

# J4 — Corrigé : visualiser avec ggplot2
# Palier 1 · Initiation
library(dplyr)
library(readr)
library(ggplot2)

patients <- read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE)
grippe   <- read_csv(here::here("donnees", "surveillance_grippe.csv"),
                     show_col_types = FALSE)

# Exercice 1 ------------------------------------------------------------------
ggplot(patients, aes(pas)) +
  geom_histogram(binwidth = 5, fill = "steelblue", colour = "white")

ggplot(patients, aes(pas)) +
  geom_histogram(binwidth = 5, fill = "steelblue", colour = "white") +
  facet_wrap(~ sexe)

ggplot(patients, aes(imc, fill = factor(diabete))) +
  geom_density(alpha = 0.4, na.rm = TRUE) +
  labs(fill = "Diabète")

# Exercice 2 ------------------------------------------------------------------
ggplot(patients, aes(region, age)) + geom_boxplot()

ggplot(patients, aes(tabac, fill = sexe)) + geom_bar(position = "dodge")

ggplot(patients, aes(tabac, fill = sexe)) +
  geom_bar(position = "fill") +
  labs(y = "Proportion")
# Le graphique en proportions montre la répartition par sexe au sein de chaque
# statut tabagique, indépendamment de la taille des groupes.

# Exercice 3 ------------------------------------------------------------------
ggplot(patients, aes(age, pas, colour = factor(diabete))) +
  geom_point(alpha = 0.4) +
  geom_smooth(method = "lm", formula = y ~ x) +
  labs(title = "La pression artérielle augmente avec l'âge",
       x = "Âge (années)", y = "PAS (mmHg)", colour = "Diabète") +
  theme_bw()

# Exercice 4 ------------------------------------------------------------------
diab_region <- patients |>
  group_by(region) |>
  summarise(pct = 100 * mean(diabete))

ggplot(diab_region, aes(x = pct, y = reorder(region, pct))) +
  geom_col(fill = "darkred") +
  geom_text(aes(label = sprintf("%.1f %%", pct)), hjust = -0.1) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.15))) +
  labs(x = "Diabétiques (%)", y = NULL)

# Exercice 5 ------------------------------------------------------------------
g <- grippe |>
  mutate(
    incidence = cas / population * 1e5,
    rang = ifelse(semaine >= 40, semaine - 39, semaine + 13)
  ) |>
  ggplot(aes(rang, incidence, colour = saison)) +
  geom_line(linewidth = 0.8) +
  geom_hline(yintercept = 180, linetype = "dashed") +
  facet_wrap(~ region) +
  scale_colour_viridis_d(end = 0.85) +
  labs(title = "Incidence hebdomadaire des syndromes grippaux",
       x = "Semaine de la saison (1 = semaine 40)",
       y = "Cas pour 100 000 habitants", colour = "Saison") +
  theme_minimal()
g
ggsave(file.path(tempdir(), "grippe_regions.png"), g,
       width = 20, height = 12, units = "cm", dpi = 300)


# ############################################################################
# Palier 1 · Initiation — J5 — Décrire et tester
# ############################################################################
# ============================================================================
# 1. Cours — J5-statistiques.qmd
# ============================================================================

# Diapositive : Objectifs de la journée --------------------------------------
library(dplyr)
library(readr)
patients <- read_csv(here::here("donnees", "patients.csv"))

# Diapositive : Variables quantitatives --------------------------------------
patients |>
  summarise(
    moyenne = mean(pas), ecart_type = sd(pas),
    mediane = median(pas),
    q1 = quantile(pas, 0.25), q3 = quantile(pas, 0.75),
    min = min(pas), max = max(pas)
  )

# Diapositive : Variables qualitatives ---------------------------------------
tab <- table(patients$tabac, useNA = "ifany")
cbind(effectif = tab, pourcentage = round(100 * prop.table(tab), 1))

# Diapositive : Intervalle de confiance d'une moyenne ------------------------
t.test(patients$pas)$conf.int

# Diapositive : Intervalle de confiance d'une proportion ---------------------
n_diab <- sum(patients$diabete)
binom.test(n_diab, nrow(patients))$conf.int   # méthode exacte
prop.test(n_diab, nrow(patients))$conf.int    # approximation (Wilson)

# Diapositive : Test t : PAS selon le sexe -----------------------------------
t.test(pas ~ sexe, data = patients)

# Diapositive : Wilcoxon -----------------------------------------------------
wilcox.test(imc ~ diabete, data = patients)

# Diapositive : Khi-deux : diabète selon le tabac ----------------------------
tab <- table(patients$tabac, patients$diabete)
tab
chisq.test(tab)

# Diapositive : Fisher sur un petit échantillon ------------------------------
petit <- matrix(c(7, 2, 3, 8), nrow = 2,
                dimnames = list(expose = c("oui", "non"), malade = c("oui", "non")))
fisher.test(petit)

# Diapositive : Corrélation --------------------------------------------------
cor.test(patients$age, patients$pas, method = "pearson")

# Diapositive : Tableau descriptif par groupe --------------------------------
patients |>
  group_by(diabete) |>
  summarise(
    n = n(),
    age = sprintf("%.1f (%.1f)", mean(age), sd(age)),
    pas = sprintf("%.0f (%.0f)", mean(pas), sd(pas)),
    hommes = sprintf("%d (%.0f %%)", sum(sexe == "H"), 100 * mean(sexe == "H"))
  )

# Diapositive : Tableaux de qualité publication : gtsummary ------------------
library(gtsummary)
theme_gtsummary_language("fr", decimal.mark = ",", big.mark = " ")

patients |>
  select(age, sexe, imc, pas, tabac, diabete) |>
  tbl_summary(
    by = diabete,
    label = list(age ~ "Âge (années)", sexe ~ "Sexe", imc ~ "IMC (kg/m²)",
                 pas ~ "PAS (mmHg)", tabac ~ "Tabagisme"),
    statistic = list(all_continuous() ~ "{mean} ({sd})"),
    missing_text = "Manquant"
  ) |>
  add_p() |>
  add_overall() |>
  modify_spanning_header(all_stat_cols(FALSE) ~ "**Diabète**") |>
  bold_labels()

# Diapositive : Choisir les tests et exporter vers Word ----------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# tableau <- patients |> select(age, sexe, diabete) |> tbl_summary(by = diabete)
# tableau |>
#   as_flex_table() |>
#   flextable::save_as_docx(path = "resultats/table1.docx")

# Diapositive : Tests multiples ----------------------------------------------
p.adjust(c(0.01, 0.04, 0.03, 0.20), method = "holm")


# ============================================================================
# 2. Corrigé des exercices — J5-corrige-gtsummary.R
# ============================================================================

# J5 — Corrigé de l'exercice 6 : « Table 1 » avec gtsummary
# Palier 1 · Initiation
library(dplyr)
library(readr)
library(gtsummary)

theme_gtsummary_language("fr", decimal.mark = ",", big.mark = " ")

patients <- read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE) |>
  mutate(
    evenement_cv = factor(evenement_cv, levels = 0:1, labels = c("Sans événement", "Événement CV")),
    sexe = factor(sexe, levels = c("F", "H"), labels = c("Femme", "Homme")),
    tabac = factor(tabac, levels = c("Jamais", "Ancien", "Actuel")),
    activite_physique = factor(activite_physique, levels = c("Faible", "Moderee", "Elevee"),
                               labels = c("Faible", "Modérée", "Élevée")),
    diabete = diabete == 1
  )

table1 <- patients |>
  select(evenement_cv, age, sexe, region, imc, pas, cholesterol, diabete, tabac,
         activite_physique) |>
  tbl_summary(
    by = evenement_cv,
    label = list(
      age ~ "Âge (années)", sexe ~ "Sexe", region ~ "Région",
      imc ~ "IMC (kg/m²)", pas ~ "PAS (mmHg)", cholesterol ~ "Cholestérol (g/L)",
      diabete ~ "Diabète", tabac ~ "Tabagisme", activite_physique ~ "Activité physique"
    ),
    statistic = list(c(age, pas) ~ "{mean} ({sd})",
                     c(imc, cholesterol) ~ "{median} [{p25} ; {p75}]"),
    digits = list(all_continuous() ~ 1),
    missing = "ifany",
    missing_text = "Manquant"
  ) |>
  add_overall(col_label = "**Total**  \nN = {N}") |>
  add_p(pvalue_fun = label_style_pvalue(digits = 3)) |>
  bold_labels()

table1

fichier <- file.path(tempdir(), "table1.docx")   # en formation : "resultats/table1.docx"
table1 |>
  as_flex_table() |>
  flextable::save_as_docx(path = fichier)
file.exists(fichier)

# Question 5 :
# - gtsummary : rapide, homogène, tests choisis automatiquement, export direct,
#   valeurs manquantes signalées ; idéal pour un article ou un rapport.
# - Tableau manuel : contrôle total de chaque statistique et compréhension de
#   ce qui est calculé ; utile pour des présentations non standard.
# Dans tous les cas, vérifier les tests retenus par add_p() (Wilcoxon par défaut
# pour les variables continues).


# ============================================================================
# 2. Corrigé des exercices — J5-corrige.R
# ============================================================================

# J5 — Corrigé : décrire et tester
# Palier 1 · Initiation
library(dplyr)
library(readr)

patients <- read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE)

# Exercice 1 ------------------------------------------------------------------
patients |>
  summarise(
    moyenne = mean(cholesterol, na.rm = TRUE),
    ecart_type = sd(cholesterol, na.rm = TRUE),
    mediane = median(cholesterol, na.rm = TRUE),
    iiq = IQR(cholesterol, na.rm = TRUE)
  )
tab <- table(patients$activite_physique)
cbind(n = tab, pct = round(100 * prop.table(tab), 1))
t.test(patients$pas)$conf.int
fumeurs <- sum(patients$tabac == "Actuel", na.rm = TRUE)
binom.test(fumeurs, sum(!is.na(patients$tabac)))$conf.int

# Exercice 2 ------------------------------------------------------------------
tt <- t.test(pas ~ diabete, data = patients)
tt
diff(rev(tt$estimate))   # diabétiques - non diabétiques
tt$conf.int              # IC de (groupe 0 - groupe 1)

# Cholestérol : distribution proche de la normale et n grand -> test t de Welch.
t.test(cholesterol ~ sexe, data = patients)
# Le test de Wilcoxon serait une alternative robuste :
wilcox.test(cholesterol ~ sexe, data = patients)

# Exercice 3 ------------------------------------------------------------------
tab_ap <- table(patients$activite_physique, patients$diabete)
chisq.test(tab_ap)$expected   # tous >= 5 : le khi-deux est valide
chisq.test(tab_ap)
chisq.test(table(patients$sexe, patients$evenement_cv))

# Exercice 4 ------------------------------------------------------------------
epi <- read_csv(here::here("donnees", "epidemie_gastro.csv"), show_col_types = FALSE)
mean(epi$malade)   # taux d'attaque global

aliments <- c("salade_composee", "poulet_basquaise", "mousse_chocolat", "eau_robinet")
for (a in aliments) {
  tab <- table(expose = epi[[a]], malade = epi$malade)
  cat("\n====", a, "====\n")
  print(tab)
  ta_expose     <- tab["1", "1"] / sum(tab["1", ])
  ta_non_expose <- tab["0", "1"] / sum(tab["0", ])
  cat(sprintf("Taux d'attaque exposés : %.1f %% ; non exposés : %.1f %%\n",
              100 * ta_expose, 100 * ta_non_expose))
  print(chisq.test(tab)$p.value)
}
# La mousse au chocolat présente le plus fort écart de taux d'attaque
# et l'association de loin la plus significative : c'est l'aliment suspect.

# Exercice 5 ------------------------------------------------------------------
vars <- c("age", "imc", "pas", "cholesterol")
round(cor(patients[, vars], use = "complete.obs"), 2)

paires <- combn(vars, 2, simplify = FALSE)
resultats <- data.frame(
  paire = sapply(paires, paste, collapse = " / "),
  r = sapply(paires, function(p) cor.test(patients[[p[1]]], patients[[p[2]]])$estimate),
  p = sapply(paires, function(p) cor.test(patients[[p[1]]], patients[[p[2]]])$p.value)
)
resultats$p_holm <- p.adjust(resultats$p, method = "holm")
resultats

