# Récapitulatif de tous les scripts de la formation, par jour.
#
# Usage (depuis la racine du dépôt) :
#   Rscript outils/recapituler_scripts.R             # régénère scripts/
#   Rscript outils/recapituler_scripts.R --verifier  # échoue si scripts/ n'est pas à jour
#
# Pour chaque palier, le script produit dans scripts/<palier>/ :
#   - un fichier par jour (J1.R, J2.R, J2bis.R…) qui réunit, dans l'ordre :
#       1. le code du cours du jour, découpé par diapositive ;
#       2. le corrigé des exercices du jour (corriges/Jn-*.R ou .qmd) ;
#   - un fichier par activité de synthèse (projet, fil rouge, mise en production) ;
#   - un fichier <palier>-complet.R qui enchaîne tous les jours.
# et un index scripts/README.md.
#
# Tout est déduit des noms de fichiers : un nouveau cours « J9-xxx.qmd » ou un
# corrigé « J9-corrige.R » est pris en compte sans modifier ce script.
# N'utilise que R de base.

# Les sources sont en UTF-8 : se placer dans une locale UTF-8 si besoin
# (cas de certains serveurs en locale « C » ; Windows avec R >= 4.2 l'est déjà).
if (!l10n_info()[["UTF-8"]]) {
  for (loc in c("C.UTF-8", "en_US.UTF-8", "fr_FR.UTF-8")) if (nzchar(Sys.setlocale("LC_CTYPE", loc))) break
}

args <- commandArgs(trailingOnly = TRUE)
mode_verifier <- "--verifier" %in% args
sortie <- "scripts"

if (!file.exists("r-training.Rproj")) stop("À lancer depuis la racine du dépôt.")

lire <- function(f) readLines(f, warn = FALSE, encoding = "UTF-8")

# -- Lecture des sources --------------------------------------------------------

en_tete_yaml <- function(lignes) {
  d <- which(lignes == "---")
  if (length(d) >= 2 && d[1] == 1) lignes[(d[1] + 1):(d[2] - 1)] else character()
}

valeur_yaml <- function(lignes, cle) {
  l <- grep(paste0("^", cle, ":"), en_tete_yaml(lignes), value = TRUE)[1]
  if (is.na(l)) return(NA_character_)
  v <- trimws(sub(paste0("^", cle, ":"), "", l))
  gsub('^"|"$', "", v)
}

# Découpe un .qmd en morceaux : titres de diapositive (## / #) et blocs de code R.
# Gère les clôtures de longueur variable (```` englobant ```{r}).
morceaux_qmd <- function(lignes) {
  yaml <- en_tete_yaml(lignes)
  if (length(yaml)) lignes <- lignes[-seq_len(length(yaml) + 2)]
  res <- list()
  i <- 1
  n <- length(lignes)
  while (i <= n) {
    l <- lignes[i]
    ouverture <- regmatches(l, regexec("^(`{3,})\\s*(.*)$", l))[[1]]
    if (length(ouverture)) {
      cloture <- ouverture[2]
      info <- ouverture[3]
      j <- i + 1
      while (j <= n && !grepl(paste0("^", cloture, "`*\\s*$"), lignes[j])) j <- j + 1
      code <- if (j > i + 1) lignes[(i + 1):(j - 1)] else character()
      if (grepl("^\\{r[ ,}]", info)) {
        options <- grep("^#\\|", code, value = TRUE)
        code <- code[!grepl("^#\\|", code)]
        etat <- if (any(grepl("eval:\\s*false", options))) "non_execute"
                else if (any(grepl("error:\\s*true", options))) "erreur"
                else "execute"
        res[[length(res) + 1]] <- list(type = "code", code = code, etat = etat)
      } else if (identical(trimws(info), "r")) {
        res[[length(res) + 1]] <- list(type = "code", code = code, etat = "affiche")
      }
      i <- j + 1
      next
    }
    if (grepl("^#{1,2} ", l)) {
      titre <- trimws(sub("\\{[^}]*\\}\\s*$", "", sub("^#+ ", "", l)))
      res[[length(res) + 1]] <- list(type = "titre", titre = titre, niveau = nchar(sub(" .*", "", l)))
    }
    i <- i + 1
  }
  res
}

# -- Mise en forme --------------------------------------------------------------

largeur <- 78
filet <- function(car = "=") paste0("# ", strrep(car, largeur - 2))
section <- function(texte, car = "-") {
  debut <- paste0("# ", texte, " ")
  paste0(debut, strrep(car, max(4, largeur - nchar(debut))))
}
commenter <- function(code) ifelse(nzchar(code), paste0("# ", code), "#")

notes <- c(
  non_execute = "(non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)",
  erreur      = "(produit volontairement une erreur : décommenter pour la voir)",
  affiche     = "(extrait de code présenté sur la diapositive, non exécuté)"
)

code_du_qmd <- function(fichier, prefixe_titre = "Diapositive") {
  m <- morceaux_qmd(lire(fichier))
  out <- character()
  titre_en_attente <- NULL
  for (x in m) {
    if (x$type == "titre") {
      titre_en_attente <- if (x$niveau == 1) paste("Partie :", x$titre) else paste0(prefixe_titre, " : ", x$titre)
      next
    }
    if (!length(x$code) || all(!nzchar(trimws(x$code)))) next
    if (!is.null(titre_en_attente)) {
      out <- c(out, "", section(titre_en_attente))
      titre_en_attente <- NULL
    } else {
      out <- c(out, "")
    }
    if (x$etat == "execute") {
      out <- c(out, x$code)
    } else {
      out <- c(out, paste("#", notes[[x$etat]]), commenter(x$code))
    }
  }
  out
}

code_du_fichier <- function(fichier) {
  if (grepl("\\.qmd$", fichier)) code_du_qmd(fichier, prefixe_titre = "Section") else lire(fichier)
}

# Retire les lignes vides en tête et en fin
nettoyer <- function(x) {
  plein <- which(nzchar(trimws(x)))
  if (!length(plein)) return(character())
  x[min(plein):max(plein)]
}

en_tete_fichier <- function(titre, sources, note = NULL) {
  c(filet(),
    paste("#", titre),
    "#",
    "# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.",
    "# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer",
    "#   Rscript outils/recapituler_scripts.R",
    "#",
    "# Sources :",
    paste0("#   ", sources),
    note,
    "#",
    "# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).",
    filet(),
    "")
}

bloc_partie <- function(titre) c("", "", filet(), paste("#", titre), filet())

# -- Construction ---------------------------------------------------------------

noms_paliers <- c(
  "palier-1-initiation"    = "Palier 1 · Initiation",
  "palier-2-intermediaire" = "Palier 2 · Intermédiaire",
  "palier-3-expert"        = "Palier 3 · Expert"
)

# Activités de synthèse : dossier -> titre. Les fichiers .R et .qmd qu'ils
# contiennent (récursivement) sont réunis, tests compris.
activites <- c(
  "projet"    = "Projet de synthèse",
  "fil-rouge" = "Fil rouge",
  "production" = "Exemple de mise en production"
)

ordre_jour <- function(cle) {
  num <- as.numeric(sub("^J([0-9]+).*", "\\1", cle))
  num + ifelse(grepl("bis$", cle), 0.5, 0)
}

fichiers <- list()   # chemin relatif -> lignes
index <- data.frame()

for (palier in names(noms_paliers)) {
  nom_palier <- noms_paliers[[palier]]
  cours <- sort(Sys.glob(file.path(palier, "cours", "J*.qmd")), method = "radix")
  corriges <- Sys.glob(file.path(palier, "corriges", "J*"))
  corriges <- corriges[grepl("\\.(R|qmd)$", corriges)]
  cle_de <- function(f) sub("^(J[0-9]+(bis)?)-.*$", "\\1", basename(f))
  cles <- unique(c(cle_de(cours), cle_de(corriges)))
  cles <- cles[order(ordre_jour(cles))]

  complet <- character()
  for (cle in cles) {
    c_cours <- cours[cle_de(cours) == cle]
    c_corr <- sort(corriges[cle_de(corriges) == cle], method = "radix")
    titre_jour <- if (length(c_cours)) valeur_yaml(lire(c_cours[1]), "title") else cle
    titre <- paste0(nom_palier, " — ", titre_jour)

    corps <- character()
    if (length(c_cours)) {
      corps <- c(corps, bloc_partie(paste0("1. Cours — ", basename(c_cours[1]))))
      for (f in c_cours) corps <- c(corps, code_du_qmd(f))
    }
    for (k in seq_along(c_corr)) {
      corps <- c(corps, bloc_partie(paste0(if (length(c_cours)) "2" else "1",
                                           ". Corrigé des exercices — ", basename(c_corr[k]))),
                 "", nettoyer(code_du_fichier(c_corr[k])))
    }
    lignes <- c(en_tete_fichier(titre, c(c_cours, c_corr)), nettoyer(corps), "")
    chemin <- file.path(palier, paste0(cle, ".R"))
    fichiers[[chemin]] <- lignes
    complet <- c(complet, "", "", filet("#"), paste("#", titre), filet("#"), nettoyer(corps))
    index <- rbind(index, data.frame(palier = nom_palier, quoi = titre_jour, fichier = chemin,
                                     sources = paste0("`", c(c_cours, c_corr), "`", collapse = ", ")))
  }

  for (dossier in names(activites)) {
    rep <- file.path(palier, dossier)
    if (!dir.exists(rep)) next
    srcs <- list.files(rep, pattern = "\\.(R|qmd)$", recursive = TRUE, full.names = TRUE)
    srcs <- sort(srcs[!grepl("/(_targets|renv)/", srcs)], method = "radix")
    if (!length(srcs)) next
    titre <- paste0(nom_palier, " — ", activites[[dossier]])
    corps <- character()
    for (f in srcs) corps <- c(corps, bloc_partie(paste("Fichier", f)), "", nettoyer(code_du_fichier(f)))
    chemin <- file.path(palier, paste0(dossier, ".R"))
    fichiers[[chemin]] <- c(en_tete_fichier(
      titre, srcs,
      note = c("#", "# Ces fichiers sont faits pour être utilisés séparément, à leur place dans le",
               "# dépôt : ce récapitulatif sert à les lire d'un bloc, pas à être exécuté tel quel.")),
      nettoyer(corps), "")
    index <- rbind(index, data.frame(palier = nom_palier, quoi = activites[[dossier]], fichier = chemin,
                                     sources = paste0("`", rep, "/`")))
  }

  chemin <- file.path(palier, paste0(palier, "-complet.R"))
  fichiers[[chemin]] <- c(en_tete_fichier(paste0(nom_palier, " — tous les jours"),
                                          paste0(palier, "/cours/ et ", palier, "/corriges/")),
                          nettoyer(complet), "")
  index <- rbind(index, data.frame(palier = nom_palier, quoi = "Tous les jours du palier", fichier = chemin,
                                   sources = paste0("`", palier, "/cours/`, `", palier, "/corriges/`")))
}

# -- Index ----------------------------------------------------------------------

lignes_index <- c(
  "# Récapitulatif des scripts de la formation",
  "",
  "Un fichier R par jour, qui réunit le code du cours (découpé par diapositive) puis le corrigé des exercices du jour.",
  "Les activités de synthèse (projet, fil rouge, mise en production) ont chacune leur fichier, et un fichier par palier enchaîne tous les jours.",
  "",
  "Ces fichiers sont **générés automatiquement** à partir des cours et des corrigés : ne pas les modifier à la main.",
  "Après toute modification d'un cours ou d'un corrigé, relancer depuis la racine du dépôt :",
  "",
  "```sh",
  "Rscript outils/recapituler_scripts.R",
  "```",
  "",
  "La vérification automatique (workflow *Vérifier le code de la formation*) signale un récapitulatif qui n'est plus à jour, et le site publie toujours une version régénérée.",
  "Chaque fichier s'exécute depuis la racine du projet (ouvrir `r-training.Rproj`). Les blocs que le cours n'exécute pas (installation, exemples à adapter, erreurs volontaires) sont mis en commentaire.",
  ""
)
for (p in unique(index$palier)) {
  sous <- index[index$palier == p, ]
  lignes_index <- c(lignes_index, paste("##", p), "",
                    "| Jour ou activité | Fichier | Sources |", "|---|---|---|",
                    sprintf("| %s | [`%s`](%s) | %s |", sous$quoi, basename(sous$fichier),
                            sous$fichier, sous$sources),
                    "")
}
fichiers[["README.md"]] <- lignes_index

# -- Écriture ou vérification ---------------------------------------------------

attendus <- file.path(sortie, names(fichiers))
existants <- list.files(sortie, recursive = TRUE, full.names = TRUE)

if (mode_verifier) {
  differents <- character()
  for (k in seq_along(fichiers)) {
    f <- attendus[k]
    if (!file.exists(f) || !identical(lire(f), fichiers[[k]])) differents <- c(differents, f)
  }
  en_trop <- setdiff(existants, attendus)
  if (length(differents) || length(en_trop)) {
    message("Les récapitulatifs de scripts ne sont pas à jour :")
    if (length(differents)) message("  à régénérer : ", paste(differents, collapse = ", "))
    if (length(en_trop)) message("  en trop : ", paste(en_trop, collapse = ", "))
    message("Lancer : Rscript outils/recapituler_scripts.R, puis valider le dossier scripts/.")
    quit(status = 1)
  }
  message("Récapitulatifs de scripts à jour (", length(fichiers), " fichiers).")
} else {
  unlink(setdiff(existants, attendus))
  for (k in seq_along(fichiers)) {
    dir.create(dirname(attendus[k]), recursive = TRUE, showWarnings = FALSE)
    # écriture octet par octet : fichiers en UTF-8 quelle que soit la locale
    con <- file(attendus[k], open = "wb")
    writeLines(enc2utf8(fichiers[[k]]), con, useBytes = TRUE)
    close(con)
  }
  message(length(fichiers), " fichiers écrits dans ", sortie, "/")
}
