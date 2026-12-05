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
