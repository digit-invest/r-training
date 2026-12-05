# Quiz — Palier 2 : Intermédiaire

20 questions. Seuil de réussite : 14/20. Cliquez sur « Réponse » pour la correction.

---

**1. Un tableau a les colonnes `id`, `pas_m0`, `pas_m3`, `pas_m6`. Quelle fonction le met au format long ?**
a) `pivot_wider()` b) `pivot_longer()` c) `gather_wide()` d) `spread()`

<details><summary>Réponse</summary>b) <code>pivot_longer()</code>.</details>

**2. Quelle jointure sert à trouver les lignes de `x` sans correspondance dans `y` ?**
a) `left_join()` b) `semi_join()` c) `anti_join()` d) `full_join()`

<details><summary>Réponse</summary>c) <code>anti_join()</code>, très utile pour le contrôle qualité.</details>

**3. Après un `left_join()`, la table a plus de lignes qu'avant. Pourquoi ?**
a) c'est normal b) la clé est dupliquée dans la table de droite c) il y a des NA d) la jointure a échoué

<details><summary>Réponse</summary>b) Chaque doublon de clé dans <code>y</code> duplique la ligne de <code>x</code>.</details>

**4. Que renvoie `str_detect(c("Diarrhee", "fievre"), "diarrhee")` ?**
a) `TRUE TRUE` b) `TRUE FALSE` c) `FALSE FALSE` d) une erreur

<details><summary>Réponse</summary>c) La recherche est sensible à la casse. Utilisez <code>str_to_lower()</code> d'abord ou <code>regex("diarrhee", ignore_case = TRUE)</code>.</details>

**5. Quelle fonction lit la date « 14/06/2025 » ?**
a) `ymd()` b) `mdy()` c) `dmy()` d) `as.Date()` sans argument

<details><summary>Réponse</summary>c) <code>dmy()</code> (jour, mois, année).</details>

**6. Que renvoie une fonction R s'il n'y a pas de `return()` ?**
a) `NULL` b) la valeur de la dernière expression évaluée c) une erreur d) `TRUE`

<details><summary>Réponse</summary>b)</details>

**7. Pourquoi `if (x > 5)` échoue-t-il quand `x` est un vecteur de longueur 3 ?**
a) `if` n'accepte qu'une seule valeur logique b) il faut des accolades c) `>` ne marche pas sur les vecteurs d) il faut `else`

<details><summary>Réponse</summary>a) Utilisez <code>ifelse()</code>, <code>if_else()</code> ou <code>case_when()</code> pour un vecteur.</details>

**8. Que renvoie `map_dbl(1:3, \(x) x * 2)` ?**
a) une liste b) `c(2, 4, 6)` c) un data frame d) une erreur

<details><summary>Réponse</summary>b) Un vecteur numérique.</details>

**9. Dans `lm(pas ~ age + sexe)`, le coefficient de `sexeH` représente :**
a) la PAS moyenne des hommes b) la différence de PAS moyenne hommes − femmes à âge égal c) la corrélation entre sexe et PAS d) l'effet de l'âge chez les hommes

<details><summary>Réponse</summary>b) F est la référence (premier niveau).</details>

**10. Comment obtenir des odds ratios avec IC à partir d'un `glm` logistique ?**
a) `coef(m)` b) `tidy(m, exponentiate = TRUE, conf.int = TRUE)` c) `summary(m)$r.squared` d) `predict(m)`

<details><summary>Réponse</summary>b)</details>

**11. Un OR de 1,08 pour l'IMC (par point). Quel est l'OR pour 5 points ?**
a) 5,40 b) 1,40 c) 1,47 d) 1,08

<details><summary>Réponse</summary>c) 1,08<sup>5</sup> ≈ 1,47.</details>

**12. Quand l'OR est-il une bonne approximation du RR ?**
a) toujours b) quand l'événement est rare c) quand l'échantillon est grand d) jamais

<details><summary>Réponse</summary>b) En pratique, quand la fréquence de l'événement est inférieure à 10 %.</details>

**13. `y ~ a * b` équivaut à :**
a) `y ~ a:b` b) `y ~ a + b + a:b` c) `y ~ a + b` d) `y ~ I(a * b)`

<details><summary>Réponse</summary>b)</details>

**14. Pourquoi standardiser des taux sur l'âge ?**
a) pour augmenter la précision b) pour comparer des populations de structures d'âge différentes c) pour corriger les données manquantes d) pour obtenir des taux plus élevés

<details><summary>Réponse</summary>b)</details>

**15. Une courbe épidémique avec un seul pic étroit suggère :**
a) une transmission interhumaine b) une source commune ponctuelle c) une épidémie saisonnière d) une erreur de saisie

<details><summary>Réponse</summary>b)</details>

**16. Dans `Surv(temps, statut)`, que vaut `statut` pour un perdu de vue ?**
a) 1 b) 0 c) NA d) -1

<details><summary>Réponse</summary>b) 0 = censuré.</details>

**17. Quel test compare deux courbes de Kaplan-Meier ?**
a) test t b) log-rank (`survdiff()`) c) χ² de Pearson sur les décès d) Wilcoxon apparié

<details><summary>Réponse</summary>b)</details>

**18. Que vérifie `cox.zph()` ?**
a) la normalité des résidus b) l'hypothèse des risques proportionnels c) la colinéarité d) le nombre d'événements

<details><summary>Réponse</summary>b)</details>

**19. Dans Quarto, quelle option exécute un bloc sans rien afficher ?**
a) `echo: false` b) `eval: false` c) `include: false` d) `output: asis`

<details><summary>Réponse</summary>c) <code>include: false</code>. <code>echo: false</code> masque le code mais montre le résultat.</details>

**20. Quelles pratiques améliorent la reproductibilité ?** *(plusieurs réponses)*
a) `setwd()` avec un chemin absolu b) `set.seed()` avant un tirage aléatoire c) modifier les données brutes dans Excel d) chemins relatifs avec `here::here()`

<details><summary>Réponse</summary>b) et d).</details>
