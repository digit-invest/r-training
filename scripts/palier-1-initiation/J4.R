# ============================================================================
# Palier 1 · Initiation — J4 — Visualiser avec ggplot2
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-1-initiation/cours/J4-ggplot2.qmd
#   palier-1-initiation/corriges/J4-corrige.R
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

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

