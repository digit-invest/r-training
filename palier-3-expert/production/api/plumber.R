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
