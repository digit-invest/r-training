# ============================================================================
# Palier 3 · Expert — Exemple de mise en production
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-3-expert/production/R/pipeline.R
#   palier-3-expert/production/_targets.R
#   palier-3-expert/production/api/plumber.R
#   palier-3-expert/production/bulletin.qmd
#
# Ces fichiers sont faits pour être utilisés séparément, à leur place dans le
# dépôt : ce récapitulatif sert à les lire d'un bloc, pas à être exécuté tel quel.
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

# ============================================================================
# Fichier palier-3-expert/production/R/pipeline.R
# ============================================================================

# Fonctions du pipeline de production (surveillance des syndromes grippaux)
# Chaque fonction est pure : elle prend des données et renvoie un résultat.

lire_surveillance <- function(fichier) {
  d <- utils::read.csv(fichier)
  stopifnot(all(c("saison", "semaine", "region", "cas", "population") %in% names(d)))
  d$incidence <- d$cas / d$population * 1e5
  d$rang <- ifelse(d$semaine >= 40, d$semaine - 39, d$semaine + 13)
  d[order(d$region, d$saison, d$rang), ]
}

controler_qualite <- function(d) {
  problemes <- c(
    if (anyNA(d$cas)) "comptages manquants",
    if (any(d$cas < 0)) "comptages négatifs",
    if (anyDuplicated(d[, c("region", "saison", "semaine")])) "semaines en double"
  )
  if (length(problemes)) stop("Contrôle qualité : ", paste(problemes, collapse = ", "))
  logger::log_info("Contrôle qualité réussi : {nrow(d)} lignes")
  d
}

ajuster_modele <- function(d) {
  mgcv::gam(cas ~ region + saison + s(rang, by = factor(region), k = 12) +
              offset(log(population)), family = mgcv::nb(), data = d, method = "REML")
}

derniere_semaine <- function(d) {
  s <- max(d$saison)
  x <- d[d$saison == s, ]
  list(saison = s, semaine = x$semaine[which.max(x$rang)])
}

indicateurs_regions <- function(d, seuil = 180) {
  ds <- derniere_semaine(d)
  x <- d[d$saison == ds$saison & d$semaine == ds$semaine, ]
  x$statut <- ifelse(x$incidence > seuil, "épidémique", "sous le seuil")
  x[, c("region", "saison", "semaine", "cas", "incidence", "statut")]
}

tracer_regions <- function(d, modele, seuil = 180) {
  d$ajuste <- stats::fitted(modele) / d$population * 1e5
  ggplot2::ggplot(d[d$saison == max(d$saison), ], ggplot2::aes(rang)) +
    ggplot2::geom_point(ggplot2::aes(y = incidence), alpha = 0.5) +
    ggplot2::geom_line(ggplot2::aes(y = ajuste), colour = "firebrick") +
    ggplot2::geom_hline(yintercept = seuil, linetype = "dashed") +
    ggplot2::facet_wrap(~ region) +
    ggplot2::labs(x = "Semaine de la saison", y = "Incidence pour 100 000") +
    ggplot2::theme_minimal()
}


# ============================================================================
# Fichier palier-3-expert/production/_targets.R
# ============================================================================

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


# ============================================================================
# Fichier palier-3-expert/production/api/plumber.R
# ============================================================================

# API REST des indicateurs épidémiologiques
# (plumber exécute ce fichier depuis son dossier : chemins relatifs à api/)
# Lancer : plumber::pr_run(plumber::pr("api/plumber.R"), port = 8000)
# Documentation interactive : http://localhost:8000/__docs__/

source(file.path("..", "..", "projet", "package-episurv", "R", "taux.R"))
source(file.path("..", "..", "projet", "package-episurv", "R", "risque.R"))
source(file.path("..", "..", "projet", "package-episurv", "R", "seuil.R"))

#* @apiTitle Indicateurs de surveillance épidémiologique
#* @apiDescription Démonstration pédagogique : fonctions du package episurv exposées en API.

#* Vérifier que l'API répond
#* @get /sante
function() list(statut = "ok", heure = format(Sys.time(), "%Y-%m-%dT%H:%M:%S"))

#* Taux d'incidence et IC exact de Poisson
#* @param cas:int Nombre de cas
#* @param pt:dbl Population ou personnes-temps
#* @param pour:dbl Multiplicateur (100000 par défaut)
#* @get /taux
function(cas, pt, pour = 1e5, res) {
  r <- tryCatch(taux_incidence(as.numeric(cas), as.numeric(pt), as.numeric(pour)),
                error = function(e) { res$status <- 400; list(erreur = conditionMessage(e)) })
  r
}

#* Risque relatif à partir d'un tableau 2 x 2
#* @param a:int Exposés malades
#* @param b:int Exposés non malades
#* @param c:int Non exposés malades
#* @param d:int Non exposés non malades
#* @get /risque-relatif
function(a, b, c, d) {
  risque_relatif(as.numeric(a), as.numeric(b), as.numeric(c), as.numeric(d))
}


# ============================================================================
# Fichier palier-3-expert/production/bulletin.qmd
# ============================================================================

library(targets)
ind <- tar_read(indicateurs)

knitr::kable(ind[, c("region", "cas", "incidence", "statut")], digits = 0,
             col.names = c("Région", "Cas", "Incidence /100 000", "Statut"))

