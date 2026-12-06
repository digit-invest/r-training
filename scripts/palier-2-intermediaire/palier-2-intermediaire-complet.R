# ============================================================================
# Palier 2 · Intermédiaire — tous les jours
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-2-intermediaire/cours/ et palier-2-intermediaire/corriges/
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

# ############################################################################
# Palier 2 · Intermédiaire — J1 — Nettoyer et restructurer les données
# ############################################################################
# ============================================================================
# 1. Cours — J1-nettoyage.qmd
# ============================================================================

# Diapositive : Objectifs de la journée --------------------------------------
library(dplyr)
library(tidyr)
library(readr)
library(stringr)
library(lubridate)

# Diapositive : Format large -------------------------------------------------
essai <- read_csv(here::here("donnees", "essai_hta.csv"), show_col_types = FALSE)
head(essai, 3)

# Diapositive : `pivot_longer()` : du large au long --------------------------
essai_long <- essai |>
  pivot_longer(
    cols = starts_with("pas_m"),
    names_to = "mois",
    names_prefix = "pas_m",
    names_transform = list(mois = as.integer),
    values_to = "pas"
  )
head(essai_long, 5)

# Diapositive : `pivot_wider()` : du long au large ---------------------------
essai_long |>
  group_by(bras, mois) |>
  summarise(pas = round(mean(pas, na.rm = TRUE), 1), .groups = "drop") |>
  pivot_wider(names_from = mois, values_from = pas, names_prefix = "M")

# Diapositive : Nettoyer du texte : `stringr` --------------------------------
epi <- read_csv(here::here("donnees", "epidemie_gastro.csv"), show_col_types = FALSE,
                col_types = readr::cols(date_heure_debut = readr::col_character()))
table(epi$sexe)

epi <- epi |>
  mutate(sexe = str_to_upper(str_trim(sexe)),
         sexe = str_sub(sexe, 1, 1),
         sexe = recode(sexe, M = "H"))
table(epi$sexe)

# Diapositive : Fonctions `stringr` utiles -----------------------------------
x <- c("Diarrhee;Fievre", " vomissements ", "DIARRHEE")
str_to_lower(x)
str_trim(x)
str_detect(str_to_lower(x), "diarrhee")
str_replace_all("a-b-c", "-", "_")
str_split("diarrhee;fievre", ";")[[1]]

# Diapositive : Dates et heures : `lubridate` --------------------------------
d <- ymd("2025-06-14")
d + days(3)
wday(d, label = TRUE)
isoweek(d)
dh <- ymd_hm("2025-06-15 18:40")
as.numeric(difftime(dh, ymd_hm("2025-06-14 12:30"), units = "hours"))

# Diapositive : Incubation de l'épidémie -------------------------------------
epi <- epi |>
  mutate(
    debut = ymd_hm(date_heure_debut),
    incubation_h = as.numeric(difftime(debut, ymd_hm("2025-06-14 12:30"),
                                       units = "hours"))
  )
summary(epi$incubation_h)

# Diapositive : Valeurs aberrantes -------------------------------------------
summary(epi$age)
epi |> filter(age < 0 | age > 110 | is.na(age)) |> select(id, age)

epi <- epi |> mutate(age = if_else(age < 0 | age > 110, NA_real_, age))
summary(epi$age)

# Diapositive : Valeurs manquantes avec `tidyr` ------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# drop_na(df, age, sexe)                # retire les lignes avec NA dans ces colonnes
# replace_na(df, list(hospitalise = 0)) # remplace les NA
# fill(df, centre, .direction = "down") # recopie la dernière valeur connue


# ============================================================================
# 2. Corrigé des exercices — J1-corrige.R
# ============================================================================

# J1 — Corrigé : nettoyer et restructurer
# Palier 2 · Intermédiaire
library(dplyr)
library(tidyr)
library(readr)
library(stringr)
library(lubridate)
library(ggplot2)

# Exercice 1 ------------------------------------------------------------------
epi <- read_csv(here::here("donnees", "epidemie_gastro.csv"), show_col_types = FALSE,
                col_types = readr::cols(date_heure_debut = readr::col_character()))
table(epi$sexe, useNA = "ifany")
epi <- epi |>
  mutate(sexe = str_to_upper(str_trim(sexe)),
         sexe = case_when(
           str_starts(sexe, "F") ~ "F",
           str_starts(sexe, "H") | sexe == "M" ~ "H",
           TRUE ~ NA_character_
         ))
table(epi$sexe, useNA = "ifany")

aberrants <- epi$age < 0 | epi$age > 110
sum(aberrants, na.rm = TRUE)     # 2 corrections (le NA initial reste NA)
epi <- epi |> mutate(age = if_else(age < 0 | age > 110, NA_real_, age))

repas <- ymd_hm("2025-06-14 12:30", tz = "Europe/Paris")
epi <- epi |>
  mutate(debut = ymd_hm(date_heure_debut, tz = "Europe/Paris"),
         incubation_h = as.numeric(difftime(debut, repas, units = "hours")))
summary(epi$incubation_h[epi$malade == 1])

epi |> count(malade, date_manquante = is.na(debut))
# Tous les malades ont une date de début ; aucun non-malade n'en a.

# Exercice 2 ------------------------------------------------------------------
epi <- epi |>
  mutate(
    diarrhee     = str_detect(symptomes, "diarrhee"),
    vomissements = str_detect(symptomes, "vomissements"),
    fievre       = str_detect(symptomes, "fievre")
  )
epi |>
  filter(malade == 1) |>
  summarise(across(c(diarrhee, vomissements, fievre), mean))

epi |>
  filter(malade == 1) |>
  separate_longer_delim(symptomes, delim = ";") |>
  count(symptomes, sort = TRUE)

# Exercice 3 ------------------------------------------------------------------
essai <- read_csv(here::here("donnees", "essai_hta.csv"), show_col_types = FALSE)
essai_long <- essai |>
  pivot_longer(starts_with("pas_m"), names_to = "mois", names_prefix = "pas_m",
               names_transform = list(mois = as.integer), values_to = "pas")

essai_long |>
  group_by(bras, mois) |>
  summarise(pas = mean(pas, na.rm = TRUE), .groups = "drop") |>
  pivot_wider(names_from = mois, values_from = pas, names_prefix = "M")

essai_long |> group_by(mois) |> summarise(manquantes = sum(is.na(pas)))

# Exercice 4 ------------------------------------------------------------------
centres <- tibble(
  centre = sprintf("C%02d", 1:10),
  ville = c("Lille", "Marseille", "Strasbourg", "Nantes", "Tours",
            "Amiens", "Nice", "Metz", "Rennes", "Orléans")
)
essai_villes <- essai |> left_join(centres, by = "centre")
sum(is.na(essai_villes$ville))
essai |> anti_join(centres, by = "centre") |> distinct(centre)   # C11 et C12

# Exercice 5 ------------------------------------------------------------------
variation <- essai_long |>
  filter(mois %in% c(0, 12)) |>
  pivot_wider(names_from = mois, values_from = pas, names_prefix = "m") |>
  mutate(delta = m12 - m0)
t.test(delta ~ bras, data = variation)

essai_long |>
  group_by(bras, mois) |>
  summarise(moy = mean(pas, na.rm = TRUE),
            se = sd(pas, na.rm = TRUE) / sqrt(sum(!is.na(pas))),
            .groups = "drop") |>
  ggplot(aes(mois, moy, colour = bras)) +
  geom_line() + geom_point() +
  geom_errorbar(aes(ymin = moy - 1.96 * se, ymax = moy + 1.96 * se), width = 0.3) +
  scale_x_continuous(breaks = c(0, 3, 6, 12)) +
  labs(x = "Mois", y = "PAS moyenne (mmHg)", colour = "Bras")


# ############################################################################
# Palier 2 · Intermédiaire — J2 — Programmer en R
# ############################################################################
# ============================================================================
# 1. Cours — J2-programmation.qmd
# ============================================================================

# Diapositive : Objectifs de la journée --------------------------------------
library(dplyr)
library(purrr)
library(readr)

# Diapositive : Anatomie d'une fonction --------------------------------------
taux_incidence <- function(cas, population, pour = 1e5) {
  cas / population * pour
}
taux_incidence(342, 1250000)
taux_incidence(342, 1250000, pour = 1000)

# Diapositive : Renvoyer plusieurs valeurs -----------------------------------
taux_ic <- function(cas, population, pour = 1e5, niveau = 0.95) {
  ic <- poisson.test(cas, population, conf.level = niveau)$conf.int
  data.frame(
    taux = cas / population * pour,
    ic_bas = ic[1] * pour,
    ic_haut = ic[2] * pour
  )
}
taux_ic(342, 1250000)

# Diapositive : Conditions ---------------------------------------------------
classer_imc <- function(imc) {
  if (is.na(imc)) {
    NA_character_
  } else if (imc < 18.5) {
    "Maigreur"
  } else if (imc < 25) {
    "Normal"
  } else {
    "Surpoids ou obésité"
  }
}
classer_imc(23)

# Diapositive : Code défensif ------------------------------------------------
# (produit volontairement une erreur : décommenter pour la voir)
# taux_incidence <- function(cas, population, pour = 1e5) {
#   stopifnot(is.numeric(cas), is.numeric(population))
#   if (any(population <= 0)) stop("La population doit être strictement positive.")
#   if (any(cas > population)) warning("Plus de cas que d'habitants : vérifiez les données.")
#   cas / population * pour
# }
# taux_incidence(10, 0)

# Diapositive : Boucles `for` ------------------------------------------------
regions <- c("Nord", "Sud", "Est")
for (r in regions) {
  cat("Traitement de la région", r, "\n")
}

resultats <- numeric(length(regions))   # pré-allouer !
for (i in seq_along(regions)) {
  resultats[i] <- nchar(regions[i])
}
resultats

# Diapositive : `purrr::map()` : appliquer une fonction à chaque élément -----
map(1:3, function(x) x^2)
map_dbl(1:3, \(x) x^2)          # \(x) est un raccourci pour function(x)
map_chr(c(17, 24, 31), classer_imc)

# Diapositive : Un cas réel : un modèle par région ---------------------------
patients <- read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE)
patients |>
  split(~ region) |>
  map(\(d) lm(pas ~ age, data = d)) |>
  map_dbl(\(m) coef(m)["age"])

# Diapositive : Lire plusieurs fichiers --------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# fichiers <- list.files("donnees/brutes", pattern = "\\.csv$", full.names = TRUE)
# tout <- fichiers |>
#   set_names(basename) |>
#   map(read_csv) |>
#   list_rbind(names_to = "fichier")

# Diapositive : Appliquer une fonction à plusieurs colonnes : `across()` -----
patients |>
  group_by(sexe) |>
  summarise(across(c(age, imc, pas), \(x) mean(x, na.rm = TRUE)))


# ============================================================================
# 2. Corrigé des exercices — J2-corrige.R
# ============================================================================

# J2 — Corrigé : programmer
# Palier 2 · Intermédiaire
library(dplyr)
library(purrr)
library(readr)

# Exercice 1 ------------------------------------------------------------------
imc <- function(poids, taille_cm) {
  poids / (taille_cm / 100)^2
}
celsius_vers_fahrenheit <- function(t) t * 9 / 5 + 32
imc(c(60, 85), c(165, 180))
celsius_vers_fahrenheit(c(37, 38.5, 40))

# Exercice 2 ------------------------------------------------------------------
taux_ic <- function(cas, pt, pour = 1000, niveau = 0.95) {
  stopifnot(is.numeric(cas), is.numeric(pt), length(cas) == 1, length(pt) == 1)
  if (pt <= 0) stop("`pt` doit être strictement positif.")
  ic <- poisson.test(cas, pt, conf.level = niveau)$conf.int
  data.frame(cas = cas, pt = pt, taux = cas / pt * pour,
             ic_bas = ic[1] * pour, ic_haut = ic[2] * pour)
}
taux_ic(200, 2900)

# Exercice 3 ------------------------------------------------------------------
risque_relatif <- function(a, b, c, d, niveau = 0.95) {
  if (any(c(a, b, c, d) == 0)) {
    warning("Une case vaut 0 : RR non calculable par la méthode de Katz.")
    return(data.frame(rr = NA_real_, ic_bas = NA_real_, ic_haut = NA_real_))
  }
  rr <- (a / (a + b)) / (c / (c + d))
  se <- sqrt(1 / a - 1 / (a + b) + 1 / c - 1 / (c + d))
  z <- qnorm(1 - (1 - niveau) / 2)
  data.frame(rr = rr, ic_bas = exp(log(rr) - z * se), ic_haut = exp(log(rr) + z * se))
}
risque_relatif(62, 11, 31, 136)   # RR ≈ 4,6

# Exercice 4 ------------------------------------------------------------------
epi <- read_csv(here::here("donnees", "epidemie_gastro.csv"), show_col_types = FALSE)
aliments <- c("salade_composee", "poulet_basquaise", "mousse_chocolat", "eau_robinet")

rr_aliment <- function(aliment) {
  x <- epi[[aliment]]
  y <- epi$malade
  risque_relatif(a = sum(x == 1 & y == 1), b = sum(x == 1 & y == 0),
                 c = sum(x == 0 & y == 1), d = sum(x == 0 & y == 0))
}

# Avec une boucle for
for (a in aliments) {
  cat(a, ":", round(rr_aliment(a)$rr, 2), "\n")
}

# Avec purrr
aliments |>
  set_names() |>
  map(rr_aliment) |>
  list_rbind(names_to = "aliment")

# Exercice 5 ------------------------------------------------------------------
tableau_rr <- function(donnees, expositions, maladie) {
  stopifnot(is.data.frame(donnees), all(c(expositions, maladie) %in% names(donnees)))
  y <- donnees[[maladie]]
  map(expositions, function(e) {
    x <- donnees[[e]]
    ok <- !is.na(x) & !is.na(y)
    x <- x[ok]; yy <- y[ok]
    a <- sum(x == 1 & yy == 1); b <- sum(x == 1 & yy == 0)
    c <- sum(x == 0 & yy == 1); d <- sum(x == 0 & yy == 0)
    cbind(
      data.frame(exposition = e, exposes = a + b,
                 ta_exposes = a / (a + b), ta_non_exposes = c / (c + d)),
      risque_relatif(a, b, c, d)
    )
  }) |>
    list_rbind() |>
    arrange(desc(rr))
}
tableau_rr(epi, aliments, "malade")


# ############################################################################
# Palier 2 · Intermédiaire — J3 — Modèles de régression
# ############################################################################
# ============================================================================
# 1. Cours — J3-regression.qmd
# ============================================================================

# Diapositive : Objectifs de la journée --------------------------------------
library(dplyr)
library(readr)
library(broom)
library(ggplot2)
patients <- read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE) |>
  mutate(tabac = factor(tabac, levels = c("Jamais", "Ancien", "Actuel")),
         sexe = factor(sexe, levels = c("F", "H")))

# Diapositive : Régression linéaire simple -----------------------------------
m1 <- lm(pas ~ age, data = patients)
summary(m1)

# Diapositive : Régression linéaire multiple ---------------------------------
m2 <- lm(pas ~ age + sexe + imc + diabete + tabac, data = patients)
tidy(m2, conf.int = TRUE) |> mutate(across(where(is.numeric), \(x) round(x, 3)))

# Diapositive : Variables catégorielles --------------------------------------
# Les deux modèles doivent être ajustés sur les mêmes observations
m2_reduit <- lm(pas ~ age + sexe + imc + diabete, data = model.frame(m2))
anova(m2_reduit, m2)

# Diapositive : Diagnostic ---------------------------------------------------
par(mfrow = c(2, 2))
plot(m2)

# Diapositive : Qualité d'ajustement -----------------------------------------
glance(m2) |> select(r.squared, adj.r.squared, AIC, nobs)

# Diapositive : Régression logistique ----------------------------------------
m3 <- glm(diabete ~ age + sexe + imc, data = patients, family = binomial)
tidy(m3, exponentiate = TRUE, conf.int = TRUE)

# Diapositive : Interaction --------------------------------------------------
m4 <- lm(pas ~ age * sexe, data = patients)
tidy(m4)

# Diapositive : Prédictions --------------------------------------------------
nouveaux <- data.frame(age = c(50, 70), sexe = factor(c("F", "H"), levels = c("F", "H")),
                       imc = c(24, 31))
predict(m3, newdata = nouveaux, type = "response")   # probabilités

# Diapositive : Visualiser un modèle -----------------------------------------
augment(m1) |>
  ggplot(aes(age, pas)) +
  geom_point(alpha = 0.3) +
  geom_line(aes(y = .fitted), colour = "red", linewidth = 1)


# ============================================================================
# 2. Corrigé des exercices — J3-corrige.R
# ============================================================================

# J3 — Corrigé : modèles de régression
# Palier 2 · Intermédiaire
library(dplyr)
library(readr)
library(broom)
library(ggplot2)

patients <- read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE) |>
  mutate(
    sexe = factor(sexe, levels = c("F", "H")),
    tabac = factor(tabac, levels = c("Jamais", "Ancien", "Actuel")),
    activite_physique = factor(activite_physique, levels = c("Faible", "Moderee", "Elevee")),
    hta = as.integer(pas >= 140),
    age10 = age / 10
  )

# Exercice 1 ------------------------------------------------------------------
m1 <- lm(pas ~ imc, data = patients)
tidy(m1, conf.int = TRUE)
# Chaque point d'IMC supplémentaire est associé à une PAS plus élevée d'environ
# 1 mmHg (voir l'estimation et son IC).
ggplot(patients, aes(imc, pas)) +
  geom_point(alpha = 0.3, na.rm = TRUE) +
  geom_smooth(method = "lm", formula = y ~ x, na.rm = TRUE)

# Exercice 2 ------------------------------------------------------------------
m2 <- lm(pas ~ age + sexe + imc + diabete + tabac + activite_physique, data = patients)
tidy(m2, conf.int = TRUE) |> mutate(across(where(is.numeric), \(x) round(x, 2)))

# Comparer des modèles emboîtés ajustés sur les MÊMES observations
donnees_cc <- model.frame(m2)
m2_sans_ap <- lm(pas ~ age + sexe + imc + diabete + tabac, data = donnees_cc)
anova(m2_sans_ap, m2)

par(mfrow = c(2, 2)); plot(m2); par(mfrow = c(1, 1))

# Exercice 3 ------------------------------------------------------------------
m3 <- glm(hta ~ age10 + sexe + imc + diabete, data = patients, family = binomial)
tidy(m3, exponentiate = TRUE, conf.int = TRUE)
exp(coef(m3)["age10"])        # OR pour 10 ans d'âge
exp(5 * coef(m3)["imc"])      # OR pour 5 points d'IMC
exp(5 * confint.default(m3)["imc", ])   # IC (Wald) correspondant

# Exercice 4 ------------------------------------------------------------------
m4 <- lm(pas ~ age + imc + diabete * sexe, data = patients)
tidy(m4, conf.int = TRUE)
# Le terme diabete:sexeH estime la différence d'effet du diabète entre hommes
# et femmes. Ici l'IC contient 0 : pas d'argument pour une modification d'effet.

# Exercice 5 ------------------------------------------------------------------
pred <- augment(m3, type.predict = "response") |>
  select(hta, .fitted)

calib <- pred |>
  mutate(decile = ntile(.fitted, 10)) |>
  group_by(decile) |>
  summarise(predit = mean(.fitted), observe = mean(hta), n = n())
calib

ggplot(calib, aes(predit, observe)) +
  geom_abline(linetype = "dashed") +
  geom_point(size = 3) + geom_line() +
  coord_equal(xlim = c(0, 1), ylim = c(0, 1)) +
  labs(x = "Probabilité prédite", y = "Proportion observée",
       title = "Courbe de calibration")

p1 <- pred$.fitted[pred$hta == 1]
p0 <- pred$.fitted[pred$hta == 0]
auc <- mean(outer(p1, p0, ">") + 0.5 * outer(p1, p0, "=="))
auc
# Même résultat via la statistique de Mann-Whitney :
unname(wilcox.test(p1, p0)$statistic / (length(p1) * length(p0)))


# ############################################################################
# Palier 2 · Intermédiaire — J4 — Méthodes épidémiologiques
# ############################################################################
# ============================================================================
# 1. Cours — J4-epidemiologie.qmd
# ============================================================================

# Diapositive : Objectifs de la journée --------------------------------------
library(dplyr)
library(tidyr)
library(readr)
library(ggplot2)
library(lubridate)
library(survival)

# Diapositive : Standardisation directe --------------------------------------
taux_age <- data.frame(
  region = rep(c("A", "B"), each = 3),
  classe = rep(c("<45", "45-64", "65+"), 2),
  cas = c(10, 40, 120, 8, 35, 60),
  pop = c(50000, 40000, 20000, 30000, 25000, 10000)
)
reference <- data.frame(classe = c("<45", "45-64", "65+"), pop_ref = c(0.5, 0.3, 0.2))

taux_age |>
  left_join(reference, by = "classe") |>
  group_by(region) |>
  summarise(brut = 1e5 * sum(cas) / sum(pop),
            standardise = 1e5 * sum(cas / pop * pop_ref))

# Diapositive : Courbe épidémique --------------------------------------------
epi <- read_csv(here::here("donnees", "epidemie_gastro.csv"), show_col_types = FALSE,
                col_types = readr::cols(date_heure_debut = readr::col_character())) |>
  mutate(debut = ymd_hm(date_heure_debut))

epi |>
  filter(malade == 1) |>
  mutate(tranche = floor_date(debut, "6 hours")) |>
  count(tranche) |>
  ggplot(aes(tranche, n)) +
  geom_col(fill = "firebrick", width = 6 * 3600 * 0.9) +
  labs(x = "Date et heure de début des symptômes (par 6 h)", y = "Nombre de cas")

# Diapositive : Taux d'attaque et risque relatif par aliment -----------------
aliments <- c("salade_composee", "poulet_basquaise", "mousse_chocolat", "eau_robinet")
epi |>
  pivot_longer(all_of(aliments), names_to = "aliment", values_to = "expose") |>
  group_by(aliment) |>
  summarise(
    ta_expose = mean(malade[expose == 1]),
    ta_non_expose = mean(malade[expose == 0]),
    rr = ta_expose / ta_non_expose
  ) |>
  arrange(desc(rr))

# Diapositive : Données de survie --------------------------------------------
patients <- read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE) |>
  mutate(annees = delai_suivi_jours / 365.25,
         tabac = factor(tabac, levels = c("Jamais", "Ancien", "Actuel")))
head(Surv(patients$annees, patients$evenement_cv))

# Diapositive : Kaplan-Meier -------------------------------------------------
km <- survfit(Surv(annees, evenement_cv) ~ 1, data = patients)
summary(km, times = 1:5)

# Diapositive : Courbes de survie par groupe ---------------------------------
km_tabac <- survfit(Surv(annees, evenement_cv) ~ tabac, data = patients)
plot(km_tabac, col = 1:3, lwd = 2, xlab = "Années", ylab = "Survie sans événement CV")
legend("bottomleft", legend = levels(patients$tabac), col = 1:3, lwd = 2)

# Diapositive : Test du log-rank ---------------------------------------------
survdiff(Surv(annees, evenement_cv) ~ tabac, data = patients)

# Diapositive : Modèle de Cox ------------------------------------------------
cox <- coxph(Surv(annees, evenement_cv) ~ age + sexe + tabac + pas + diabete,
             data = patients)
broom::tidy(cox, exponentiate = TRUE, conf.int = TRUE) |>
  mutate(across(where(is.numeric), \(x) round(x, 3)))

# Diapositive : Hypothèse des risques proportionnels -------------------------
cox.zph(cox)


# ============================================================================
# 2. Corrigé des exercices — J4-corrige.R
# ============================================================================

# J4 — Corrigé : méthodes épidémiologiques
# Palier 2 · Intermédiaire
library(dplyr)
library(tidyr)
library(readr)
library(ggplot2)
library(lubridate)
library(survival)
library(broom)

# Exercice 1 ------------------------------------------------------------------
grippe  <- read_csv(here::here("donnees", "surveillance_grippe.csv"), show_col_types = FALSE)
regions <- read_csv(here::here("donnees", "regions.csv"), show_col_types = FALSE)
grippe |>
  filter(saison == "2024-2025") |>
  group_by(region) |>
  summarise(cas = sum(cas), population = first(population)) |>
  mutate(ta_100000 = cas / population * 1e5) |>
  left_join(regions |> select(region, part_plus_65ans), by = "region")
# Les régions n'ont pas la même structure d'âge (part des 65 ans et plus).
# Si le risque diffère selon l'âge, les taux bruts mélangent effet « région »
# et effet « structure d'âge » : il faut standardiser.

# Exercice 2 ------------------------------------------------------------------
patients <- read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE) |>
  mutate(classe_age = cut(age, c(0, 45, 65, 75, Inf), right = FALSE,
                          labels = c("<45", "45-64", "65-74", "75+")),
         pa = delai_suivi_jours / 365.25)

strates <- patients |>
  group_by(region, classe_age) |>
  summarise(evt = sum(evenement_cv), pa = sum(pa), .groups = "drop")

reference <- patients |>
  group_by(classe_age) |>
  summarise(pa_ref = sum(pa)) |>
  mutate(poids = pa_ref / sum(pa_ref))

standard <- strates |>
  left_join(reference, by = "classe_age") |>
  group_by(region) |>
  summarise(taux_brut = 1000 * sum(evt) / sum(pa),
            taux_standardise = 1000 * sum(evt / pa * poids)) |>
  mutate(rang_brut = rank(-taux_brut), rang_std = rank(-taux_standardise))
standard

# Exercice 3 ------------------------------------------------------------------
epi <- read_csv(here::here("donnees", "epidemie_gastro.csv"), show_col_types = FALSE,
                col_types = readr::cols(date_heure_debut = readr::col_character())) |>
  mutate(debut = ymd_hm(date_heure_debut, tz = "Europe/Paris"),
         incubation_h = as.numeric(difftime(debut, ymd_hm("2025-06-14 12:30",
                                                          tz = "Europe/Paris"),
                                            units = "hours")))
epi |>
  filter(malade == 1) |>
  mutate(tranche = floor_date(debut, "4 hours")) |>
  count(tranche) |>
  ggplot(aes(tranche, n)) +
  geom_col(fill = "firebrick") +
  labs(x = "Début des symptômes (tranches de 4 h)", y = "Cas")

epi |>
  filter(malade == 1) |>
  summarise(mediane = median(incubation_h), min = min(incubation_h),
            max = max(incubation_h))

risque_relatif <- function(a, b, c, d) {
  rr <- (a / (a + b)) / (c / (c + d))
  se <- sqrt(1 / a - 1 / (a + b) + 1 / c - 1 / (c + d))
  data.frame(rr = rr, ic_bas = exp(log(rr) - 1.96 * se),
             ic_haut = exp(log(rr) + 1.96 * se))
}
aliments <- c("salade_composee", "poulet_basquaise", "mousse_chocolat", "eau_robinet")
epi |>
  pivot_longer(all_of(aliments), names_to = "aliment", values_to = "expose") |>
  group_by(aliment) |>
  summarise(a = sum(expose == 1 & malade == 1), b = sum(expose == 1 & malade == 0),
            c = sum(expose == 0 & malade == 1), d = sum(expose == 0 & malade == 0)) |>
  rowwise() |>
  mutate(ta_exp = a / (a + b), ta_non_exp = c / (c + d), risque_relatif(a, b, c, d)) |>
  ungroup() |>
  arrange(desc(rr))

glm(malade ~ salade_composee + poulet_basquaise + mousse_chocolat + eau_robinet,
    data = epi, family = binomial) |>
  tidy(exponentiate = TRUE, conf.int = TRUE)

# Exercice 4 ------------------------------------------------------------------
km <- survfit(Surv(pa, evenement_cv) ~ 1, data = patients)
summary(km, times = c(1, 3, 5))

km_diab <- survfit(Surv(pa, evenement_cv) ~ diabete, data = patients)
survdiff(Surv(pa, evenement_cv) ~ diabete, data = patients)

tidy(km_diab) |>
  ggplot(aes(time, estimate, colour = strata, fill = strata)) +
  geom_step(linewidth = 1) +
  geom_ribbon(aes(ymin = conf.low, ymax = conf.high), alpha = 0.15,
              colour = NA, stat = "identity") +
  labs(x = "Années de suivi", y = "Survie sans événement CV",
       colour = NULL, fill = NULL) +
  theme_minimal()

# Exercice 5 ------------------------------------------------------------------
patients <- patients |>
  mutate(tabac = factor(tabac, levels = c("Jamais", "Ancien", "Actuel")),
         activite_physique = factor(activite_physique,
                                    levels = c("Faible", "Moderee", "Elevee")),
         pas10 = pas / 10)
cox <- coxph(Surv(pa, evenement_cv) ~ age + sexe + tabac + pas10 + diabete +
               cholesterol + activite_physique, data = patients)
tidy(cox, exponentiate = TRUE, conf.int = TRUE) |>
  mutate(across(where(is.numeric), \(x) round(x, 3)))
cox.zph(cox)

cox_brut <- coxph(Surv(pa, evenement_cv) ~ tabac, data = patients)
exp(coef(cox_brut)["tabacActuel"])
exp(coef(cox)["tabacActuel"])
# Si les deux HR sont proches, l'âge, le sexe et les autres facteurs ne
# confondent pas beaucoup l'association tabac / événement CV dans ces données.


# ############################################################################
# Palier 2 · Intermédiaire — J5 — Rapports reproductibles avec Quarto
# ############################################################################
# ============================================================================
# 1. Cours — J5-rapports.qmd
# ============================================================================

# Diapositive : Tableaux -----------------------------------------------------
library(dplyr)
patients <- readr::read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE)
patients |>
  group_by(region) |>
  summarise(n = n(), `Âge moyen` = mean(age), `Diabète (%)` = 100 * mean(diabete)) |>
  knitr::kable(digits = 1, caption = "Caractéristiques par région")


# ============================================================================
# 2. Corrigé des exercices — J5-corrige.qmd
# ============================================================================

library(dplyr)
library(ggplot2)
patients <- readr::read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE)
if (params$region != "Toutes") patients <- filter(patients, region == params$region)

# Section : Population -------------------------------------------------------
patients |>
  group_by(Sexe = sexe) |>
  summarise(
    N = n(),
    `Âge moyen` = mean(age),
    `PAS moyenne` = mean(pas),
    `Diabète (%)` = 100 * mean(diabete),
    `Événement CV (%)` = 100 * mean(evenement_cv)
  ) |>
  knitr::kable(digits = 1)

ggplot(patients, aes(age, pas, colour = sexe)) +
  geom_point(alpha = 0.4) +
  geom_smooth(method = "lm", formula = y ~ x) +
  labs(x = "Âge (années)", y = "PAS (mmHg)", colour = "Sexe") +
  theme_minimal()


# ############################################################################
# Palier 2 · Intermédiaire — J6 — Cartographie et données manquantes
# ############################################################################
# ============================================================================
# 1. Cours — J6-cartographie-donnees-manquantes.qmd
# ============================================================================

# Diapositive : Objectifs de la journée --------------------------------------
library(dplyr)
library(readr)
library(ggplot2)
library(sf)

# Diapositive : Les données géographiques avec `sf` --------------------------
regions_sf <- st_read(here::here("donnees", "regions.gpkg"), quiet = TRUE)
regions_sf
st_crs(regions_sf)$input

# Diapositive : Systèmes de coordonnées --------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# st_transform(regions_sf, 4326)   # changer de projection

# Diapositive : Une première carte -------------------------------------------
ggplot(regions_sf) +
  geom_sf(fill = "grey90", colour = "white") +
  geom_sf_text(aes(label = region)) +
  theme_void()

# Diapositive : Joindre des indicateurs --------------------------------------
patients <- read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE)
indic <- patients |>
  group_by(region) |>
  summarise(evenements = sum(evenement_cv), pa = sum(delai_suivi_jours) / 365.25) |>
  mutate(taux_1000pa = 1000 * evenements / pa)

carte <- regions_sf |> left_join(indic, by = "region")   # l'objet sf à gauche !

# Diapositive : Carte choroplèthe --------------------------------------------
ggplot(carte) +
  geom_sf(aes(fill = taux_1000pa), colour = "white") +
  geom_sf_text(aes(label = sprintf("%s\n%.1f", region, taux_1000pa)), size = 3.5) +
  scale_fill_distiller(palette = "Reds", direction = 1, name = "Taux\n/1 000 PA") +
  labs(title = "Incidence des événements cardiovasculaires",
       caption = "Source : cohorte simulée") +
  theme_void()

# Diapositive : Discrétiser : choisir les classes ----------------------------
library(classInt)
grippe <- read_csv(here::here("donnees", "surveillance_grippe.csv"), show_col_types = FALSE)
ta <- grippe |>
  group_by(saison, region) |>
  summarise(ta = sum(cas) / first(population) * 1e5, .groups = "drop")
classIntervals(ta$ta, n = 4, style = "quantile")$brks
classIntervals(ta$ta, n = 4, style = "jenks")$brks

# Diapositive : Petits multiples ---------------------------------------------
breaks <- classIntervals(ta$ta, n = 5, style = "jenks")$brks
regions_sf |>
  left_join(ta, by = "region", relationship = "one-to-many") |>
  mutate(classe = cut(ta, breaks, include.lowest = TRUE, dig.lab = 5)) |>
  ggplot() +
  geom_sf(aes(fill = classe), colour = "white") +
  facet_wrap(~ saison) +
  scale_fill_brewer(palette = "YlOrRd", name = "Taux d'attaque\n/100 000") +
  theme_void()

# Diapositive : Symboles proportionnels --------------------------------------
centroides <- st_centroid(carte)
ggplot() +
  geom_sf(data = regions_sf, fill = "grey95", colour = "grey60") +
  geom_sf(data = centroides, aes(size = evenements), colour = "firebrick", alpha = 0.7) +
  scale_size_area(max_size = 20, name = "Événements CV") +
  theme_void()

# Diapositive : Cartes interactives ------------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# library(leaflet)
# carte |>
#   st_transform(4326) |>
#   leaflet() |>
#   addTiles() |>
#   addPolygons(fillColor = ~ colorNumeric("Reds", taux_1000pa)(taux_1000pa),
#               fillOpacity = 0.7, weight = 1, color = "white",
#               label = ~ sprintf("%s : %.1f /1 000 PA", region, taux_1000pa))

# Diapositive : Décrire les données manquantes -------------------------------
colSums(is.na(patients))
round(100 * colMeans(is.na(patients)), 1)

# Diapositive : Motifs de données manquantes ---------------------------------
library(mice)
md.pattern(patients[, c("imc", "cholesterol", "tabac", "pas")], plot = FALSE)

# Diapositive : Explorer le mécanisme ----------------------------------------
patients |>
  mutate(chol_manquant = is.na(cholesterol)) |>
  group_by(chol_manquant) |>
  summarise(n = n(), age_moyen = mean(age), pct_diabete = 100 * mean(diabete))

glm(is.na(cholesterol) ~ age + sexe + diabete + pas, data = patients, family = binomial) |>
  broom::tidy(exponentiate = TRUE) |>
  mutate(across(where(is.numeric), \(x) round(x, 3)))

# Diapositive : Préparer les variables ---------------------------------------
d <- patients |>
  mutate(sexe = factor(sexe),
         tabac = factor(tabac, levels = c("Jamais", "Ancien", "Actuel")),
         activite_physique = factor(activite_physique),
         region = factor(region),
         log_temps = log(delai_suivi_jours)) |>
  select(age, sexe, region, imc, pas, cholesterol, diabete, tabac,
         activite_physique, evenement_cv, delai_suivi_jours, log_temps)

# Diapositive : Imputer ------------------------------------------------------
meth <- make.method(d)
meth
pred <- make.predictorMatrix(d)
pred[, "delai_suivi_jours"] <- 0    # on utilise log_temps à la place
imp <- mice(d, m = 10, method = meth, predictorMatrix = pred,
            maxit = 10, seed = 2026, printFlag = FALSE)

# Diapositive : Diagnostiquer l'imputation -----------------------------------
densityplot(imp, ~ cholesterol)

# Diapositive : Analyser et combiner -----------------------------------------
library(survival)
ajust <- with(imp, coxph(Surv(delai_suivi_jours, evenement_cv) ~ age + sexe + pas +
                           diabete + cholesterol + tabac))
res_mi <- broom::tidy(pool(ajust), conf.int = TRUE, exponentiate = TRUE)
res_mi[, c("term", "estimate", "conf.low", "conf.high")]

# Diapositive : Comparer avec les cas complets -------------------------------
cc <- coxph(Surv(delai_suivi_jours, evenement_cv) ~ age + sexe + pas + diabete +
              cholesterol + tabac, data = d)
data.frame(
  terme = names(coef(cc)),
  HR_cas_complets = round(exp(coef(cc)), 3),
  HR_imputation = round(res_mi$estimate, 3),
  n_cas_complets = cc$n
)


# ============================================================================
# 2. Corrigé des exercices — J6-corrige.R
# ============================================================================

# J6 — Corrigé : cartographie et données manquantes
# Palier 2 · Intermédiaire
library(dplyr)
library(readr)
library(ggplot2)
library(sf)
library(classInt)
library(patchwork)
library(mice)

patients <- read_csv(here::here("donnees", "patients.csv"), show_col_types = FALSE)

# Exercice 1 ------------------------------------------------------------------
regions_sf <- st_read(here::here("donnees", "regions.gpkg"), quiet = TRUE)
st_crs(regions_sf)$epsg                     # 2154 : Lambert-93
regions_sf |> mutate(km2 = as.numeric(st_area(geom)) / 1e6) |> st_drop_geometry()
ggplot(regions_sf) + geom_sf() + geom_sf_text(aes(label = region)) + theme_void()
regions_sf |>
  filter(region == "Centre") |>
  st_centroid() |>
  st_transform(4326) |>
  st_coordinates()

# Exercice 2 ------------------------------------------------------------------
patients <- patients |>
  mutate(classe_age = cut(age, c(0, 45, 65, 75, Inf), right = FALSE),
         pa = delai_suivi_jours / 365.25)
poids_ref <- patients |> group_by(classe_age) |> summarise(pa_ref = sum(pa)) |>
  mutate(w = pa_ref / sum(pa_ref))
taux <- patients |>
  group_by(region, classe_age) |>
  summarise(evt = sum(evenement_cv), pa = sum(pa), .groups = "drop") |>
  left_join(poids_ref, by = "classe_age") |>
  group_by(region) |>
  summarise(brut = 1000 * sum(evt) / sum(pa),
            standardise = 1000 * sum(w * evt / pa),
            se = 1000 * sqrt(sum(w^2 * evt / pa^2)))
carte <- regions_sf |> left_join(taux, by = "region")

echelle <- range(c(taux$brut, taux$standardise))
carte_taux <- function(var, titre) {
  ggplot(carte) +
    geom_sf(aes(fill = .data[[var]]), colour = "white") +
    geom_sf_text(aes(label = sprintf("%s\n%.1f", region, .data[[var]])), size = 3) +
    scale_fill_distiller(palette = "Reds", direction = 1, limits = echelle,
                         name = "/1 000 PA") +
    labs(title = titre) + theme_void()
}
(carte_taux("brut", "Taux brut") | carte_taux("standardise", "Taux standardisé sur l'âge")) +
  plot_layout(guides = "collect") +
  plot_annotation(caption = "Source : cohorte simulée")
# Les écarts entre régions se réduisent après standardisation : une partie des
# différences brutes s'explique par la structure d'âge des patients inclus.

# Exercice 3 ------------------------------------------------------------------
grippe <- read_csv(here::here("donnees", "surveillance_grippe.csv"), show_col_types = FALSE) |>
  mutate(incidence = cas / population * 1e5)
pic <- grippe |>
  group_by(saison, region) |>
  summarise(pic = max(incidence), cas = sum(cas), .groups = "drop")
brks <- classIntervals(pic$pic, n = 4, style = "jenks")$brks
regions_sf |>
  left_join(pic, by = "region", relationship = "one-to-many") |>
  mutate(classe = cut(pic, brks, include.lowest = TRUE, dig.lab = 4)) |>
  ggplot() +
  geom_sf(aes(fill = classe), colour = "white") +
  facet_wrap(~ saison) +
  scale_fill_brewer(palette = "YlOrRd", name = "Incidence au pic\n/100 000") +
  theme_void()

ggplot() +
  geom_sf(data = regions_sf, fill = "grey95") +
  geom_sf(data = st_centroid(regions_sf |> left_join(filter(pic, saison == "2024-2025"),
                                                     by = "region")),
          aes(size = cas), colour = "steelblue", alpha = 0.7) +
  scale_size_area(max_size = 18, name = "Cas 2024-2025") +
  theme_void()

# Exercice 4 ------------------------------------------------------------------
global <- 1000 * sum(patients$evenement_cv) / sum(patients$pa)
carte <- carte |>
  mutate(ic_bas = standardise - 1.96 * se, ic_haut = standardise + 1.96 * se,
         different = global < ic_bas | global > ic_haut)
ggplot(carte) +
  geom_sf(aes(fill = standardise, linewidth = different), colour = "black") +
  geom_sf_text(aes(label = sprintf("%s\n%.1f [%.1f-%.1f]", region, standardise,
                                   ic_bas, ic_haut)), size = 2.8) +
  scale_linewidth_manual(values = c(`FALSE` = 0.2, `TRUE` = 1.5),
                         name = "Différent du\ntaux global") +
  scale_fill_distiller(palette = "Reds", direction = 1, name = "/1 000 PA") +
  theme_void()

# Exercice 5 ------------------------------------------------------------------
round(100 * colMeans(is.na(patients)), 1)
md.pattern(patients[, c("imc", "cholesterol", "tabac")], plot = FALSE)
sum(!complete.cases(patients[, c("imc", "cholesterol", "tabac")]))

# Exercice 6 ------------------------------------------------------------------
patients |>
  group_by(chol_manquant = is.na(cholesterol)) |>
  summarise(n = n(), age = mean(age), pct_hommes = 100 * mean(sexe == "H"),
            pct_diabete = 100 * mean(diabete), pct_evt = 100 * mean(evenement_cv))
glm(is.na(cholesterol) ~ age + sexe + diabete + evenement_cv, data = patients,
    family = binomial) |>
  broom::tidy(exponentiate = TRUE, conf.int = TRUE)
# L'âge et le diabète prédisent fortement l'absence de dosage : pas MCAR.
# Compatible avec MAR (on ne peut pas exclure MNAR à partir des données).

# Exercice 7 ------------------------------------------------------------------
d <- patients |>
  transmute(age, sexe = factor(sexe), imc, pas, cholesterol, diabete,
            tabac = factor(tabac, levels = c("Jamais", "Ancien", "Actuel")),
            evenement_cv, log_temps = log(delai_suivi_jours))
imp <- mice(d, m = 20, maxit = 10, seed = 1, printFlag = FALSE)
imp$method
plot(imp, c("imc", "cholesterol"))
densityplot(imp, ~ cholesterol + imc)

formule <- evenement_cv ~ age + sexe + pas + diabete + cholesterol + tabac + imc
mi <- broom::tidy(pool(with(imp, glm(evenement_cv ~ age + sexe + pas + diabete + cholesterol +
                                       tabac + imc, family = binomial))),
                  conf.int = TRUE, exponentiate = TRUE)
cc <- broom::tidy(glm(formule, data = d, family = binomial), conf.int = TRUE,
                  exponentiate = TRUE)
comparaison <- data.frame(
  terme = cc$term,
  OR_cc = sprintf("%.2f [%.2f-%.2f]", cc$estimate, cc$conf.low, cc$conf.high),
  OR_mi = sprintf("%.2f [%.2f-%.2f]", mi$estimate, mi$conf.low, mi$conf.high)
)
comparaison
# L'imputation utilise les 800 patients : IC plus étroits et, sous MAR,
# estimations non biaisées. Les cas complets surreprésentent les patients âgés
# et diabétiques.

c(cas_complets = mean(d$cholesterol, na.rm = TRUE),
  imputation = mean(sapply(seq_len(imp$m), \(i) mean(complete(imp, i)$cholesterol))))
# Le cholestérol augmente avec l'âge ; les manquants sont plus jeunes, donc
# leurs valeurs imputées sont en moyenne plus basses : la moyenne des cas
# complets surestime la moyenne de la population.


# ############################################################################
# Palier 2 · Intermédiaire — J7 — Enquêtes, cas-témoins et tests diagnostiques
# ############################################################################
# ============================================================================
# 1. Cours — J7-methodes-complementaires.qmd
# ============================================================================

# Diapositive : Objectifs de la journée --------------------------------------
library(dplyr)
library(readr)
library(broom)
library(survival)
lire <- function(f) read_csv(here::here("donnees", f), show_col_types = FALSE)

# Diapositive : Les données --------------------------------------------------
enq <- lire("enquete_ponderee.csv")
enq |> group_by(region) |> summarise(n = n(), poids = first(poids), obesite = mean(obesite))

# Diapositive : Déclarer le plan de sondage ----------------------------------
library(survey)
plan <- svydesign(ids = ~ commune, strata = ~ region, weights = ~ poids, data = enq)
plan

# Diapositive : Estimer une prévalence ---------------------------------------
naif <- binom.test(sum(enq$obesite), nrow(enq))
pondere <- svyciprop(~ obesite, plan, method = "logit")
data.frame(
  methode = c("Sans poids ni plan", "Plan de sondage"),
  prevalence = c(naif$estimate, coef(pondere)),
  ic_bas = c(naif$conf.int[1], confint(pondere)[1]),
  ic_haut = c(naif$conf.int[2], confint(pondere)[2])
) |> mutate(across(where(is.numeric), \(x) round(100 * x, 1)))

# Diapositive : Par sous-groupe et effet de plan -----------------------------
svyby(~ obesite, ~ sexe, plan, svymean)
svymean(~ obesite, plan, deff = TRUE)

# Diapositive : Régression pondérée ------------------------------------------
svyglm(renoncement_soins ~ obesite + age + sexe, design = plan, family = quasibinomial) |>
  tidy(exponentiate = TRUE, conf.int = TRUE)

# Diapositive : Odds ratio ou risque relatif ? -------------------------------
epi <- lire("epidemie_gastro.csv")
or <- glm(malade ~ mousse_chocolat, data = epi, family = binomial) |>
  tidy(exponentiate = TRUE) |> filter(term == "mousse_chocolat")
rr_brut <- with(epi, mean(malade[mousse_chocolat == 1]) / mean(malade[mousse_chocolat == 0]))
c(OR = or$estimate, RR = rr_brut)

# Diapositive : Régression log-binomiale -------------------------------------
lb <- glm(malade ~ mousse_chocolat + salade_composee + poulet_basquaise, data = epi,
          family = binomial(link = "log"))
tidy(lb, exponentiate = TRUE, conf.int = TRUE)

# Diapositive : Poisson robuste (Zou, 2004) ----------------------------------
library(sandwich)
library(lmtest)
pr <- glm(malade ~ mousse_chocolat + salade_composee + poulet_basquaise, data = epi,
          family = poisson)
coeftest(pr, vcov = vcovHC(pr, type = "HC0")) |>
  tidy(conf.int = TRUE) |>
  mutate(rr = exp(estimate), ic_bas = exp(conf.low), ic_haut = exp(conf.high)) |>
  select(term, rr, ic_bas, ic_haut, p.value)

# Diapositive : Le principe --------------------------------------------------
ct <- lire("cas_temoins_apparies.csv")
head(ct, 8)

# Diapositive : Régression logistique conditionnelle -------------------------
clr <- clogit(cas ~ tour_2km + tabac + diabete + strata(paire), data = ct)
tidy(clr, exponentiate = TRUE, conf.int = TRUE)

# Diapositive : Erreur à éviter ----------------------------------------------
glm(cas ~ tour_2km + tabac + diabete, data = ct, family = binomial) |>
  tidy(exponentiate = TRUE) |> filter(term == "tour_2km")

# Diapositive : Le tableau 2 × 2 ---------------------------------------------
td <- lire("test_diagnostique.csv")
tab <- table(Test = factor(td$test_positif, 1:0, c("Positif", "Négatif")),
             PCR = factor(td$pcr, 1:0, c("Malade", "Non malade")))
tab

# Diapositive : Calcul avec IC -----------------------------------------------
library(epiR)
epi.tests(tab, conf.level = 0.95, method = "exact")

# Diapositive : Valeurs prédictives et prévalence ----------------------------
se <- tab[1, 1] / sum(tab[, 1]); sp <- tab[2, 2] / sum(tab[, 2])
prev <- c(0.01, 0.05, 0.25, 0.5)
data.frame(prevalence = prev,
           VPP = se * prev / (se * prev + (1 - sp) * (1 - prev)),
           VPN = sp * (1 - prev) / (sp * (1 - prev) + (1 - se) * prev)) |>
  mutate(across(everything(), \(x) round(x, 3)))

# Diapositive : Courbe ROC et choix du seuil ---------------------------------
library(pROC)
roc_obj <- roc(td$pcr, td$score_rapide, quiet = TRUE)
auc(roc_obj); ci.auc(roc_obj)
coords(roc_obj, "best", best.method = "youden", ret = c("threshold", "sensitivity", "specificity"))

plot(roc_obj, print.auc = TRUE, legacy.axes = TRUE)

# Diapositive : Avec `pwr` ---------------------------------------------------
library(pwr)
# Comparer deux proportions : 20 % contre 30 %
pwr.2p.test(h = ES.h(0.30, 0.20), sig.level = 0.05, power = 0.8)
# Comparer deux moyennes : 5 mmHg de différence de PAS, écart-type 15
pwr.t.test(d = 5 / 15, sig.level = 0.05, power = 0.9)

# Diapositive : Avec R de base -----------------------------------------------
power.prop.test(p1 = 0.20, p2 = 0.30, power = 0.8)$n
power.t.test(delta = 5, sd = 15, power = 0.9)$n


# ============================================================================
# 2. Corrigé des exercices — J7-corrige.R
# ============================================================================

# J7 — Corrigé : enquêtes, cas-témoins et tests diagnostiques
# Palier 2 · Intermédiaire
library(dplyr)
library(readr)
library(broom)
library(survival)
library(survey)
library(sandwich)
library(lmtest)
library(epiR)
library(pROC)
library(pwr)
lire <- function(f) read_csv(here::here("donnees", f), show_col_types = FALSE)

# Exercice 1 ------------------------------------------------------------------
enq <- lire("enquete_ponderee.csv")
plan <- svydesign(ids = ~ commune, strata = ~ region, weights = ~ poids, data = enq)
p <- svyciprop(~ obesite, plan, method = "logit")
c(estimation = coef(p), confint(p))
mean(enq$obesite)        # sans poids : sous-estime (le Nord, plus touché, est sous-représenté)
svyby(~ obesite, ~ region, plan, svyciprop, vartype = "ci", method = "logit")

d <- svymean(~ obesite, plan, deff = TRUE)
deff <- attr(d, "deff")[1, 1]
deff
nrow(enq) / deff         # taille équivalente d'un sondage aléatoire simple

svyglm(renoncement_soins ~ obesite + age + sexe, design = plan, family = quasibinomial) |>
  tidy(exponentiate = TRUE, conf.int = TRUE)

# Exercice 2 ------------------------------------------------------------------
pat <- lire("patients.csv") |>
  mutate(fumeur = as.integer(tabac == "Actuel")) |>
  filter(!is.na(fumeur))
f <- evenement_cv ~ fumeur + age + sexe
or <- glm(f, data = pat, family = binomial)
lb <- suppressWarnings(glm(f, data = pat, family = binomial(link = "log"),
                          start = c(log(mean(pat$evenement_cv)), 0, 0, 0)))
c(convergence = lb$converged, proba_max = max(fitted(lb)))
# La log-binomiale ne converge pas : chez les patients les plus âgés, la
# probabilité prédite atteint 1 (frontière de l'espace des paramètres).
# Son estimation n'est pas fiable ici : on retient le Poisson robuste.
pr <- glm(f, data = pat, family = poisson)
pr_rob <- coeftest(pr, vcov = vcovHC(pr, type = "HC0"))
rbind(
  OR_logistique = exp(c(coef(or)["fumeur"], confint.default(or)["fumeur", ])),
  RR_log_binomiale = exp(c(coef(lb)["fumeur"], confint.default(lb)["fumeur", ])),
  RR_poisson_robuste = exp(c(pr_rob["fumeur", 1],
                             pr_rob["fumeur", 1] + c(-1.96, 1.96) * pr_rob["fumeur", 2]))
) |> round(2)
# Avec un événement fréquent (25 %), la cote s'éloigne de la probabilité :
# l'OR (1,85) exagère l'association par rapport au RR (1,47, Poisson robuste).

# Exercice 3 ------------------------------------------------------------------
ct <- lire("cas_temoins_apparies.csv")
ct |> group_by(cas) |> summarise(n = n(), expose_pct = 100 * mean(tour_2km))
clogit(cas ~ tour_2km + strata(paire), data = ct) |> tidy(exponentiate = TRUE, conf.int = TRUE)
ajuste <- clogit(cas ~ tour_2km + tabac + diabete + strata(paire), data = ct)
tidy(ajuste, exponentiate = TRUE, conf.int = TRUE)
glm(cas ~ tour_2km + tabac + diabete, data = ct, family = binomial) |>
  tidy(exponentiate = TRUE, conf.int = TRUE)
# L'âge est (presque) identique dans chaque groupe apparié : la vraisemblance
# conditionnelle n'apporte aucune information sur son effet. L'appariement a
# déjà contrôlé ce facteur.

# Exercice 4 ------------------------------------------------------------------
td <- lire("test_diagnostique.csv")
tab <- table(Test = factor(td$test_positif, 1:0), PCR = factor(td$pcr, 1:0))
perf <- epi.tests(tab, conf.level = 0.95, method = "exact")
perf
roc_obj <- roc(td$pcr, td$score_rapide, quiet = TRUE)
ci.auc(roc_obj)
plot(roc_obj, print.auc = TRUE, legacy.axes = TRUE)
coords(roc_obj, "best", best.method = "youden",
       ret = c("threshold", "sensitivity", "specificity"))
seuils <- coords(roc_obj, "all", ret = c("threshold", "sensitivity", "specificity"))
seuils |> filter(sensitivity >= 0.95) |> slice_max(specificity, n = 1)

se <- mean(td$test_positif[td$pcr == 1]); sp <- mean(td$test_positif[td$pcr == 0] == 0)
prev <- 0.02
se * prev / (se * prev + (1 - sp) * (1 - prev))     # VPP à 2 % de prévalence

# Exercice 5 ------------------------------------------------------------------
ceiling(power.t.test(delta = 8, sd = 16, power = 0.9)$n)
n_simple <- ceiling(pwr.2p.test(h = ES.h(0.20, 0.15), power = 0.8)$n)
n_simple
ceiling(n_simple * 1.8 / (1 - 0.15))   # effet de plan et non-réponse

