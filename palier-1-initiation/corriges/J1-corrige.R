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
