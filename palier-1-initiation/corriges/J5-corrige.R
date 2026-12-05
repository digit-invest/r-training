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
