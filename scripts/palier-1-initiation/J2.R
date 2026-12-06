# ============================================================================
# Palier 1 · Initiation — J2 — Structures de données et import
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-1-initiation/cours/J2-structures-import.qmd
#   palier-1-initiation/corriges/J2-corrige.R
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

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

