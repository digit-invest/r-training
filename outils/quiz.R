# Fonctions pour des quiz interactifs dans un document Quarto HTML.
# Sans dépendance : génèrent du HTML corrigé dans le navigateur par
# outils/quiz.js (à inclure avec include-after-body).
#
#   qcm(c("faux", bonne = "juste", "faux"))   # la bonne réponse est nommée « bonne »
#   reponse_libre(c("2", "deux"))             # réponses acceptées

echapper <- function(x) {
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  x <- gsub(">", "&gt;", x, fixed = TRUE)
  gsub("\"", "&quot;", x, fixed = TRUE)
}

qcm <- function(choix) {
  noms <- names(choix)
  if (is.null(noms) || sum(noms == "bonne") != 1) {
    stop("Exactement une réponse doit être nommée `bonne`.")
  }
  options <- paste0("<option value=\"", ifelse(noms == "bonne", "1", "0"), "\">",
                    echapper(choix), "</option>", collapse = "")
  paste0("<select class=\"quiz-qcm\"><option value=\"\">Choisir…</option>", options,
         "</select>")
}

reponse_libre <- function(reponses, largeur = 12) {
  attendu <- paste0("[", paste0("\"", echapper(tolower(reponses)), "\"", collapse = ","), "]")
  paste0("<input type=\"text\" class=\"quiz-libre\" size=\"", largeur,
         "\" data-reponses='", attendu, "'>")
}
