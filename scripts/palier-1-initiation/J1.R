# ============================================================================
# Palier 1 · Initiation — J1 — Premiers pas avec R
#
# Récapitulatif généré automatiquement par outils/recapituler_scripts.R.
# Ne pas modifier ce fichier : modifier les sources ci-dessous, puis relancer
#   Rscript outils/recapituler_scripts.R
#
# Sources :
#   palier-1-initiation/cours/J1-premiers-pas.qmd
#   palier-1-initiation/corriges/J1-corrige.R
#
# À exécuter depuis la racine du projet (ouvrir r-training.Rproj).
# ============================================================================

# ============================================================================
# 1. Cours — J1-premiers-pas.qmd
# ============================================================================

# Diapositive : R comme calculatrice -----------------------------------------
2 + 3
10 / 4
2^10
sqrt(144)
log(100, base = 10)

# Diapositive : Créer des objets ---------------------------------------------
poids  <- 72      # kg
taille <- 1.75    # m
imc <- poids / taille^2
imc
round(imc, 1)

# Diapositive : Les types de base --------------------------------------------
age <- 45L                 # entier (integer)
temperature <- 38.5        # numérique (double)
diagnostic <- "grippe"     # caractère (character)
hospitalise <- TRUE        # logique (logical)

class(temperature)
class(diagnostic)
is.numeric(age)

# Diapositive : Les vecteurs -------------------------------------------------
cas <- c(12, 25, 40, 31, 18)
semaines <- 1:5
cas * 2
sum(cas)
mean(cas)
length(cas)
cas[3]
cas[cas > 20]

# Diapositive : Les opérateurs -----------------------------------------------
age <- c(15, 34, 67, 72, 8)
age >= 65
age >= 18 & age < 65
c("grippe", "covid") %in% c("covid", "vrs")

# Diapositive : Les fonctions ------------------------------------------------
x <- c(3.14159, 2.71828)
round(x, digits = 2)
round(x, 2)           # arguments par position
seq(from = 0, to = 100, by = 25)
rep("témoin", times = 3)

# Diapositive : Calculer un taux d'incidence ---------------------------------
nouveaux_cas <- 342
population   <- 1250000
taux_100000  <- nouveaux_cas / population * 100000
taux_100000

# Diapositive : Obtenir de l'aide --------------------------------------------
# (non exécuté pendant le cours : exemple à adapter, décommenter pour l'utiliser)
# ?mean            # page d'aide
# help("round")
# ??"incidence"    # recherche dans toute la documentation
# example(seq)

# Diapositive : Commenter son code -------------------------------------------
# Ceci est un commentaire : R l'ignore.
# Un bon commentaire explique POURQUOI, pas CE QUE fait le code.

# Seuil OMS de l'obésité
seuil_obesite <- 30


# ============================================================================
# 2. Corrigé des exercices — J1-corrige.R
# ============================================================================

# J1 — Corrigé : premiers pas
# Palier 1 · Initiation

# Exercice 1 ------------------------------------------------------------------
17 * 23
2^16
sqrt(2025)
100 %% 7    # reste : 2
100 %/% 7   # quotient entier : 14

# Exercice 2 ------------------------------------------------------------------
poids  <- 68
taille <- 1.62
imc <- poids / taille^2
round(imc, 1)          # 25.9
surpoids <- imc >= 25
surpoids               # TRUE

# Exercice 3 ------------------------------------------------------------------
cas <- c(3, 5, 4, 9, 14, 22, 18, 11)
semaine <- 1:8
sum(cas)               # 86
mean(cas)              # 10.75
max(cas)               # 22
semaine[which.max(cas)]  # semaine 6
semaine[cas > 10]      # semaines 5, 6, 7, 8
diff(cas)

# Exercice 4 ------------------------------------------------------------------
taux <- 1296 / 540000 * 1e5
taux                   # 240 pour 100 000
epidemie <- taux > 180
epidemie               # TRUE

cas_voisins <- c(2100, 1850, 940)
pop_voisins <- c(1250000, 980000, 760000)
round(cas_voisins / pop_voisins * 1e5, 1)   # 168.0 188.8 123.7

# Exercice 5 ------------------------------------------------------------------
class(5)      # "numeric"
class(5L)     # "integer"
class("5")    # "character"
class(TRUE)   # "logical"

c(1, "a", TRUE)
# "1" "a" "TRUE" : un vecteur ne contient qu'un seul type.
# R convertit tout vers le type le plus général (logique < numérique < caractère).

as.numeric("3.5")        # 3.5
as.numeric("trois")      # NA, avec un avertissement
as.logical("TRUE")       # TRUE
sum(c(TRUE, FALSE, TRUE))  # 2 : TRUE vaut 1 et FALSE vaut 0

# Exercice 6 ------------------------------------------------------------------
ages <- c(4, 17, 25, 38, 52, 64, 71, 85, 90, 12)
sum(ages >= 65)          # 3
mean(ages >= 65)         # 0.3, soit 30 %
mean(ages[ages >= 18])   # 60.71
classes <- cut(ages, breaks = c(0, 18, 65, Inf), right = FALSE)
table(classes)
# right = FALSE : intervalles fermés à gauche, [18,65) inclut 18 mais pas 65.
# Par défaut (right = TRUE), les intervalles sont (18,65] : 18 serait exclu.

