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
