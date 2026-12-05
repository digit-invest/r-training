# J2 — Corrigé : performance
# Palier 3 · Expert
library(dplyr)
library(data.table)
library(survival)
library(parallel)

# Exercice 1 ------------------------------------------------------------------
set.seed(1)
y <- rpois(1e4, 100)
mm_boucle <- function(x) {
  r <- rep(NA_real_, length(x))
  for (i in 3:length(x)) r[i] <- (x[i] + x[i - 1] + x[i - 2]) / 3
  r
}
mm_filter <- function(x) as.numeric(stats::filter(x, rep(1 / 3, 3), sides = 1))
mm_dt <- function(x) frollmean(x, 3)
bench::mark(mm_boucle(y), mm_filter(y), mm_dt(y))[, c("expression", "median")]

# Exercice 2 ------------------------------------------------------------------
patients <- fread(here::here("donnees", "patients.csv"))
plus_ages <- function(df) {
  res <- c()
  for (i in 1:nrow(df)) {
    n <- 0
    for (j in 1:nrow(df)) {
      if (df$region[j] == df$region[i] && df$age[j] > df$age[i]) n <- n + 1
    }
    res <- c(res, n)
  }
  res
}
plus_ages_vect <- function(df) {
  # Dans chaque région : nombre de patients strictement plus âgés
  # = effectif du groupe - rang « max » de l'âge
  ave(df$age, df$region, FUN = function(a) length(a) - rank(a, ties.method = "max"))
}
sous <- patients[1:300]          # la version lente est quadratique
system.time(r_lent <- plus_ages(sous))
system.time(r_vite <- plus_ages_vect(sous))
stopifnot(all.equal(r_lent, as.numeric(r_vite)))

# Exercice 3 ------------------------------------------------------------------
grippe <- fread(here::here("donnees", "surveillance_grippe.csv"))
grippe[, `:=`(incidence = cas / population * 1e5,
              rang = fifelse(semaine >= 40, semaine - 39L, semaine + 13L))]
grippe[order(rang),
       .(total = sum(cas), pic = max(cas), semaine_pic = semaine[which.max(cas)]),
       by = .(saison, region)]
setorder(grippe, saison, region, rang)
grippe[, incidence_cumulee := cumsum(incidence), by = .(saison, region)]
grippe[region == "Nord" & saison == "2024-2025", .(semaine, incidence, incidence_cumulee)][1:5]

n <- 5e6
gros <- data.table(region = sample(LETTERS[1:5], n, TRUE),
                   semaine = sample(1:52, n, TRUE),
                   commune = sample(1:2000, n, TRUE),
                   cas = rpois(n, 3))
gros_df <- as.data.frame(gros)
bench::mark(
  dplyr = gros_df |> group_by(region, semaine) |> summarise(cas = sum(cas), .groups = "drop"),
  data.table = gros[, .(cas = sum(cas)), by = .(region, semaine)],
  check = FALSE, iterations = 3
)[, c("expression", "median", "mem_alloc")]
rm(gros, gros_df); invisible(gc())

# Exercice 4 ------------------------------------------------------------------
patients[, pa := delai_suivi_jours / 365.25]
hr_diabete <- function(i, d) {
  idx <- sample(nrow(d), replace = TRUE)
  exp(coef(coxph(Surv(pa, evenement_cv) ~ diabete, data = d[idx])))
}
RNGkind("L'Ecuyer-CMRG")
set.seed(2026)
B <- 2000
nc <- if (.Platform$OS.type == "windows") 1 else min(4, detectCores())
t_seq <- system.time(boot_seq <- unlist(lapply(1:B, hr_diabete, d = patients)))
set.seed(2026)
t_par <- system.time(boot_par <- unlist(mclapply(1:B, hr_diabete, d = patients, mc.cores = nc)))
rbind(sequentiel = t_seq[["elapsed"]], parallele = t_par[["elapsed"]])
quantile(boot_par, c(0.025, 0.975))
exp(confint(coxph(Surv(pa, evenement_cv) ~ diabete, data = patients)))
RNGkind("default")

# Exercice 5 ------------------------------------------------------------------
Rcpp::cppFunction('
LogicalVector serie_alerte(NumericVector incidence, double seuil, int k) {
  int n = incidence.size(), consecutives = 0;
  LogicalVector res(n);
  for (int i = 0; i < n; i++) {
    consecutives = (incidence[i] > seuil) ? consecutives + 1 : 0;
    res[i] = consecutives >= k;
  }
  return res;
}')
serie_alerte_r <- function(incidence, seuil, k) {
  au_dessus <- incidence > seuil
  r <- rle(au_dessus)
  compteur <- unlist(lapply(seq_along(r$lengths), function(j)
    if (r$values[j]) seq_len(r$lengths[j]) else rep(0L, r$lengths[j])))
  compteur >= k
}
x <- c(100, 190, 200, 210, 150, 185, 186, 187, 188)
serie_alerte(x, 180, 3)
stopifnot(identical(serie_alerte(x, 180, 3), serie_alerte_r(x, 180, 3)))
big <- runif(1e6, 0, 400)
bench::mark(serie_alerte(big, 180, 3), serie_alerte_r(big, 180, 3))[, c("expression", "median")]
