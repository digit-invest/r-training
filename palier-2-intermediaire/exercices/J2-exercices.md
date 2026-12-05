# J2 — Exercices : programmer

Écrivez vos fonctions dans un fichier `R/fonctions_epi.R`. Corrigé : [`corriges/J2-corrige.R`](../corriges/J2-corrige.R).

## Exercice 1 ★ — Premières fonctions

1. Écrivez `imc(poids, taille_cm)` qui renvoie l'IMC (la taille est donnée en cm).
2. Écrivez `celsius_vers_fahrenheit(t)`.
3. Vérifiez qu'elles fonctionnent sur des vecteurs.

## Exercice 2 ★★ — Taux avec intervalle de confiance

Écrivez `taux_ic(cas, pt, pour = 1000, niveau = 0.95)` qui renvoie un data frame avec le taux et son IC exact de Poisson (`poisson.test()`).
Ajoutez des vérifications : arguments numériques, `pt` strictement positif.

## Exercice 3 ★★ — Risque relatif

Écrivez `risque_relatif(a, b, c, d)` où `a` = exposés malades, `b` = exposés non malades, `c` = non exposés malades, `d` = non exposés non malades. Elle renvoie le RR et son IC à 95 % (méthode de Katz, voir cours J4).
Testez-la avec a = 62, b = 11, c = 31, d = 136.

## Exercice 4 ★★ — Boucles et map

1. Avec une boucle `for`, calculez le RR de chaque aliment de `epidemie_gastro.csv`.
2. Refaites-le avec `purrr::map()` et `list_rbind()` pour obtenir un data frame.

## Exercice 5 ★★★ — Une fonction qui prend un data frame

Écrivez `tableau_rr(donnees, expositions, maladie)` qui renvoie un tableau trié par RR décroissant, avec pour chaque exposition : nombre d'exposés, taux d'attaque chez les exposés et les non-exposés, RR et IC.
Gérez proprement le cas où une case vaut 0 (avertissement et RR à `NA`).
