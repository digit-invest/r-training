# Vérifie que tout le code de la formation s'exécute sans erreur.
# Usage (depuis la racine du dépôt) : Rscript outils/verifier.R
# - exécute chaque script .R des dossiers corriges/ et projet/ ;
# - extrait le code des fichiers .qmd (cours, corrigés, projets) et l'exécute,
#   en fournissant les `params` déclarés dans l'en-tête et en ignorant les
#   blocs marqués `eval: false` ou `error: true`.

racine <- here::here()
fichiers <- list.files(racine, pattern = "\\.(R|qmd)$", recursive = TRUE, full.names = TRUE)
fichiers <- fichiers[grepl("palier-", fichiers)]
fichiers <- fichiers[!grepl("/package-episurv/|/app/", fichiers)]

extraire_code <- function(qmd) {
  lignes <- readLines(qmd, warn = FALSE)
  # paramètres de l'en-tête YAML
  delims <- which(lignes == "---")
  yaml <- if (length(delims) >= 2) {
    yaml_txt <- lignes[(delims[1] + 1):(delims[2] - 1)]
    tryCatch(yaml::yaml.load(paste(yaml_txt, collapse = "\n")), error = function(e) list())
  } else list()
  code <- character()
  dans_bloc <- FALSE
  garder <- TRUE
  for (l in lignes) {
    if (!dans_bloc && grepl("^```\\{r", l)) {
      dans_bloc <- TRUE; garder <- TRUE; next
    }
    if (dans_bloc && grepl("^```\\s*$", l)) {
      dans_bloc <- FALSE; next
    }
    if (dans_bloc) {
      if (grepl("^#\\|\\s*(eval:\\s*false|error:\\s*true)", l)) garder <- FALSE
      if (garder) code <- c(code, l)
    }
  }
  # Supprimer les blocs déjà ajoutés d'un bloc non gardé n'est pas nécessaire :
  # les options #| sont toujours en tête de bloc.
  list(params = yaml$params, code = code)
}

resultats <- vapply(fichiers, function(f) {
  env <- new.env(parent = globalenv())
  ok <- tryCatch({
    grDevices::pdf(NULL)
    on.exit(grDevices::dev.off(), add = TRUE)
    if (grepl("\\.qmd$", f)) {
      x <- extraire_code(f)
      env$params <- x$params
      eval(parse(text = x$code), envir = env)
    } else {
      sys.source(f, envir = env)
    }
    TRUE
  }, error = function(e) {
    message("ÉCHEC ", sub(paste0(racine, "/"), "", f), " : ", conditionMessage(e))
    FALSE
  })
  ok
}, logical(1))

cat(sprintf("\n%d fichiers vérifiés, %d en échec.\n", length(resultats), sum(!resultats)))
if (any(!resultats)) quit(status = 1)
