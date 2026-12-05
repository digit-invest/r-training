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
