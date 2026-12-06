# Vérifie que tout le code de la formation s'exécute sans erreur.
# Usage (depuis la racine du dépôt) : Rscript outils/verifier.R [motif ...]
# - exécute chaque script .R des dossiers corriges/ et projet/ ;
# - extrait le code des fichiers .qmd (cours, corrigés, projets) et l'exécute,
#   en fournissant les `params` déclarés dans l'en-tête et en ignorant les
#   blocs marqués `eval: false` ou `error: true`.
# Un fichier qui utilise un package non installé est signalé « IGNORÉ » et
# n'est pas compté en échec, sauf si la variable d'environnement
# VERIFIER_STRICT vaut "true" (c'est le cas dans l'intégration continue).

racine <- here::here()
fichiers <- list.files(racine, pattern = "\\.(R|qmd)$", recursive = TRUE, full.names = TRUE)
fichiers <- fichiers[grepl("palier-|formateur/", fichiers)]
# scripts/ contient des récapitulatifs générés à partir des cours et corrigés,
# déjà vérifiés ici à la source (leur fraîcheur est contrôlée par
# outils/recapituler_scripts.R --verifier)
fichiers <- fichiers[!startsWith(fichiers, file.path(racine, "scripts", ""))]
fichiers <- fichiers[!grepl("/package-episurv/|/app/|/production/|/produire\\.R$", fichiers)]
# Arguments facultatifs : motifs pour ne vérifier que certains fichiers
# (ex. Rscript outils/verifier.R J6 palier-3)
motifs <- commandArgs(trailingOnly = TRUE)
if (length(motifs) > 0) {
  fichiers <- fichiers[Reduce(`|`, lapply(motifs, grepl, x = fichiers, fixed = TRUE))]
}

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
  # Code en ligne `r ...` (hors blocs), évalué après les blocs
  hors_blocs <- lignes[!cumsum(grepl("^```", lignes)) %% 2 == 1 & !grepl("^```", lignes)]
  en_ligne <- unlist(regmatches(hors_blocs, gregexpr("`r [^`]+`", hors_blocs)))
  code <- c(code, sub("^`r ", "", sub("`$", "", en_ligne)))
  list(params = yaml$params, code = code)
}

packages_utilises <- function(code) {
  # Analyse syntaxique : ignore les commentaires et le contenu des chaînes
  pd <- tryCatch(utils::getParseData(parse(text = code, keep.source = TRUE)),
                 error = function(e) NULL)
  if (is.null(pd)) return(character())
  pd <- pd[pd$terminal, ]
  pkgs <- pd$text[pd$token == "SYMBOL_PACKAGE"]
  appels <- which(pd$token == "SYMBOL_FUNCTION_CALL" &
                    pd$text %in% c("library", "require", "requireNamespace"))
  for (i in appels) {
    suivant <- pd[(i + 1):min(nrow(pd), i + 3), ]
    arg <- suivant[suivant$token %in% c("SYMBOL", "STR_CONST"), "text"][1]
    if (!is.na(arg)) pkgs <- c(pkgs, gsub("[\"']", "", arg))
  }
  unique(setdiff(pkgs, c("base", "stats", "utils", "graphics", "grDevices", "methods",
                         "tools", "parallel")))
}
code_a_executer <- function(f) {
  if (grepl("\\.qmd$", f)) extraire_code(f)$code else readLines(f, warn = FALSE)
}
strict <- identical(Sys.getenv("VERIFIER_STRICT"), "true")
ignores <- character()

resultats <- vapply(fichiers, function(f) {
  manquants <- Filter(function(p) !requireNamespace(p, quietly = TRUE),
                      packages_utilises(code_a_executer(f)))
  if (length(manquants) > 0 && !strict) {
    message("IGNORÉ ", sub(paste0(racine, "/"), "", f), " (packages manquants : ",
            paste(manquants, collapse = ", "), ")")
    ignores <<- c(ignores, f)
    return(TRUE)
  }
  env <- new.env(parent = globalenv())
  courante <- NULL   # expression en cours, pour situer une erreur
  ok <- tryCatch({
    grDevices::pdf(NULL)
    on.exit(grDevices::dev.off(), add = TRUE)
    if (grepl("\\.qmd$", f)) {
      x <- extraire_code(f)
      env$params <- x$params
      exprs <- parse(text = x$code, keep.source = TRUE)
    } else {
      exprs <- parse(f, keep.source = TRUE, encoding = "UTF-8")
    }
    for (i in seq_along(exprs)) {
      courante <- exprs[i]
      eval(exprs[[i]], envir = env)
    }
    TRUE
  }, error = function(e) {
    ou <- ""
    if (!is.null(courante)) {
      txt <- as.character(attr(courante, "srcref")[[1]])
      ou <- paste0("\n    dans : ", substr(paste(trimws(txt), collapse = " "), 1, 160))
    }
    message("ÉCHEC ", sub(paste0(racine, "/"), "", f), " : ", conditionMessage(e), ou)
    FALSE
  })
  ok
}, logical(1))

cat(sprintf("\n%d fichiers vérifiés, %d en échec, %d ignorés.\n",
            length(resultats) - length(ignores), sum(!resultats), length(ignores)))
if (any(!resultats)) quit(status = 1)
