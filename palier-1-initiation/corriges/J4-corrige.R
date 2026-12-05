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
