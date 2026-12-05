# Guide du formateur — Palier 3 : Expert

**Public** : analystes et biostatisticiens à l'aise avec R. L'enjeu est de **comprendre pourquoi** R se comporte ainsi, et d'adopter les pratiques du développement logiciel.

## Minutage détaillé

| Jour | Matin | Après-midi | Points de vigilance |
|---|---|---|---|
| J1 | Environnements, fermetures, évaluation paresseuse (1 h 30) ; tidy eval (1 h) | S3, R6 (1 h) ; exercices (2 h) | La tidy eval déroute : toujours partir du problème (la fonction qui ne marche pas) |
| J2 | Mesurer, vectoriser, data.table (2 h) | Parallélisme, Rcpp (1 h) ; exercices (2 h) | Rcpp : vérifier Rtools / Xcode **avant** la formation |
| J3 | Structure, cycle `load_all` / `document` / `test` (2 h) | `check`, CI, renv (1 h) ; exercices (2 h) | Faire construire le package pas à pas, pas copier la solution |
| J4 | Comptages, GAM (1 h 30) ; modèles mixtes (1 h) | Bootstrap, validation croisée, IPW (1 h) ; exercices (2 h) | Bien distinguer objectif prédictif et objectif causal |
| J5 | Shiny, modules (2 h) ; targets (45 min) | Projet (2 h 30) ; quiz (30 min) | Le projet se poursuit souvent après la semaine : prévoir une restitution à J+15 |
| J6 (option) | Rt, SEIR (3 h) | Détection d'épidémies (3 h) | Adapter selon le public : maladies infectieuses ou non |

## Messages clés

1. Mesurer avant d'optimiser.
2. Un package est la bonne unité de partage de code, même en interne.
3. Ce qui n'est pas testé est cassé (ou le sera).
4. La logique métier hors de Shiny, dans des fonctions testées.
5. Un modèle mal spécifié donne des résultats faux avec une grande précision.

## Erreurs fréquentes

| Symptôme | Cause | Réponse |
|---|---|---|
| `R CMD check` : « no visible binding for global variable » | colonnes dplyr dans un package | `.data$col` ou `utils::globalVariables()` |
| `R CMD check` : « non-ASCII characters » | accents dans les chaînes du code | `é` ou chaînes sans accent ; les commentaires roxygen peuvent en contenir |
| Fonctions créées en boucle qui renvoient toutes la même valeur | évaluation paresseuse | `force()` |
| Résultats parallèles non reproductibles | graines | `RNGkind("L'Ecuyer-CMRG")`, `furrr_options(seed = TRUE)` |
| `lmer` : « boundary (singular) fit » | variance d'un effet aléatoire nulle | simplifier la structure aléatoire |
| Shiny : « Operation not allowed without an active reactive context » | `input$x` lu hors d'un contexte réactif | l'utiliser dans `reactive()` / `render*()` |

## Variantes

- **Data scientists** : remplacer J6 par les modules gros volumes et apprentissage automatique (voir les tickets d'enrichissement).
- **Épidémiologistes de terrain** : J6 indispensable ; alléger J2 (Rcpp en option).
- **Équipe d'un même service** : faire du projet un vrai outil interne (package + application) sur leurs indicateurs.
