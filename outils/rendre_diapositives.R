# Rend les cours de la formation en diapositives revealjs (thème sobre commun).
# Usage (depuis la racine du dépôt) :
#   Rscript outils/rendre_diapositives.R               # tous les cours
#   Rscript outils/rendre_diapositives.R palier-1 J3   # filtres combinés (ET)
#
# Sont rendus tous les fichiers .qmd des dossiers palier-*/cours/ dont l'en-tête
# déclare le format revealjs : un nouveau cours est donc pris en compte sans
# rien modifier ici. Résultat : _diapositives/<palier>/cours/<jour>.html
# Réglages communs (thème, taille, numérotation) : _quarto-diapositives.yml.

cours <- Sys.glob("palier-*/cours/*.qmd")
declare_revealjs <- vapply(cours, function(f) {
  l <- readLines(f, warn = FALSE, encoding = "UTF-8")
  fin <- which(l == "---")[2]
  !is.na(fin) && any(grepl("^\\s+revealjs\\s*:", l[seq_len(fin)]))
}, logical(1))
cours <- cours[declare_revealjs]

filtres <- commandArgs(trailingOnly = TRUE)
for (m in filtres) cours <- cours[grepl(m, cours, fixed = TRUE)]
if (length(cours) == 0) stop("Aucun cours ne correspond aux filtres : ", paste(filtres, collapse = " "))

echecs <- character()
for (f in cours) {
  message("→ ", f)
  statut <- system2("quarto", c("render", shQuote(f), "--profile", "diapositives", "--to", "revealjs"))
  if (!identical(statut, 0L)) echecs <- c(echecs, f)
}

# Quarto recopie aussi les ressources déclarées dans _quarto.yml pour le site
# (données, scripts, voire un _site/ existant) : ne garder que les diapositives.
superflu <- setdiff(list.files("_diapositives", all.files = TRUE, no.. = TRUE),
                    grep("^palier-", list.files("_diapositives"), value = TRUE))
unlink(file.path("_diapositives", superflu), recursive = TRUE)

message("\n", length(cours) - length(echecs), " / ", length(cours), " cours rendus dans _diapositives/")
if (length(echecs) > 0) {
  message("Échecs :\n  ", paste(echecs, collapse = "\n  "))
  quit(status = 1)
}
