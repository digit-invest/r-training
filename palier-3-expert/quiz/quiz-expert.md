# Quiz — Palier 3 : Expert

20 questions. Seuil de réussite : 14/20. Cliquez sur « Réponse » pour la correction.

---

**1. Que renvoie ce code ?**
```r
x <- 1
f <- function() x
g <- function() { x <- 2; f() }
g()
```
a) 1 b) 2 c) une erreur d) NULL

<details><summary>Réponse</summary>a) 1. Portée lexicale : <code>f</code> cherche <code>x</code> dans l'environnement où elle a été définie (global).</details>

**2. À quoi sert `<<-` ?**
a) affectation globale obligatoire b) modifier une variable dans un environnement parent c) comparer deux objets d) créer une constante

<details><summary>Réponse</summary>b) Il remonte les environnements parents jusqu'à trouver la variable (sinon il la crée dans l'environnement global).</details>

**3. Pourquoi `f(stop("erreur"))` peut-il ne pas provoquer d'erreur ?**
a) les erreurs sont ignorées dans les fonctions b) les arguments sont évalués paresseusement c) `stop()` ne marche pas en argument d) c'est impossible

<details><summary>Réponse</summary>b) Un argument non utilisé n'est jamais évalué.</details>

**4. Dans une fonction, comment transmettre un nom de colonne non quoté à `dplyr::group_by()` ?**
a) `group_by(col)` b) `group_by({{ col }})` c) `group_by("col")` d) `group_by(eval(col))`

<details><summary>Réponse</summary>b) L'opérateur <code>{{ }}</code> (embrace).</details>

**5. Et si le nom de colonne est une chaîne de caractères `v` ?**
a) `.data[[v]]` b) `{{ v }}` c) `!!v` sans conversion d) `$v`

<details><summary>Réponse</summary>a) <code>.data[[v]]</code> (ou <code>all_of(v)</code> dans <code>select()</code>).</details>

**6. Comment fonctionne la répartition des méthodes S3 ?**
a) via `UseMethod()` qui appelle `generique.classe` b) via `setMethod()` c) via des champs `public` d) via `NAMESPACE` uniquement

<details><summary>Réponse</summary>a) <code>setMethod()</code> est S4, <code>public</code> est R6.</details>

**7. Quelle propriété distingue R6 de S3 ?**
a) R6 est plus rapide b) les objets R6 sont modifiés par référence c) R6 ne permet pas d'héritage d) R6 est inclus dans R de base

<details><summary>Réponse</summary>b) Sémantique de référence (objets mutables).</details>

**8. Quelle est la première étape d'une optimisation ?**
a) réécrire en C++ b) paralléliser c) mesurer et profiler d) passer à data.table

<details><summary>Réponse</summary>c)</details>

**9. Pourquoi `v <- c(v, x)` dans une boucle est-il lent ?**
a) `c()` est une fonction lente b) le vecteur est recopié à chaque itération c) R limite la taille des vecteurs d) la boucle est interprétée deux fois

<details><summary>Réponse</summary>b) Complexité quadratique. Pré-allouez avec <code>numeric(n)</code> ou vectorisez.</details>

**10. Dans data.table, que fait `DT[, x := y * 2]` ?**
a) renvoie une copie avec x b) ajoute la colonne x par référence, sans copie c) filtre les lignes d) provoque une erreur

<details><summary>Réponse</summary>b)</details>

**11. Quand le calcul parallèle est-il peu utile ?**
a) quand les tâches sont nombreuses et longues b) quand chaque tâche est très courte c) pour un bootstrap d) pour des simulations

<details><summary>Réponse</summary>b) Le coût de communication entre processus dépasse le gain.</details>

**12. Dans un package, comment utiliser `dplyr::filter()` ?**
a) `library(dplyr)` en tête du fichier b) déclarer dplyr dans `Imports` et appeler `dplyr::filter()` c) `require(dplyr)` dans la fonction d) le copier dans `R/`

<details><summary>Réponse</summary>b)</details>

**13. Quel fichier est généré par roxygen2 et ne doit pas être modifié à la main ?**
a) DESCRIPTION b) NAMESPACE c) README.md d) tests/testthat.R

<details><summary>Réponse</summary>b) <code>NAMESPACE</code> (ainsi que les fichiers <code>man/*.Rd</code>).</details>

**14. À quoi sert `renv` ?**
a) documenter un package b) figer les versions des packages d'un projet c) paralléliser d) déployer une application

<details><summary>Réponse</summary>b)</details>

**15. Le paramètre de dispersion d'un modèle de Poisson vaut 8. Que faire ?**
a) rien b) utiliser un modèle quasi-Poisson ou binomial négatif c) passer à une régression linéaire d) retirer l'offset

<details><summary>Réponse</summary>b) Sinon les erreurs types sont fortement sous-estimées.</details>

**16. À quoi sert `offset(log(population))` dans un GLM de Poisson ?**
a) à pondérer les observations b) à modéliser un taux plutôt qu'un nombre de cas c) à corriger la surdispersion d) à centrer la variable

<details><summary>Réponse</summary>b)</details>

**17. Dans `lmer(pas ~ bras * mois + (1 | centre) + (1 | id))`, `(1 | centre)` signifie :**
a) un effet fixe du centre b) une ordonnée à l'origine aléatoire par centre c) une pente aléatoire par centre d) une interaction centre × bras

<details><summary>Réponse</summary>b)</details>

**18. Quel est l'objectif de la pondération par l'inverse du score de propension ?**
a) augmenter la taille de l'échantillon b) créer une pseudo-population où l'exposition est indépendante des facteurs de confusion mesurés c) éliminer la confusion non mesurée d) corriger les données manquantes

<details><summary>Réponse</summary>b) Elle ne corrige pas la confusion non mesurée.</details>

**19. Dans Shiny, quelle est la différence entre `reactive()` et `observe()` ?**
a) aucune b) `reactive()` renvoie une valeur mise en cache ; `observe()` produit des effets de bord c) `observe()` est plus rapide d) `reactive()` ne s'utilise que dans l'UI

<details><summary>Réponse</summary>b)</details>

**20. Quelles pratiques sont adaptées aux données de santé ?** *(plusieurs réponses)*
a) mots de passe dans le script versionné b) données nominatives exclues du dépôt Git c) secrets dans des variables d'environnement d) masquer les petits effectifs dans les tableaux publiés

<details><summary>Réponse</summary>b), c) et d).</details>
