# =============================================================================
# Vérifier son installation avant la formation
# -----------------------------------------------------------------------------
# Usage : ouvrir r-training.Rproj dans RStudio, puis dans la console :
#   source("outils/verifier_installation.R")
# Paramètre facultatif : palier <- 2 avant de lancer, pour vérifier aussi
# les packages des paliers 2 et 3 (par défaut : palier 1).
# R de base uniquement : le script fonctionne même si rien n'est installé.
# =============================================================================

if (!exists("palier")) palier <- 1
problemes <- 0
ok   <- function(...) cat("  [OK]      ", ..., "\n", sep = "")
pb   <- function(..., solution) {
  problemes <<- problemes + 1
  cat("  [PROBLÈME] ", ..., "\n", "             -> ", solution, "\n", sep = "")
}

cat("\n=== Vérification de l'environnement pour la formation R ===\n\n")

# 1. Version de R -------------------------------------------------------------
v <- getRversion(); v_txt <- as.character(v)
if (v >= "4.3.0") ok("R ", v_txt) else
  pb("R ", v_txt, " est trop ancien",
     solution = "installez la dernière version de R depuis https://cran.r-project.org/")

# 2. RStudio ------------------------------------------------------------------
if (Sys.getenv("RSTUDIO") == "1") ok("RStudio détecté") else
  cat("  [INFO]     RStudio non détecté (ce n'est pas bloquant si vous utilisez Positron ou VS Code)\n")

# 3. Répertoire de travail ----------------------------------------------------
if (file.exists("r-training.Rproj")) ok("Répertoire de travail : projet r-training") else
  pb("Le répertoire de travail n'est pas la racine du projet (", getwd(), ")",
     solution = "ouvrez le fichier r-training.Rproj (File > Open Project), puis relancez ce script")

# 4. Chemin avec caractères spéciaux (problème fréquent sous Windows) --------
if (grepl("[^ -~]", normalizePath("."))) {
  cat("  [ATTENTION] Le chemin du projet contient des accents ou caractères spéciaux.\n",
      "             -> si vous rencontrez des erreurs de lecture de fichiers, déplacez le projet\n",
      "                dans un dossier sans accent, par exemple C:/formation/r-training\n", sep = "")
}

# 5. Accès aux données ----------------------------------------------------------
if (file.exists(file.path("donnees", "patients.csv"))) {
  d <- tryCatch(utils::read.csv(file.path("donnees", "patients.csv")), error = function(e) NULL)
  if (!is.null(d) && nrow(d) == 800) ok("Données de la formation lisibles") else
    pb("Le fichier donnees/patients.csv est illisible ou incomplet",
       solution = "re-téléchargez le dépôt ou lancez Rscript donnees/generer_donnees.R")
} else {
  pb("Dossier donnees/ introuvable",
     solution = "vérifiez que vous avez ouvert le projet r-training")
}

# 6. Accès à internet / au CRAN -------------------------------------------------
cran <- tryCatch({
  con <- url("https://cloud.r-project.org/src/contrib/PACKAGES", open = "r")
  close(con); TRUE
}, error = function(e) FALSE, warning = function(w) FALSE)
if (cran) ok("Accès au CRAN") else
  pb("Impossible de joindre le CRAN",
     solution = paste("sur un poste d'entreprise, demandez la configuration du proxy",
                      "(variables http_proxy / https_proxy dans ~/.Renviron)",
                      "ou utilisez Posit Cloud (https://posit.cloud)"))

# 7. Packages ---------------------------------------------------------------
paquets <- list(
  `1` = c("here", "readr", "dplyr", "ggplot2", "tidyr", "gtsummary", "flextable"),
  `2` = c("stringr", "lubridate", "purrr", "broom", "survival", "knitr", "rmarkdown",
          "quarto", "forcats", "sf", "mice"),
  `3` = c("rlang", "R6", "bench", "data.table", "Rcpp", "MASS", "lme4", "mgcv", "shiny",
          "bslib", "devtools", "testthat", "roxygen2", "EpiEstim", "deSolve", "surveillance")
)
requis <- unlist(paquets[as.character(seq_len(min(palier, 3)))])
manquants <- requis[!vapply(requis, requireNamespace, logical(1), quietly = TRUE)]
if (length(manquants) == 0) ok(length(requis), " packages du palier ", palier, " installés") else
  pb("Packages manquants : ", paste(manquants, collapse = ", "),
     solution = paste0('install.packages(c("', paste(manquants, collapse = '", "'), '"))'))

# 8. Compilation (palier 3 : Rcpp, packages) -----------------------------------
if (palier >= 3) {
  if (nzchar(Sys.which("make")) || nzchar(Sys.which("gcc"))) ok("Outils de compilation présents") else
    pb("Outils de compilation absents (nécessaires pour Rcpp)",
       solution = paste("Windows : installez Rtools (https://cran.r-project.org/bin/windows/Rtools/) ;",
                        "macOS : xcode-select --install"))
}

# 9. Quarto ------------------------------------------------------------------
if (nzchar(Sys.which("quarto")) || Sys.getenv("RSTUDIO") == "1") ok("Quarto disponible") else
  cat("  [INFO]     Quarto non trouvé dans le PATH : installez-le depuis https://quarto.org (fourni avec RStudio)\n")

cat("\n")
if (problemes == 0) {
  cat("Tout est prêt. Bonne formation !\n\n")
} else {
  cat(problemes, " problème(s) à corriger avant la formation (voir ci-dessus).\n",
      "Consultez aussi la FAQ : palier-1-initiation/cours/J0-installation.qmd\n\n", sep = "")
}
