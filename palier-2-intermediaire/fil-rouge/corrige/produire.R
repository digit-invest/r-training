# Produit les 5 bulletins régionaux de la dernière semaine disponible.
# Usage (depuis la racine du dépôt) : Rscript palier-2-intermediaire/fil-rouge/corrige/produire.R
source(here::here("palier-2-intermediaire", "fil-rouge", "corrige", "R", "fonctions.R"))
d <- preparer_grippe(here::here("donnees", "surveillance_grippe.csv"),
                     here::here("donnees", "regions.csv"))
saison <- max(d$saison)
semaine <- d$semaine[d$saison == saison][which.max(d$date[d$saison == saison])]
sortie <- here::here("bulletins")
dir.create(sortie, showWarnings = FALSE)

for (r in sort(unique(d$region))) {
  message("Bulletin ", r, " — ", saison, " semaine ", semaine)
  quarto::quarto_render(
    here::here("palier-2-intermediaire", "fil-rouge", "corrige", "bulletin.qmd"),
    output_file = paste0("bulletin_", r, "_", saison, "_S", semaine, ".html"),
    execute_params = list(region = r, saison = saison, semaine = semaine)
  )
  html <- list.files(here::here("palier-2-intermediaire", "fil-rouge", "corrige"),
                     pattern = paste0("^bulletin_", r, ".*html$"), full.names = TRUE)
  file.rename(html, file.path(sortie, basename(html)))
}
message("Bulletins écrits dans ", sortie)
