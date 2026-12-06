# =============================================================================
# Fichiers d'exemple aux formats rencontrés en santé publique (palier 1)
# -----------------------------------------------------------------------------
# Données SIMULÉES, mais présentées comme les fichiers réellement reçus :
# export Excel avec lignes d'en-tête, CSV « à la française » en Latin-1,
# fichiers Stata, SPSS et SAS avec étiquettes.
# Usage : Rscript donnees/formats/generer_formats.R
# Dépendances : writexl, haven
# =============================================================================
set.seed(84)
dossier <- if (dir.exists("donnees/formats")) "donnees/formats" else "."

# 1. Export Excel : passages aux urgences pour bronchiolite -------------------
#    Deux onglets, trois lignes de titre avant les données (comme un export SI)
semaines <- seq(as.Date("2024-09-30"), by = "week", length.out = 30)
depts <- c("Dept-A", "Dept-B", "Dept-C")
urg <- expand.grid(semaine = semaines, departement = depts, stringsAsFactors = FALSE)
k <- as.numeric(urg$semaine - min(semaines)) / 7
urg$passages_bronchiolite <- rpois(nrow(urg), 20 + 160 * exp(-((k - 10)^2) / 18))
urg$passages_total <- rpois(nrow(urg), 2600)
urg$hospitalisations <- rbinom(nrow(urg), urg$passages_bronchiolite, 0.32)
entete <- data.frame(x = c("Surveillance syndromique des urgences (données simulées)",
                           "Passages aux urgences des moins de 2 ans",
                           paste("Extraction du", format(max(semaines) + 7, "%d/%m/%Y"))))
# writexl n'écrit pas de lignes au-dessus du tableau : on construit l'onglet
# à la main sous forme de data frame de texte.
bloc <- rbind(
  setNames(data.frame(matrix("", 3, 5)), names(urg)),
  setNames(as.data.frame(t(names(urg))), names(urg)),
  data.frame(lapply(transform(urg, semaine = format(semaine, "%d/%m/%Y")), as.character))
)
bloc[1:3, 1] <- entete$x
writexl::write_xlsx(
  list(
    Donnees = bloc,
    Notes = data.frame(Note = c("Les données de la dernière semaine sont provisoires.",
                                "Source : données simulées pour la formation R."))
  ),
  file.path(dossier, "passages_urgences.xlsx"), col_names = FALSE
)

# 2. CSV « à la française » : point-virgule, virgule décimale, Latin-1 -------
ind <- data.frame(
  `Département` = c("Dept-A", "Dept-B", "Dept-C", "Dept-D", "Dept-E"),
  `Population (2024)` = c(1123456, 845120, 532987, 289654, 1567890),
  `Taux de vaccination grippe 65+ (%)` = c(54.3, 51.8, NA, 49.2, 56.7),
  `Médecins généralistes pour 100 000 hab.` = c(81.2, 74.5, 68.9, 59.3, 88.1),
  `Date de mise à jour` = c("15/01/2025", "15/01/2025", "n.d.", "15/01/2025", "15/01/2025"),
  check.names = FALSE
)
con <- file(file.path(dossier, "indicateurs_departements.csv"), encoding = "latin1")
utils::write.table(ind, con, sep = ";", dec = ",", row.names = FALSE, na = "", quote = TRUE)

# 3. Enquête avec étiquettes : Stata, SPSS, SAS -------------------------------
n <- 150
enq <- data.frame(
  id = 1:n,
  age = round(runif(n, 18, 85)),
  sexe = sample(1:2, n, replace = TRUE),
  etat_sante = sample(c(1:5, 9), n, replace = TRUE, prob = c(.15, .35, .3, .12, .05, .03)),
  renoncement_soins = sample(0:1, n, replace = TRUE, prob = c(.8, .2))
)
enq$sexe <- haven::labelled(enq$sexe, c(Homme = 1, Femme = 2), label = "Sexe")
enq$etat_sante <- haven::labelled(
  enq$etat_sante,
  c(`Très bon` = 1, Bon = 2, `Assez bon` = 3, Mauvais = 4, `Très mauvais` = 5, `Ne sait pas` = 9),
  label = "État de santé perçu")
enq$renoncement_soins <- haven::labelled(enq$renoncement_soins, c(Non = 0, Oui = 1),
                                         label = "Renoncement à des soins (12 derniers mois)")
attr(enq$age, "label") <- "Âge (années)"
haven::write_dta(enq, file.path(dossier, "enquete_sante.dta"))
haven::write_sav(enq, file.path(dossier, "enquete_sante.sav"))
haven::write_xpt(haven::zap_labels(enq), file.path(dossier, "enquete_sante.xpt"), version = 8)

message("Fichiers d'exemple écrits dans ", normalizePath(dossier))
