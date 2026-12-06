# Vérifie l'accessibilité des supports de cours :
# - chaque bloc de code qui produit une figure a un texte alternatif (fig-alt) ;
# - aucune palette réputée inadaptée aux daltoniens (rouge / vert purs) n'est utilisée.
# Usage : Rscript outils/verifier_accessibilite.R

fichiers <- list.files(here::here(), pattern = "\\.qmd$", recursive = TRUE, full.names = TRUE)
fichiers <- fichiers[grepl("palier-|formateur/", fichiers)]
motif_figure <- "ggplot\\(|\\bplot\\(|densityplot\\(|love\\.plot\\(|autoplot\\(|courbe_saison\\(|ggdag"
problemes <- character()

for (f in fichiers) {
  lignes <- readLines(f, warn = FALSE)
  debuts <- grep("^```\\{r", lignes)
  for (d in debuts) {
    fin <- d + which(grepl("^```\\s*$", lignes[(d + 1):length(lignes)]))[1]
    bloc <- lignes[(d + 1):(fin - 1)]
    options <- bloc[grepl("^#\\|", bloc)]
    code <- bloc[!grepl("^#", bloc)]
    if (any(grepl("eval:\\s*false|include:\\s*false", options))) next
    if (any(grepl(motif_figure, code)) && !any(grepl("fig-alt:", options))) {
      problemes <- c(problemes, sprintf("%s:%d : figure sans texte alternatif (fig-alt)",
                                        sub(paste0(here::here(), "/"), "", f), d))
    }
    if (any(grepl('"(red|green)"', code)) && any(grepl('"(red|green)"', code))) {
      if (sum(grepl('"red"', code)) > 0 && sum(grepl('"green"', code)) > 0) {
        problemes <- c(problemes, sprintf("%s:%d : rouge et vert dans la même figure",
                                          sub(paste0(here::here(), "/"), "", f), d))
      }
    }
  }
}

if (length(problemes)) {
  cat(problemes, sep = "\n")
  cat(sprintf("\n%d problème(s) d'accessibilité.\n", length(problemes)))
  quit(status = 1)
}
cat(sprintf("Accessibilité : %d fichiers vérifiés, aucun problème.\n", length(fichiers)))
