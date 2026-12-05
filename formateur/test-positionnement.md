# Test de positionnement

À envoyer 3 semaines avant la formation. 20 questions, 15 minutes, sans ordinateur.
Chaque bonne réponse vaut 1 point. Les réponses et la grille d'orientation sont en fin de document.

## Partie A — Bases (questions 1 à 7)

1. Que renvoie `x <- c(3, 7, 1); x[2]` ? a) 3 b) 7 c) 1 d) une erreur
2. Quel opérateur teste l'égalité ? a) `=` b) `<-` c) `==` d) `===`
3. Que renvoie `mean(c(2, NA, 4))` ? a) 3 b) NA c) 2 d) une erreur
4. Quelle fonction importe un fichier CSV ? a) `open_csv()` b) `read_csv()` c) `load()` d) `source()`
5. Dans un data frame `df`, comment obtenir la colonne `age` ? a) `df.age` b) `df[age]` c) `df$age` d) `age(df)`
6. Que fait `library(dplyr)` ? a) installe dplyr b) charge dplyr pour la session c) met à jour dplyr d) affiche l'aide
7. Une p-value de 0,02 signifie : a) 2 % de chances que H0 soit vraie b) un effet de 2 % c) si H0 était vraie, un résultat au moins aussi extrême aurait 2 % de chances d'être observé d) 98 % de chances que l'effet soit réel

## Partie B — Intermédiaire (questions 8 à 14)

8. Que fait `df |> group_by(region) |> summarise(n = n())` ? a) trie par région b) compte les lignes par région c) supprime les doublons d) ajoute une colonne n
9. Quelle fonction transforme des colonnes `pas_m0`, `pas_m3` en une colonne `mois` et une colonne `pas` ? a) `pivot_wider()` b) `pivot_longer()` c) `separate()` d) `unnest()`
10. Dans `glm(y ~ x, family = binomial)`, `exp(coef)` donne : a) des risques relatifs b) des odds ratios c) des probabilités d) des différences de moyennes
11. Dans `Surv(temps, statut)`, un patient perdu de vue a `statut` égal à : a) 1 b) 0 c) NA d) -1
12. Pour comparer des taux entre régions de structures d'âge différentes, on : a) compare les taux bruts b) standardise sur l'âge c) prend la médiane d) fait un test t
13. Que renvoie `purrr::map_dbl(1:3, \(x) x + 1)` ? a) une liste b) `c(2, 3, 4)` c) un data frame d) une erreur
14. Dans un document Quarto, quelle option cache le code mais affiche le résultat ? a) `eval: false` b) `include: false` c) `echo: false` d) `output: false`

## Partie C — Avancé (questions 15 à 20)

15. Dans une fonction, comment transmettre un nom de colonne non quoté à `group_by()` ? a) `group_by(col)` b) `group_by({{ col }})` c) `group_by("col")` d) `group_by(get(col))`
16. Quel fichier d'un package liste les fonctions exportées ? a) DESCRIPTION b) NAMESPACE c) README d) LICENSE
17. Un modèle de Poisson a un paramètre de dispersion de 6. On utilise plutôt : a) une régression linéaire b) un modèle binomial négatif c) un test du χ² d) rien de plus
18. `(1 | centre)` dans `lmer()` signifie : a) effet fixe du centre b) ordonnée à l'origine aléatoire par centre c) interaction avec le centre d) pondération par centre
19. Pourquoi `v <- c(v, x)` dans une boucle est-il lent ? a) `c()` est mal codée b) le vecteur est recopié à chaque tour c) R limite les boucles d) il ne l'est pas
20. Dans Shiny, `reactive()` sert à : a) afficher un graphique b) calculer une valeur mise en cache, recalculée quand ses entrées changent c) écrire dans un fichier d) créer un bouton

---

## Réponses

1 b · 2 c · 3 b · 4 b · 5 c · 6 b · 7 c · 8 b · 9 b · 10 b · 11 b · 12 b · 13 b · 14 c · 15 b · 16 b · 17 b · 18 b · 19 b · 20 b

## Grille d'orientation

| Résultat | Palier conseillé |
|---|---|
| Partie A < 5/7 | **Palier 1 — Initiation** |
| Partie A ≥ 5/7 et partie B < 5/7 | **Palier 2 — Intermédiaire** (le palier 1 reste utile si l'usage de R est très ancien) |
| Parties A et B ≥ 5/7 et partie C < 4/6 | **Palier 3 — Expert** possible ; le palier 2 est conseillé si les modèles de survie ou Quarto ne sont pas maîtrisés |
| Partie C ≥ 4/6 | **Palier 3 — Expert** |

Une question complémentaire ouverte aide à affiner : « Décrivez en trois lignes la dernière analyse que vous avez faite avec R ».
