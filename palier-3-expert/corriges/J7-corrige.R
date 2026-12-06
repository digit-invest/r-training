# J7 — Corrigé : gros volumes et bases de données
# Palier 3 · Expert
library(dplyr)
library(data.table)
library(DBI)
library(duckdb)
library(dbplyr)   # window_order(), window_frame(), sql_render()
library(arrow)

# Simulation (identique au cours, en plus petit pour aller vite)
set.seed(2026)
n <- 5e5
sejours <- data.table(
  id_sejour = seq_len(n),
  id_patient = sample(1.5e5, n, replace = TRUE),
  etablissement = sprintf("ETAB%03d", sample(120, n, replace = TRUE)),
  date_entree = as.Date("2022-01-01") + sample(0:1094, n, replace = TRUE),
  age = pmin(105L, as.integer(rgamma(n, shape = 4, scale = 14))),
  sexe = sample(c("F", "H"), n, replace = TRUE),
  diag_principal = sample(c("I21", "I50", "J18", "J44", "N39", "S72", "K35", "C34", "E11", "Z51"),
                          n, replace = TRUE, prob = c(4, 7, 9, 6, 8, 5, 4, 3, 4, 50))
)
sejours[, duree := rpois(n, ifelse(diag_principal %in% c("I50", "S72", "C34"), 9, 4))]
sejours[, deces := rbinom(n, 1, plogis(-6 + 0.05 * age + 1.2 * (diag_principal %in% c("I21", "C34")) +
                                         0.5 * (etablissement %in% c("ETAB007", "ETAB042"))))]

# Exercice 1 ------------------------------------------------------------------
con <- dbConnect(duckdb(), dbdir = file.path(tempdir(), "ex_sejours.duckdb"))
dbWriteTable(con, "sejours", sejours, overwrite = TRUE)
dbGetQuery(con, "
  SELECT etablissement, COUNT(*) AS n, AVG(duree) AS dms, AVG(deces) AS mortalite
  FROM sejours GROUP BY etablissement ORDER BY n DESC LIMIT 10")
t <- tbl(con, "sejours")
top <- t |>
  group_by(etablissement) |>
  summarise(n = n(), dms = mean(duree, na.rm = TRUE), mortalite = mean(deces, na.rm = TRUE)) |>
  slice_max(n, n = 10)
show_query(top)
collect(top)

# Exercice 2 ------------------------------------------------------------------
idm <- t |>
  filter(diag_principal == "I21") |>
  mutate(classe_age = case_when(age < 50 ~ "<50", age < 65 ~ "50-64",
                                age < 80 ~ "65-79", TRUE ~ "80+"))
taux_ref <- idm |>
  group_by(classe_age, sexe) |>
  summarise(taux_ref = mean(deces, na.rm = TRUE), .groups = "drop")
smr <- idm |>
  left_join(taux_ref, by = c("classe_age", "sexe")) |>
  group_by(etablissement) |>
  summarise(n = n(), observes = sum(deces, na.rm = TRUE), attendus = sum(taux_ref, na.rm = TRUE)) |>
  collect() |>
  mutate(smr = observes / attendus)
smr$ic_bas <- mapply(\(o, e) poisson.test(o, e)$conf.int[1], smr$observes, smr$attendus)
smr$ic_haut <- mapply(\(o, e) poisson.test(o, e)$conf.int[2], smr$observes, smr$attendus)
smr |> filter(ic_bas > 1) |> arrange(desc(smr))
# ETAB007 et ETAB042 (surmortalité simulée) doivent apparaître.

# Exercice 3 ------------------------------------------------------------------
sejours[, annee := as.integer(format(date_entree, "%Y"))]
dossier_pq <- file.path(tempdir(), "sejours_annee")
write_dataset(sejours, dossier_pq, partitioning = "annee", format = "parquet")
csv <- file.path(tempdir(), "sejours.csv")
fwrite(sejours, csv)
c(parquet_Mo = sum(file.size(list.files(dossier_pq, recursive = TRUE, full.names = TRUE))) / 1e6,
  csv_Mo = file.size(csv) / 1e6)
bench::mark(
  parquet = open_dataset(dossier_pq) |> filter(annee == 2024) |> count(diag_principal) |> collect(),
  csv = readr::read_csv(csv, show_col_types = FALSE) |> filter(annee == 2024) |> count(diag_principal),
  check = FALSE, iterations = 2
)[, c("expression", "median", "mem_alloc")]

# Exercice 4 ------------------------------------------------------------------
parcours <- t |>
  group_by(id_patient) |>
  window_order(date_entree) |>
  mutate(rang = row_number(),
         delai = lead(date_entree) - date_entree) |>
  ungroup()
rehosp <- parcours |>
  filter(rang == 1) |>
  group_by(diag_principal) |>
  summarise(n = n(), rehosp_30j = sum(as.integer(!is.na(delai) & delai <= 30), na.rm = TRUE)) |>
  collect() |>
  mutate(pct = ifelse(n < 11 | rehosp_30j < 11, NA, round(100 * rehosp_30j / n, 1)),
         rehosp_30j = ifelse(rehosp_30j < 11, NA, rehosp_30j)) |>
  arrange(desc(pct))
rehosp

dbDisconnect(con, shutdown = TRUE)
