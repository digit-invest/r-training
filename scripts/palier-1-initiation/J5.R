# ============================================================================
# Palier 1 · Initiation — J5 — Décrire et tester
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-1-initiation/cours/J5-statistiques.qmd
#   palier-1-initiation/corriges/J5-corrige-gtsummary.R
#   palier-1-initiation/corriges/J5-corrige.R
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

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

