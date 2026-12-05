# =============================================================================
# Fond de carte des 5 régions fictives (palier 2, cartographie)
# -----------------------------------------------------------------------------
# Territoire imaginaire de 400 x 400 km découpé en 5 régions, en projection
# Lambert-93 (EPSG:2154) pour se comporter comme une carte française.
# Usage : Rscript donnees/generer_carte.R   (nécessite le package sf)
# =============================================================================
library(sf)

x0 <- 600000; y0 <- 6600000          # coin sud-ouest, en mètres
km <- 1000
rect <- function(xmin, ymin, xmax, ymax) {
  st_polygon(list(rbind(c(xmin, ymin), c(xmax, ymin), c(xmax, ymax),
                        c(xmin, ymax), c(xmin, ymin)) * km +
                    matrix(c(x0, y0), 5, 2, byrow = TRUE)))
}
centre <- rect(130, 130, 270, 270)
geoms <- list(
  Nord   = st_difference(rect(0, 270, 400, 400), centre),
  Sud    = st_difference(rect(0, 0, 400, 130), centre),
  Ouest  = rect(0, 130, 130, 270),
  Est    = rect(270, 130, 400, 270),
  Centre = centre
)
regions_sf <- st_sf(region = names(geoms), geometry = st_sfc(geoms, crs = 2154))
regions_sf$superficie_km2 <- round(as.numeric(st_area(regions_sf)) / 1e6)

dossier <- if (dir.exists("donnees")) "donnees" else "."
fichier <- file.path(dossier, "regions.gpkg")
if (file.exists(fichier)) file.remove(fichier)
st_write(regions_sf, fichier, quiet = TRUE)
message("Fond de carte écrit : ", normalizePath(fichier))
