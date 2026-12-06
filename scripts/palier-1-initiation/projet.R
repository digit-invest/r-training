# ============================================================================
# Palier 1 · Initiation — Projet de synthèse
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-1-initiation/projet/projet-initiation-corrige.R
#
# Ces fichiers sont faits pour être utilisés séparément, à leur place dans le
# dépôt : ce récapitulatif sert à les lire d'un bloc, pas à être exécuté tel quel.
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

# ============================================================================
# Fichier palier-1-initiation/projet/projet-initiation-corrige.R
# ============================================================================

# Projet palier 1 — Corrigé : portrait d'une cohorte cardiovasculaire
library(dplyr)
library(readr)
library(ggplot2)

dossier_figures <- file.path(tempdir(), "figures")   # en formation : "figures"
dir.create(dossier_figures, showWarnings = FALSE)

# 1. Import et contrôle qualité -----------------------------------------------
patients <- read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE)
str(patients)
colSums(is.na(patients))
summary(patients[, c("age", "imc", "pas", "cholesterol", "delai_suivi_jours")])
# Plausibilité : âges 30-90, IMC et PAS dans des plages cliniquement possibles.
stopifnot(all(patients$age >= 18), all(patients$pas > 70 & patients$pas < 260))

patients <- patients |>
  mutate(
    sexe = factor(sexe, levels = c("F", "H"), labels = c("Femme", "Homme")),
    tabac = factor(tabac, levels = c("Jamais", "Ancien", "Actuel")),
    activite_physique = factor(activite_physique,
                               levels = c("Faible", "Moderee", "Elevee")),
    classe_age = cut(age, c(0, 45, 65, 75, Inf), right = FALSE,
                     labels = c("<45", "45-64", "65-74", "75+")),
    classe_imc = cut(imc, c(0, 18.5, 25, 30, Inf), right = FALSE,
                     labels = c("Maigreur", "Normal", "Surpoids", "Obésité")),
    hta = pas >= 140,
    obese = imc >= 30,
    pa = delai_suivi_jours / 365.25
  )

# 2. Tableau descriptif -----------------------------------------------------
moy_sd <- function(x) sprintf("%.1f (%.1f)", mean(x, na.rm = TRUE), sd(x, na.rm = TRUE))
n_pct <- function(x) {
  tab <- table(x, useNA = "ifany")
  data.frame(modalite = names(tab),
             valeur = sprintf("%d (%.1f %%)", as.integer(tab), 100 * prop.table(tab)))
}
quanti <- data.frame(
  variable = c("Âge, moyenne (ET)", "IMC, moyenne (ET)", "PAS, moyenne (ET)"),
  modalite = "",
  valeur = c(moy_sd(patients$age), moy_sd(patients$imc), moy_sd(patients$pas))
)
quali <- bind_rows(lapply(
  c("sexe", "region", "classe_imc", "diabete", "tabac", "activite_physique"),
  function(v) cbind(variable = v, n_pct(patients[[v]]))
))
tableau1 <- bind_rows(quanti, quali)
print(tableau1, row.names = FALSE)

# 3. Facteurs de risque ------------------------------------------------------
prevalence <- function(x) {
  x <- x[!is.na(x)]
  ic <- binom.test(sum(x), length(x))$conf.int
  sprintf("%.1f %% [%.1f ; %.1f]", 100 * mean(x), 100 * ic[1], 100 * ic[2])
}
data.frame(
  facteur = c("HTA", "Obésité", "Diabète"),
  prevalence_ic95 = c(prevalence(patients$hta), prevalence(patients$obese),
                      prevalence(patients$diabete == 1))
)
chisq.test(table(patients$sexe, patients$hta))
chisq.test(table(patients$sexe, patients$obese))
chisq.test(table(patients$sexe, patients$diabete))

# 4. Événements cardiovasculaires ---------------------------------------------
mean(patients$evenement_cv)
taux <- function(d) {
  d |> summarise(evenements = sum(evenement_cv), pa = sum(pa), .groups = "drop") |>
    mutate(taux_1000pa = 1000 * evenements / pa)
}
taux(patients)
taux(group_by(patients, classe_age))
taux(group_by(patients, sexe))
taux(group_by(filter(patients, !is.na(tabac)), tabac))
chisq.test(table(patients$tabac, patients$evenement_cv))
# Interprétation : le taux d'événements augmente nettement avec l'âge, il est
# plus élevé chez les hommes et chez les fumeurs actuels.

# 5. Visualisations ---------------------------------------------------------
g1 <- ggplot(patients, aes(age, fill = sexe)) +
  geom_histogram(binwidth = 5, colour = "white") +
  facet_wrap(~ sexe) +
  labs(title = "Distribution de l'âge par sexe", x = "Âge (années)", y = "Effectif") +
  theme_minimal() + theme(legend.position = "none")

g2 <- ggplot(patients, aes(age, pas)) +
  geom_point(alpha = 0.3) +
  geom_smooth(method = "lm", formula = y ~ x) +
  geom_hline(yintercept = 140, linetype = "dashed", colour = "red") +
  labs(title = "La PAS augmente avec l'âge", x = "Âge (années)", y = "PAS (mmHg)") +
  theme_minimal()

g3 <- patients |>
  filter(!is.na(tabac)) |>
  group_by(classe_age, tabac) |>
  taux() |>
  ggplot(aes(classe_age, taux_1000pa, fill = tabac)) +
  geom_col(position = "dodge") +
  scale_fill_brewer(palette = "Reds") +
  labs(title = "Incidence des événements CV par âge et tabac",
       x = "Classe d'âge", y = "Taux pour 1 000 personnes-années", fill = "Tabac") +
  theme_minimal()

ggsave(file.path(dossier_figures, "age_sexe.png"), g1, width = 8, height = 5)
ggsave(file.path(dossier_figures, "pas_age.png"), g2, width = 8, height = 5)
ggsave(file.path(dossier_figures, "incidence_age_tabac.png"), g3, width = 8, height = 5)

