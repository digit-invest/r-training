# =============================================================================
# Génération des jeux de données de la formation
# -----------------------------------------------------------------------------
# Toutes les données sont SIMULÉES. Elles imitent des situations réelles de
# santé publique mais ne décrivent aucune personne ni aucun territoire réel.
# Le script est reproductible : relancez-le pour retrouver exactement les
# mêmes fichiers CSV.
#
# Usage (depuis la racine du dépôt) :  Rscript donnees/generer_donnees.R
# Dépendances : R de base uniquement.
# =============================================================================

set.seed(2026)

regions <- c("Nord", "Sud", "Est", "Ouest", "Centre")

# -----------------------------------------------------------------------------
# 1. regions.csv : description des 5 régions fictives
# -----------------------------------------------------------------------------
regions_df <- data.frame(
  region          = regions,
  population      = c(1250000, 980000, 760000, 1100000, 540000),
  part_plus_65ans = c(0.19, 0.24, 0.21, 0.18, 0.26),
  densite_hab_km2 = c(310, 145, 98, 220, 64)
)

# -----------------------------------------------------------------------------
# 2. patients.csv : cohorte de suivi cardiovasculaire (n = 800)
# -----------------------------------------------------------------------------
n <- 800
age    <- round(pmin(pmax(rnorm(n, 58, 12), 30), 90))
sexe   <- sample(c("F", "H"), n, replace = TRUE, prob = c(0.52, 0.48))
region <- sample(regions, n, replace = TRUE, prob = c(0.28, 0.2, 0.16, 0.24, 0.12))
tabac  <- sample(c("Jamais", "Ancien", "Actuel"), n, replace = TRUE,
                 prob = c(0.5, 0.3, 0.2))
imc    <- round(rnorm(n, 26.5 + 0.03 * (age - 58), 4.2), 1)
pas    <- round(110 + 0.55 * age + 0.9 * (imc - 26) + 6 * (sexe == "H") +
                rnorm(n, 0, 12))
cholesterol <- round(rnorm(n, 2.1 + 0.004 * age, 0.35), 2)        # g/L
diabete <- rbinom(n, 1, plogis(-4.2 + 0.035 * age + 0.12 * (imc - 26)))
activite_physique <- sample(c("Faible", "Moderee", "Elevee"), n, replace = TRUE,
                            prob = c(0.35, 0.45, 0.2))

# Risque instantané d'événement cardiovasculaire (modèle de Cox simulé)
lp <- 0.055 * (age - 58) + 0.45 * (sexe == "H") + 0.6 * (tabac == "Actuel") +
      0.25 * (tabac == "Ancien") + 0.02 * (pas - 140) + 0.55 * diabete +
      0.5 * (cholesterol - 2.3) - 0.3 * (activite_physique == "Elevee")
t_evt  <- rexp(n, rate = 0.00012 * exp(lp))          # en jours
t_cens <- runif(n, 365, 5 * 365)                    # fin de suivi administrative
delai_suivi_jours <- round(pmin(t_evt, t_cens))
evenement_cv <- as.integer(t_evt <= t_cens)
date_inclusion <- as.Date("2018-01-01") + sample(0:730, n, replace = TRUE)

patients <- data.frame(
  id_patient = sprintf("P%04d", seq_len(n)),
  date_inclusion, age, sexe, region, imc, pas, cholesterol,
  diabete, tabac, activite_physique, evenement_cv, delai_suivi_jours
)
# Quelques valeurs manquantes réalistes
patients$imc[sample(n, 25)]         <- NA
patients$cholesterol[sample(n, 40)] <- NA
patients$tabac[sample(n, 15)]       <- NA

# -----------------------------------------------------------------------------
# 3. surveillance_grippe.csv : cas hebdomadaires de syndromes grippaux
#    5 régions x 3 saisons (semaines 40 à 20)
# -----------------------------------------------------------------------------
saisons <- c("2022-2023", "2023-2024", "2024-2025")
semaines_saison <- c(40:52, 1:20)
pic <- c(`2022-2023` = 14, `2023-2024` = 17, `2024-2025` = 12)  # index du pic
intensite <- c(`2022-2023` = 1.0, `2023-2024` = 0.75, `2024-2025` = 1.3)

grippe <- do.call(rbind, lapply(saisons, function(s) {
  do.call(rbind, lapply(regions, function(r) {
    pop <- regions_df$population[regions_df$region == r]
    k   <- seq_along(semaines_saison)
    base_incid <- 15 + 380 * intensite[[s]] *
      exp(-((k - pic[[s]] - rnorm(1, 0, 1))^2) / (2 * 3^2))   # pour 100 000
    cas <- rpois(length(k), base_incid * pop / 1e5)
    annee_debut <- as.integer(substr(s, 1, 4))
    data.frame(
      saison  = s,
      annee   = ifelse(semaines_saison >= 40, annee_debut, annee_debut + 1L),
      semaine = semaines_saison,
      region  = r,
      cas     = cas,
      population = pop
    )
  }))
}))

# -----------------------------------------------------------------------------
# 4. epidemie_gastro.csv : liste linéaire d'une épidémie de gastro-entérite
#    survenue après un repas collectif (investigation type cas-témoins)
# -----------------------------------------------------------------------------
m <- 240
convives_age  <- round(runif(m, 6, 85))
convives_sexe <- sample(c("F", "H"), m, replace = TRUE)
salade  <- rbinom(m, 1, 0.55)
poulet  <- rbinom(m, 1, 0.70)
mousse  <- rbinom(m, 1, 0.40)   # mousse au chocolat : aliment incriminé
eau     <- rbinom(m, 1, 0.80)
p_malade <- plogis(-2.6 + 2.9 * mousse + 0.25 * salade + 0.1 * poulet)
malade   <- rbinom(m, 1, p_malade)
date_repas <- as.POSIXct("2025-06-14 12:30:00", tz = "Europe/Paris")
incubation_h <- ifelse(malade == 1, round(rlnorm(m, log(30), 0.35)), NA)
date_debut <- date_repas + incubation_h * 3600
hospitalise <- ifelse(malade == 1,
                      rbinom(m, 1, plogis(-3.5 + 0.035 * convives_age)), 0)
symptomes <- ifelse(malade == 1,
  sample(c("diarrhee;douleurs abdominales", "diarrhee;vomissements;fievre",
           "vomissements;nausees", "diarrhee;fievre"), m, replace = TRUE), NA)

epidemie <- data.frame(
  id = seq_len(m),
  age = convives_age,
  sexe = convives_sexe,
  salade_composee = salade,
  poulet_basquaise = poulet,
  mousse_chocolat = mousse,
  eau_robinet = eau,
  malade = malade,
  date_heure_debut = format(date_debut, "%Y-%m-%d %H:%M"),
  symptomes = symptomes,
  hospitalise = hospitalise
)
# Saisie imparfaite volontaire (à nettoyer au palier 2)
epidemie$sexe[sample(m, 6)] <- c("f", "Femme", "h", "M", "homme", " F")
epidemie$age[sample(m, 3)]  <- c(-1, 999, NA)

# -----------------------------------------------------------------------------
# 5. essai_hta.csv : essai randomisé fictif sur un antihypertenseur
#    format "large" : PAS mesurée à M0, M3, M6, M12, avec un effet centre
# -----------------------------------------------------------------------------
k <- 300
centre <- sample(sprintf("C%02d", 1:12), k, replace = TRUE)
effet_centre <- rnorm(12, 0, 5)
names(effet_centre) <- sprintf("C%02d", 1:12)
bras <- sample(c("Placebo", "Traitement"), k, replace = TRUE)
age_e <- round(runif(k, 40, 80))
pas0 <- round(rnorm(k, 158, 10) + effet_centre[centre])
eff_patient <- rnorm(k, 0, 6)
mesure <- function(mois) {
  round(pas0 - 1.0 * mois * 0.4 - (bras == "Traitement") * pmin(mois, 6) * 2.1 +
          eff_patient + rnorm(k, 0, 5))
}
essai <- data.frame(
  id = sprintf("E%03d", seq_len(k)), centre, bras, age = age_e,
  sexe = sample(c("F", "H"), k, replace = TRUE),
  pas_m0 = pas0, pas_m3 = mesure(3), pas_m6 = mesure(6), pas_m12 = mesure(12)
)
# Perdus de vue
perdus <- sample(k, 30)
essai$pas_m12[perdus] <- NA
essai$pas_m6[perdus[1:10]] <- NA

# -----------------------------------------------------------------------------
# 6. Données manquantes de type MAR dans la cohorte (palier 2, imputation)
#    Le cholestérol manque plus souvent chez les patients jeunes et sans
#    diabète (moins de bilans biologiques) : manquant « au hasard » (MAR)
#    conditionnellement à l'âge et au diabète, mais pas complètement au hasard.
# -----------------------------------------------------------------------------
p_manquant <- plogis(-1.2 - 0.05 * (patients$age - 58) - 1.0 * patients$diabete)
patients$cholesterol[runif(n) < p_manquant] <- NA

# -----------------------------------------------------------------------------
# 7. epidemie_respiratoire.csv : incidence quotidienne d'une épidémie
#    respiratoire, simulée par l'équation de renouvellement avec un Rt connu
#    (2,2 avant les mesures de contrôle du jour 35, puis 0,85).
# -----------------------------------------------------------------------------
jours <- 120
rt_vrai <- ifelse(seq_len(jours) < 35, 2.2, 0.85)
si <- dgamma(1:20, shape = 4.5, rate = 1) ; si <- si / sum(si)   # intervalle sériel, moyenne ~4,5 j
incid <- numeric(jours); incid[1:3] <- c(3, 4, 6)
for (j in 4:jours) {
  pression <- sum(incid[(j - 1):max(1, j - 20)] * si[seq_len(min(20, j - 1))])
  incid[j] <- rpois(1, rt_vrai[j] * pression)
}
respiratoire <- data.frame(
  date = as.Date("2025-01-06") + seq_len(jours) - 1,
  cas = incid,
  rt_vrai = rt_vrai
)

# -----------------------------------------------------------------------------
# 8. surveillance_salmonellose.csv : 7 années de cas hebdomadaires avec
#    saisonnalité estivale, tendance légère et 6 épidémies injectées
#    (colonne `epidemie_injectee`, à retrouver par les algorithmes de détection)
# -----------------------------------------------------------------------------
semaines_tot <- 7 * 52
t_sem <- seq_len(semaines_tot)
lambda <- exp(log(12) + 0.0008 * t_sem + 0.55 * sin(2 * pi * (t_sem - 13) / 52))
debuts <- c(70, 130, 205, 260, 300, 345)
flag <- rep(0L, semaines_tot)
for (d in debuts) {
  duree <- 4
  lambda[d:(d + duree - 1)] <- lambda[d:(d + duree - 1)] + c(8, 18, 14, 6)
  flag[d:(d + duree - 1)] <- 1L
}
salmonellose <- data.frame(
  annee = 2018 + (t_sem - 1) %/% 52,
  semaine = (t_sem - 1) %% 52 + 1,
  cas = rnbinom(semaines_tot, mu = lambda, size = 25),
  epidemie_injectee = flag
)

# -----------------------------------------------------------------------------
# 9. enquete_ponderee.csv : enquête de santé par sondage stratifié à deux
#    degrés (5 strates = régions, communes tirées puis ménages). Les grandes
#    régions sont sous-représentées : les poids corrigent ce déséquilibre.
# -----------------------------------------------------------------------------
enq_list <- lapply(regions, function(r) {
  pop_r <- regions_df$population[regions_df$region == r]
  n_communes <- 8
  par_commune <- 25
  do.call(rbind, lapply(seq_len(n_communes), function(cm) {
    effet_commune <- rnorm(1, 0, 0.4)
    age_e <- round(runif(par_commune, 18, 85))
    obese_e <- rbinom(par_commune, 1, plogis(-1.6 + 0.015 * (age_e - 50) + effet_commune +
                                         0.9 * (r == "Nord") - 0.8 * (r == "Centre")))
    data.frame(
      region = r,
      commune = sprintf("%s-%02d", substr(r, 1, 3), cm),
      age = age_e,
      sexe = sample(c("F", "H"), par_commune, replace = TRUE),
      obesite = obese_e,
      renoncement_soins = rbinom(par_commune, 1, plogis(-1.8 + 0.6 * obese_e + effet_commune)),
      poids = pop_r * 0.8 / (n_communes * par_commune)   # adultes / individus enquêtés
    )
  }))
})
enquete <- do.call(rbind, enq_list)
enquete$id <- seq_len(nrow(enquete))
enquete <- enquete[, c("id", "region", "commune", "age", "sexe", "obesite",
                       "renoncement_soins", "poids")]

# -----------------------------------------------------------------------------
# 10. cas_temoins_apparies.csv : étude cas-témoins sur la légionellose,
#     chaque cas apparié à 3 témoins sur l'âge et le sexe. Exposition étudiée :
#     tour aéroréfrigérante à moins de 2 km du domicile (OR vrai = 3).
# -----------------------------------------------------------------------------
n_cas <- 80
ct <- do.call(rbind, lapply(seq_len(n_cas), function(i) {
  age_i <- round(runif(1, 40, 85)); sexe_i <- sample(c("F", "H"), 1, prob = c(.35, .65))
  tabac_strate <- runif(1, 0.15, 0.45)
  data.frame(
    paire = i,
    cas = c(1, 0, 0, 0),
    age = age_i + c(0, round(runif(3, -3, 3))),
    sexe = sexe_i,
    tour_2km = c(rbinom(1, 1, 0.45), rbinom(3, 1, 0.215)),
    tabac = c(rbinom(1, 1, tabac_strate * 1.8), rbinom(3, 1, tabac_strate)),
    diabete = c(rbinom(1, 1, 0.22), rbinom(3, 1, 0.12))
  )
}))

# -----------------------------------------------------------------------------
# 11. test_diagnostique.csv : un test rapide (score continu de 0 à 100)
#     comparé à la PCR (référence) chez 400 patients.
# -----------------------------------------------------------------------------
pcr <- rbinom(400, 1, 0.25)
score <- round(pmin(100, pmax(0, ifelse(pcr == 1, rnorm(400, 62, 15), rnorm(400, 38, 14)))))
test_diag <- data.frame(id = 1:400, pcr = pcr, score_rapide = score,
                        test_positif = as.integer(score >= 50),
                        age = round(runif(400, 1, 90)))

# -----------------------------------------------------------------------------
# Écriture
# -----------------------------------------------------------------------------
dossier <- if (dir.exists("donnees")) "donnees" else "."
write.csv(regions_df, file.path(dossier, "regions.csv"), row.names = FALSE)
write.csv(patients,   file.path(dossier, "patients.csv"), row.names = FALSE)
write.csv(grippe,     file.path(dossier, "surveillance_grippe.csv"), row.names = FALSE)
write.csv(epidemie,   file.path(dossier, "epidemie_gastro.csv"), row.names = FALSE)
write.csv(essai,      file.path(dossier, "essai_hta.csv"), row.names = FALSE)
write.csv(respiratoire, file.path(dossier, "epidemie_respiratoire.csv"), row.names = FALSE)
write.csv(salmonellose, file.path(dossier, "surveillance_salmonellose.csv"), row.names = FALSE)
write.csv(enquete,    file.path(dossier, "enquete_ponderee.csv"), row.names = FALSE)
write.csv(ct,         file.path(dossier, "cas_temoins_apparies.csv"), row.names = FALSE)
write.csv(test_diag,  file.path(dossier, "test_diagnostique.csv"), row.names = FALSE)
message("Jeux de données écrits dans ", normalizePath(dossier))
