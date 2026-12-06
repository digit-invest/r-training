# ============================================================================
# Palier 3 · Expert — J6 — Maladies transmissibles et détection d'épidémies
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-3-expert/cours/J6-maladies-transmissibles.qmd
#   palier-3-expert/corriges/J6-corrige.R
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

# ============================================================================
# 1. Cours — J6-maladies-transmissibles.qmd
# ============================================================================

# Diapositive : Objectifs de la journée --------------------------------------
library(dplyr)
library(readr)
library(ggplot2)

# Diapositive : L'équation de renouvellement ---------------------------------
resp <- read_csv(here::here("donnees", "epidemie_respiratoire.csv"), show_col_types = FALSE)
ggplot(resp, aes(date, cas)) +
  geom_col(fill = "steelblue") +
  geom_vline(xintercept = as.Date("2025-02-09"), linetype = "dashed") +
  annotate("text", x = as.Date("2025-02-11"), y = max(resp$cas), hjust = 0,
           label = "Mesures de contrôle") +
  labs(x = NULL, y = "Cas quotidiens", title = "Épidémie respiratoire (simulée)")

# Diapositive : Estimer Rt avec EpiEstim -------------------------------------
library(EpiEstim)
res <- estimate_R(
  incid = data.frame(dates = resp$date, I = resp$cas),
  method = "parametric_si",
  config = make_config(list(mean_si = 4.5, std_si = 2.1))   # fenêtres de 7 jours
)
tail(res$R[, c("t_start", "t_end", "Mean(R)", "Quantile.0.025(R)", "Quantile.0.975(R)")], 3)

# Diapositive : Rt estimé contre Rt réel -------------------------------------
rt <- res$R |>
  mutate(date = resp$date[t_end]) |>
  left_join(resp |> select(date, rt_vrai), by = "date")
ggplot(rt, aes(date)) +
  geom_ribbon(aes(ymin = `Quantile.0.025(R)`, ymax = `Quantile.0.975(R)`), fill = "grey80") +
  geom_line(aes(y = `Mean(R)`), linewidth = 1) +
  geom_step(aes(y = rt_vrai), colour = "firebrick", linetype = "dashed") +
  geom_hline(yintercept = 1) +
  labs(x = NULL, y = "Rt", subtitle = "Noir : estimé (IC 95 %) ; rouge : valeur simulée")

# Diapositive : Simuler un SEIR avec deSolve ---------------------------------
library(deSolve)
seir <- function(t, etat, p) {
  with(as.list(c(etat, p)), {
    N <- S + E + I + R
    beta_t <- beta * ifelse(t >= debut_mesures, 1 - efficacite, 1)
    list(c(dS = -beta_t * S * I / N,
           dE = beta_t * S * I / N - sigma * E,
           dI = sigma * E - gamma * I,
           dR = gamma * I))
  })
}
etat0 <- c(S = 999990, E = 0, I = 10, R = 0)
parametres <- c(beta = 0.6, sigma = 1 / 3, gamma = 1 / 4, debut_mesures = Inf, efficacite = 0)
sortie <- ode(etat0, times = 0:200, func = seir, parms = parametres) |> as.data.frame()
c(R0 = 0.6 / (1 / 4), pic_jour = sortie$time[which.max(sortie$I)],
  attaque_finale = round(100 * max(sortie$R) / 1e6, 1))

# Diapositive : Comparer des scénarios d'intervention ------------------------
scenarios <- expand.grid(efficacite = c(0, 0.3, 0.5), debut_mesures = c(30, 50))
res_sc <- lapply(seq_len(nrow(scenarios)), function(i) {
  p <- parametres
  p["efficacite"] <- scenarios$efficacite[i]; p["debut_mesures"] <- scenarios$debut_mesures[i]
  ode(etat0, 0:200, seir, p) |> as.data.frame() |>
    mutate(scenario = sprintf("Réduction %d %% dès J%d",
                              100 * scenarios$efficacite[i], scenarios$debut_mesures[i]))
}) |> bind_rows()
ggplot(res_sc, aes(time, I / 1000, colour = scenario)) +
  geom_line(linewidth = 0.9) +
  labs(x = "Jours", y = "Infectieux (milliers)", colour = NULL)

# Diapositive : La série de salmonellose -------------------------------------
salmo <- read_csv(here::here("donnees", "surveillance_salmonellose.csv"), show_col_types = FALSE) |>
  mutate(t = row_number(), date = as.Date(paste(annee, 1, 1, sep = "-")) + (semaine - 1) * 7)
ggplot(salmo, aes(date, cas)) +
  geom_line(colour = "grey40") +
  geom_point(data = filter(salmo, epidemie_injectee == 1), colour = "firebrick") +
  labs(x = NULL, y = "Cas hebdomadaires", subtitle = "Rouge : semaines épidémiques simulées")

# Diapositive : Décomposer la série ------------------------------------------
serie <- ts(salmo$cas, start = c(2018, 1), frequency = 52)
plot(stl(serie, s.window = "periodic"))

# Diapositive : Le modèle de Serfling ----------------------------------------
reference <- filter(salmo, annee <= 2020)
m <- glm(cas ~ t + sin(2 * pi * t / 52) + cos(2 * pi * t / 52),
         family = quasipoisson, data = reference)
phi <- summary(m)$dispersion
salmo <- salmo |>
  mutate(attendu = predict(m, newdata = salmo, type = "response"),
         seuil = attendu + qnorm(0.975) * sqrt(phi * attendu),
         alerte = cas > seuil)

# Diapositive : Visualiser les alertes Serfling ------------------------------
ggplot(filter(salmo, annee >= 2021), aes(date)) +
  geom_line(aes(y = cas), colour = "grey40") +
  geom_line(aes(y = seuil), colour = "orange", linetype = "dashed") +
  geom_point(data = ~ filter(.x, alerte), aes(y = cas), colour = "red", size = 2) +
  geom_point(data = ~ filter(.x, epidemie_injectee == 1), aes(y = cas), shape = 1, size = 4) +
  labs(x = NULL, y = "Cas", subtitle = "Points rouges : alertes ; cercles : épidémies simulées")

# Diapositive : L'algorithme de Farrington -----------------------------------
library(surveillance)
salmo_sts <- sts(observed = salmo$cas, start = c(2018, 1), frequency = 52)
debut_eval <- which(salmo$annee == 2021)[1]
far <- farringtonFlexible(salmo_sts, control = list(
  range = debut_eval:nrow(salmo), b = 2, w = 3, noPeriods = 10,
  weightsThreshold = 2.58, pastWeeksNotIncluded = 26, thresholdMethod = "nbPlugin",
  alpha = 0.01, populationOffset = FALSE))

# Diapositive : Résultat de Farrington ---------------------------------------
plot(far, main = "Farrington flexible (2021-2024)", legend.opts = NULL)

# Diapositive : Évaluer un algorithme de détection ---------------------------
evaluer <- function(alerte, verite) {
  c(sensibilite = mean(alerte[verite == 1]),
    specificite = mean(!alerte[verite == 0]),
    fausses_alertes_par_an = sum(alerte & verite == 0) / (length(alerte) / 52))
}
eval_periode <- salmo$annee >= 2021
rbind(
  serfling = evaluer(salmo$alerte[eval_periode], salmo$epidemie_injectee[eval_periode]),
  farrington = evaluer(as.logical(alarms(far)), salmo$epidemie_injectee[eval_periode])
) |> round(2)

# Diapositive : Intégrer la détection dans un outil --------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# library(episurv)
# detecter_exces(salmo$cas, reference = salmo$annee <= 2020, periode = 52)


# ============================================================================
# 2. Corrigé des exercices — J6-corrige.R
# ============================================================================

# J6 — Corrigé : maladies transmissibles et détection d'épidémies
# Palier 3 · Expert
library(dplyr)
library(readr)
library(ggplot2)
library(EpiEstim)
library(deSolve)
library(surveillance)

resp <- read_csv(here::here("donnees", "epidemie_respiratoire.csv"), show_col_types = FALSE)
incid <- data.frame(dates = resp$date, I = resp$cas)

# Exercice 1 ------------------------------------------------------------------
estimer_rt <- function(fenetre, mean_si = 4.5, std_si = 2.1) {
  t_start <- seq(2, nrow(incid) - fenetre + 1)
  r <- estimate_R(incid, method = "parametric_si",
                  config = make_config(list(mean_si = mean_si, std_si = std_si,
                                            t_start = t_start,
                                            t_end = t_start + fenetre - 1)))$R
  r$date <- resp$date[r$t_end]
  r$fenetre <- fenetre
  r
}
r7 <- estimer_rt(7)
premier_sous_1 <- r7$date[which(r7$`Mean(R)` < 1)[1]]
premier_sous_1
as.numeric(premier_sous_1 - resp$date[35])   # retard en jours

bind_rows(estimer_rt(3), r7, estimer_rt(14)) |>
  ggplot(aes(date, `Mean(R)`, colour = factor(fenetre), fill = factor(fenetre))) +
  geom_ribbon(aes(ymin = `Quantile.0.025(R)`, ymax = `Quantile.0.975(R)`),
              alpha = 0.15, colour = NA) +
  geom_line() + geom_hline(yintercept = 1) +
  labs(colour = "Fenêtre (j)", fill = "Fenêtre (j)", y = "Rt")
# Fenêtre courte : réagit vite mais estimation bruitée ; fenêtre longue : lisse
# mais en retard.

# Exercice 2 ------------------------------------------------------------------
sapply(c(3, 4.5, 6), function(m) {
  r <- estimer_rt(7, mean_si = m, std_si = m * 2.1 / 4.5)
  mean(r$`Mean(R)`[r$t_end %in% 15:30])
})
# Pour un même taux de croissance, un intervalle sériel plus long implique un
# Rt plus élevé : chaque génération met plus de temps à se produire.

# Exercice 3 ------------------------------------------------------------------
seir <- function(t, x, p) {
  with(as.list(c(x, p)), {
    N <- S + E + I + R
    b <- beta * ifelse(t >= 35, 1 - reduction, 1)
    list(c(-b * S * I / N, b * S * I / N - sigma * E, sigma * E - gamma * I, gamma * I,
           sigma * E))   # dernière : cumul des nouveaux cas (E -> I)
  })
}
gamma <- 1 / 2.5; sigma <- 1 / 2   # temps de génération moyen = 2 + 2,5 = 4,5 j
x0 <- c(S = 1e6 - 3, E = 0, I = 3, R = 0, C = 0)
simuler <- function(beta, reduction = 0.61, jours = 0:119) {
  out <- ode(x0, jours, seir, c(beta = beta, sigma = sigma, gamma = gamma,
                                reduction = reduction)) |> as.data.frame()
  c(out$C[1], diff(out$C))
}
beta_vrai <- 2.2 * gamma
resp$seir <- simuler(beta_vrai)
ggplot(resp, aes(date)) +
  geom_col(aes(y = cas), fill = "grey70") +
  geom_line(aes(y = seir), colour = "firebrick", linewidth = 1) +
  labs(y = "Cas quotidiens", subtitle = "Barres : observé ; courbe : SEIR")
# Le SEIR et la simulation par équation de renouvellement ne coïncident pas
# exactement : les durées du SEIR suivent des lois exponentielles, alors que
# l'intervalle sériel simulé suit une loi gamma, plus concentrée. À R0 égal, la
# croissance du SEIR est donc un peu différente.

perte <- function(log_beta) {
  sim <- simuler(exp(log_beta), jours = 0:29)
  sum((log1p(sim) - log1p(resp$cas[1:30]))^2)
}
fit <- optimize(perte, interval = log(c(0.2, 2)))
c(R0_estime = exp(fit$minimum) / gamma, R0_simule = 2.2)
# L'écart résiduel vient de la forme de la distribution des délais : un
# modèle mal spécifié donne un R0 biaisé même avec des données parfaites.

# Exercice 4 ------------------------------------------------------------------
salmo <- read_csv(here::here("donnees", "surveillance_salmonellose.csv"), show_col_types = FALSE) |>
  mutate(t = row_number())
ref <- salmo$annee <= 2020
evaluer <- function(alerte, verite) {
  c(sensibilite = mean(alerte[verite == 1]),
    specificite = mean(!alerte[verite == 0]),
    fausses_alertes_an = sum(alerte & verite == 0) / (length(alerte) / 52))
}
serfling <- function(k) {
  harm <- paste(sprintf("sin(2*pi*%d*t/52) + cos(2*pi*%d*t/52)", 1:k, 1:k), collapse = " + ")
  f <- as.formula(paste("cas ~ t +", harm))
  m <- glm(f, family = quasipoisson, data = salmo[ref, ])
  mu <- predict(m, salmo, type = "response")
  list(seuil = mu + qnorm(0.975) * sqrt(summary(m)$dispersion * mu),
       aic = AIC(glm(f, family = poisson, data = salmo[ref, ])))
}
s1 <- serfling(1); s2 <- serfling(2)
c(aic_1 = s1$aic, aic_2 = s2$aic)
evaluer((salmo$cas > s1$seuil)[!ref], salmo$epidemie_injectee[!ref])

# Exercice 5 ------------------------------------------------------------------
sts_salmo <- sts(observed = salmo$cas, start = c(2018, 1), frequency = 52)
plage <- which(!ref)
verite <- salmo$epidemie_injectee[plage]
debuts <- which(diff(c(0, verite)) == 1)
delai_moyen <- function(alerte) {
  mean(sapply(debuts, function(d) {
    a <- which(alerte[d:min(length(alerte), d + 5)])
    if (length(a) == 0) NA else a[1] - 1
  }), na.rm = TRUE)
}
sapply(c(0.001, 0.01, 0.05), function(a) {
  f <- farringtonFlexible(sts_salmo, control = list(
    range = plage, b = 2, w = 3, noPeriods = 10, weightsThreshold = 2.58,
    pastWeeksNotIncluded = 26, thresholdMethod = "nbPlugin", alpha = a,
    populationOffset = FALSE))
  al <- as.logical(alarms(f))
  c(alpha = a, evaluer(al, verite), delai_moyen_semaines = delai_moyen(al))
}) |> t() |> round(3)
# Maladie grave mais investigation coûteuse : alpha intermédiaire (0,01), à
# ajuster après une période d'essai selon le nombre d'alertes traitables.

# Exercice 6 ------------------------------------------------------------------
source(here::here("palier-3-expert", "projet", "package-episurv", "R", "detection.R"))
res <- detecter_exces(salmo$cas, reference = ref)
identical(res$alerte, as.vector(salmo$cas > s1$seuil))

evaluer_alertes <- function(alerte, verite, periode = 52) {
  stopifnot(is.logical(alerte), length(alerte) == length(verite))
  debuts <- which(diff(c(0, verite)) == 1)
  delais <- vapply(debuts, function(d) {
    fin <- d; while (fin < length(verite) && verite[fin + 1] == 1) fin <- fin + 1
    a <- which(alerte[d:fin]); if (length(a) == 0) NA_real_ else a[1] - 1
  }, numeric(1))
  data.frame(
    sensibilite = mean(alerte[verite == 1]),
    specificite = mean(!alerte[verite == 0]),
    fausses_alertes_par_cycle = sum(alerte & verite == 0) / (length(alerte) / periode),
    epidemies_detectees = mean(!is.na(delais)),
    delai_moyen = mean(delais, na.rm = TRUE)
  )
}
evaluer_alertes(res$alerte[!ref], salmo$epidemie_injectee[!ref])
# Dans le package : ajouter cette fonction dans R/detection.R avec ses balises
# roxygen (@param, @return, @examples, @export) et des tests du type :
#   expect_equal(evaluer_alertes(c(FALSE, TRUE, TRUE), c(0, 1, 1))$sensibilite, 1)

