# Rendre les flyers de la formation (flyers/*.html) en PDF A4 et en PNG.
#
#   Rscript outils/rendre_flyers.R
#
# Nécessite Google Chrome ou Chromium, et les packages pagedown et pdftools.
# Les fichiers produits vont dans flyers/export/.

stopifnot(requireNamespace("pagedown", quietly = TRUE),
          requireNamespace("pdftools", quietly = TRUE))

dossier <- "flyers"
sortie  <- file.path(dossier, "export")
dir.create(sortie, showWarnings = FALSE)

flyers <- list.files(dossier, pattern = "^flyer-.*\\.html$", full.names = TRUE)

for (f in flyers) {
  nom <- tools::file_path_sans_ext(basename(f))
  pdf <- file.path(sortie, paste0(nom, ".pdf"))
  pagedown::chrome_print(f, output = pdf,
                         options = list(preferCSSPageSize = TRUE, printBackground = TRUE))
  # PNG à 192 ppp (1588 × 2246 pixels), pour le web et les réseaux sociaux
  pdftools::pdf_convert(pdf, format = "png", dpi = 192, pages = 1,
                        filenames = file.path(sortie, paste0(nom, ".png")))
  message("OK : ", nom)
}
