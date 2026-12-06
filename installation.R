# Installation des packages utilisés dans la formation
# À exécuter une fois : source("installation.R")

palier1 <- c("here", "readr", "dplyr", "ggplot2", "tidyr", "gtsummary", "flextable")
palier2 <- c("stringr", "lubridate", "purrr", "broom", "survival", "knitr",
             "rmarkdown", "quarto", "forcats", "sf", "classInt", "patchwork", "mice", "leaflet",
             "readxl", "haven", "writexl", "labelled", "jsonlite", "survey", "sandwich",
             "lmtest", "epiR", "pROC", "pwr")
palier3 <- c("rlang", "R6", "bench", "data.table", "future", "furrr", "Rcpp",
             "MASS", "lme4", "mgcv", "shiny", "bslib", "targets",
             "devtools", "usethis", "roxygen2", "testthat", "covr", "renv", "yaml",
             "EpiEstim", "deSolve", "surveillance",
             # gros volumes
             "DBI", "duckdb", "dbplyr", "arrow",
             # causalité et apprentissage
             "dagitty", "ggdag", "MatchIt", "WeightIt", "cobalt", "marginaleffects",
             "EValue", "tidymodels", "glmnet", "ranger",
             # mise en production
             "tarchetypes", "plumber", "logger")

a_installer <- setdiff(c(palier1, palier2, palier3), rownames(installed.packages()))
if (length(a_installer) > 0) install.packages(a_installer)
message("Tous les packages sont installés.")
