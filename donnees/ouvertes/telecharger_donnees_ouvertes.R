# =============================================================================
# Télécharger des données ouvertes réelles de santé publique
# -----------------------------------------------------------------------------
# Ces fichiers ne sont PAS stockés dans le dépôt : leur licence n'est pas
# toujours précisée et ils sont mis à jour chaque semaine. Le script les
# télécharge dans donnees/ouvertes/ et note la date d'extraction, pour que
# chaque analyse cite sa source et sa version.
#
# Usage (avec une connexion internet) :
#   source("donnees/ouvertes/telecharger_donnees_ouvertes.R")
#
# Sources :
# - Réseau Sentinelles (Inserm, Sorbonne Université) : incidence hebdomadaire
#   des syndromes grippaux estimée par les médecins généralistes depuis 1984.
#   https://www.data.gouv.fr/datasets/estimation-dincidence-des-syndromes-grippaux
#   Conditions de réutilisation : citer « Réseau Sentinelles, Inserm,
#   Sorbonne Université » et vérifier la licence sur la page du jeu.
# =============================================================================

dossier <- file.path("donnees", "ouvertes")
dir.create(dossier, showWarnings = FALSE, recursive = TRUE)

# Liste des ressources d'un jeu de données data.gouv.fr (API publique)
ressources_data_gouv <- function(identifiant) {
  url <- paste0("https://www.data.gouv.fr/api/1/datasets/", identifiant, "/")
  meta <- jsonlite::fromJSON(url)
  data.frame(titre = meta$resources$title, format = meta$resources$format,
             url = meta$resources$url, maj = meta$resources$last_modified)
}

telecharger <- function(url, fichier) {
  destination <- file.path(dossier, fichier)
  utils::download.file(url, destination, mode = "wb", quiet = TRUE)
  cat(sprintf("%s\t%s\t%s\n", fichier, url, format(Sys.time(), "%Y-%m-%d %H:%M")),
      file = file.path(dossier, "SOURCES.tsv"), append = TRUE)
  message("Téléchargé : ", destination)
  invisible(destination)
}

# 1. Sentinelles : syndromes grippaux ----------------------------------------
res <- ressources_data_gouv("estimation-dincidence-des-syndromes-grippaux")
print(res[, c("titre", "format")])
# On retient la première ressource CSV (incidence nationale ; vérifiez le titre affiché)
csv <- res[tolower(res$format) == "csv", ][1, ]
telecharger(csv$url, "sentinelles_syndromes_grippaux.csv")

message("\nLisez le fichier avec, par exemple :\n",
        '  readr::read_csv("donnees/ouvertes/sentinelles_syndromes_grippaux.csv", skip = 1)\n',
        "(la première ligne des fichiers Sentinelles est un titre ; vérifiez avec readLines(n = 3)).")
