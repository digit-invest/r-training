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
