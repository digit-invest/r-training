# Installation des packages utilisés dans la formation
# À exécuter une fois : source("installation.R")

palier1 <- c("here", "readr", "dplyr", "ggplot2", "tidyr")
palier2 <- c("stringr", "lubridate", "purrr", "broom", "survival", "knitr",
             "rmarkdown", "quarto", "forcats", "flextable")
palier3 <- c("rlang", "R6", "bench", "data.table", "future", "furrr", "Rcpp",
             "MASS", "lme4", "mgcv", "shiny", "bslib", "targets",
             "devtools", "usethis", "roxygen2", "testthat", "covr", "renv", "yaml")

a_installer <- setdiff(c(palier1, palier2, palier3), rownames(installed.packages()))
if (length(a_installer) > 0) install.packages(a_installer)
message("Tous les packages sont installés.")
