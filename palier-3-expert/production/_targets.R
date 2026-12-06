# Pipeline reproductible : tar_make() depuis palier-3-expert/production/
library(targets)
library(tarchetypes)
tar_option_set(packages = c("ggplot2", "mgcv", "logger"))
tar_source("R")

list(
  tar_target(fichier, "../../donnees/surveillance_grippe.csv", format = "file"),
  tar_target(brut, lire_surveillance(fichier)),
  tar_target(donnees, controler_qualite(brut)),
  tar_target(modele, ajuster_modele(donnees)),
  tar_target(indicateurs, indicateurs_regions(donnees)),
  tar_target(figure, tracer_regions(donnees, modele)),
  tar_target(fichier_figure, {
    ggplot2::ggsave("sorties/regions.png", figure, width = 10, height = 6)
    "sorties/regions.png"
  }, format = "file"),
  tar_quarto(bulletin, "bulletin.qmd")
)
