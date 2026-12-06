# Programme détaillé de la formation R

Trois paliers d'une semaine chacun (5 jours, environ 6 h par jour : 3 h le matin, 3 h l'après-midi).
Chaque journée alterne **cours** (environ 40 %) et **pratique** (environ 60 %).
Les exemples s'appuient sur des données simulées de santé publique et d'épidémiologie (voir [`donnees/`](donnees/)).

| Palier | Public cible | Prérequis | À la fin de la semaine, le participant sait… |
|---|---|---|---|
| 1. Initiation | Étudiants, chercheurs, professionnels qui n'ont jamais programmé | Aucun, à part des bases de statistique descriptive | importer un fichier, le manipuler, le décrire, le représenter et faire des tests simples |
| 2. Intermédiaire | Utilisateurs réguliers de R qui veulent conduire une analyse complète | Palier 1 ou expérience équivalente | nettoyer des données réelles, écrire ses fonctions, ajuster des modèles de régression et de survie, produire un rapport reproductible |
| 3. Expert | Analystes, biostatisticiens, data scientists | Palier 2 ou expérience équivalente | comprendre le fonctionnement interne de R, optimiser, créer un package testé, ajuster des modèles avancés et mettre une application en production |

---

## Palier 1 — Initiation (semaine 1)

**Objectif général** : devenir autonome pour une analyse descriptive simple dans RStudio.

**Avant la formation (30 min)** : [module J0 — préparer son poste](palier-1-initiation/cours/J0-installation.qmd), puis `source("outils/verifier_installation.R")`.

| Jour | Matin (cours + démonstration) | Après-midi (pratique) | Supports |
|---|---|---|---|
| **J1** Premiers pas | Pourquoi R en santé publique ; installation de R et RStudio ; interface ; projets RStudio ; la console et les scripts ; objets et affectation ; types (numérique, caractère, logique) ; opérateurs ; fonctions et arguments ; obtenir de l'aide | Calculs d'indicateurs (IMC, taux d'incidence) ; vecteurs ; premières fonctions de base | [Cours J1](palier-1-initiation/cours/J1-premiers-pas.qmd) · [Exercices J1](palier-1-initiation/exercices/J1-exercices.md) |
| **J2** Structures et import | Vecteurs, facteurs, listes, data frames ; indexation `[ ]`, `$` ; valeurs manquantes `NA` ; packages ; importer un CSV avec `readr` ; explorer : `str()`, `summary()`, `head()` | Import et exploration de la cohorte `patients.csv` | [Cours J2](palier-1-initiation/cours/J2-structures-import.qmd) · [Exercices J2](palier-1-initiation/exercices/J2-exercices.md) |
| **J3** Manipuler avec dplyr | Le *tidyverse* ; le pipe `|>` ; `filter()`, `select()`, `mutate()`, `arrange()`, `summarise()`, `group_by()`, `count()` ; `case_when()` | Construire des indicateurs par région, par sexe et par tranche d'âge | [Cours J3](palier-1-initiation/cours/J3-dplyr.qmd) · [Exercices J3](palier-1-initiation/exercices/J3-exercices.md) |
| **J4** Visualiser avec ggplot2 | Grammaire des graphiques ; histogrammes, boîtes à moustaches, barres, nuages de points, courbes ; facettes ; thèmes et titres ; exporter avec `ggsave()` | Graphiques de la cohorte ; courbe de surveillance de la grippe | [Cours J4](palier-1-initiation/cours/J4-ggplot2.qmd) · [Exercices J4](palier-1-initiation/exercices/J4-exercices.md) |
| **J5** Décrire et tester | Statistiques descriptives ; tableaux de contingence ; intervalles de confiance ; test t, Wilcoxon, χ², Fisher, corrélation ; bien lire une p-value ; tableaux de publication avec `gtsummary` et export Word | **Projet** : rapport descriptif de la cohorte ; **quiz** de fin de semaine | [Cours J5](palier-1-initiation/cours/J5-statistiques.qmd) · [Projet](palier-1-initiation/projet/projet-initiation.md) · [Quiz](palier-1-initiation/quiz/quiz-initiation.md) |
| **J2 bis** *(atelier complémentaire, 1 h 30)* Fichiers du monde réel | Excel avec lignes de titre, CSV « à la française » en Latin-1, fichiers SAS / Stata / SPSS étiquetés ; données ouvertes réelles (réseau Sentinelles via data.gouv.fr) | | [Cours J2 bis](palier-1-initiation/cours/J2bis-import-formats.qmd) · [Exercices](palier-1-initiation/exercices/J2bis-exercices.md) |

**Aide-mémoire** : une [fiche par jour](palier-1-initiation/memos/) et un [glossaire français-anglais](palier-1-initiation/memos/glossaire.md).

**Évaluation** : quiz (20 questions, seuil de réussite 70 %), disponible aussi en [version interactive auto-corrigée](palier-1-initiation/quiz/quiz-initiation-interactif.qmd), et projet rendu sous forme de script commenté.

---

## Palier 2 — Intermédiaire (semaine 2)

**Objectif général** : mener une analyse épidémiologique complète, du fichier brut au rapport.

| Jour | Matin (cours + démonstration) | Après-midi (pratique) | Supports |
|---|---|---|---|
| **J1** Nettoyer et restructurer | Données « tidy » ; `pivot_longer()` / `pivot_wider()` ; jointures ; recodage de chaînes avec `stringr` ; dates et heures avec `lubridate` ; détecter les valeurs aberrantes | Nettoyage de la liste linéaire `epidemie_gastro.csv` ; passage au format long de l'essai `essai_hta.csv` | [Cours J1](palier-2-intermediaire/cours/J1-nettoyage.qmd) · [Exercices J1](palier-2-intermediaire/exercices/J1-exercices.md) |
| **J2** Programmer | Écrire des fonctions ; conditions `if` / `else` ; boucles `for` ; programmation fonctionnelle avec `purrr::map()` ; messages d'erreur et vérifications avec `stopifnot()` | Fonctions d'indicateurs épidémiologiques (taux, IC, RR, OR) | [Cours J2](palier-2-intermediaire/cours/J2-programmation.qmd) · [Exercices J2](palier-2-intermediaire/exercices/J2-exercices.md) |
| **J3** Modèles de régression | Régression linéaire ; régression logistique ; variables catégorielles et interactions ; diagnostic ; odds ratios et IC ; `broom` | Facteurs associés à la pression artérielle et au diabète | [Cours J3](palier-2-intermediaire/cours/J3-regression.qmd) · [Exercices J3](palier-2-intermediaire/exercices/J3-exercices.md) |
| **J4** Méthodes épidémiologiques | Incidence, prévalence, taux standardisés ; courbe épidémique ; investigation d'épidémie (RR par aliment) ; analyse de survie : Kaplan-Meier, log-rank, modèle de Cox | Survie de la cohorte ; analyse de l'épidémie de gastro-entérite | [Cours J4](palier-2-intermediaire/cours/J4-epidemiologie.qmd) · [Exercices J4](palier-2-intermediaire/exercices/J4-exercices.md) |
| **J5** Rapports reproductibles | Quarto / R Markdown ; blocs de code et options ; tableaux avec `knitr::kable()` ; paramètres ; bonnes pratiques d'organisation de projet | **Projet** : rapport d'investigation d'épidémie ; **quiz** | [Cours J5](palier-2-intermediaire/cours/J5-rapports.qmd) · [Projet](palier-2-intermediaire/projet/projet-intermediaire.md) · [Quiz](palier-2-intermediaire/quiz/quiz-intermediaire.md) |
| **J6** *(module complémentaire)* Cartographie et données manquantes | Données géographiques avec `sf` ; cartes choroplèthes et symboles proportionnels ; discrétisation ; pièges (petits effectifs, secret statistique) | Mécanismes MCAR / MAR / MNAR ; imputation multiple avec `mice` ; règles de Rubin ; comparaison aux cas complets | [Cours J6](palier-2-intermediaire/cours/J6-cartographie-donnees-manquantes.qmd) · [Exercices J6](palier-2-intermediaire/exercices/J6-exercices.md) |

| **J7** *(module complémentaire)* Enquêtes, cas-témoins, tests diagnostiques | Enquêtes avec plan de sondage (`survey`) ; RR ajustés par log-binomiale et Poisson robuste ; cas-témoins appariés (`clogit`) | Sensibilité, spécificité, valeurs prédictives, courbe ROC (`epiR`, `pROC`) ; taille d'échantillon (`pwr`) | [Cours J7](palier-2-intermediaire/cours/J7-methodes-complementaires.qmd) · [Exercices J7](palier-2-intermediaire/exercices/J7-exercices.md) |

**Fil rouge (optionnel)** : un [bulletin de surveillance automatisé](palier-2-intermediaire/fil-rouge/) construit brique par brique du J1 au J5.

**Évaluation** : quiz (20 questions, seuil 70 %) et rapport Quarto reproductible.

---

## Palier 3 — Expert (semaine 3)

**Objectif général** : écrire du code R robuste, rapide et partageable, et maîtriser des modèles avancés.

| Jour | Matin (cours + démonstration) | Après-midi (pratique) | Supports |
|---|---|---|---|
| **J1** R en profondeur | Environnements et portée ; fermetures (*closures*) ; évaluation paresseuse ; programmation avec le *tidyverse* (`{{ }}`, `.data`, `!!`) ; systèmes objets S3 et R6 | Classe S3 `indicateur` avec méthodes `print()` et `summary()` ; fonctions dplyr réutilisables | [Cours J1](palier-3-expert/cours/J1-r-avance.qmd) · [Exercices J1](palier-3-expert/exercices/J1-exercices.md) |
| **J2** Performance | Mesurer (`bench`, `Rprof`) ; vectorisation ; pré-allocation ; `data.table` ; calcul parallèle ; introduction à Rcpp | Accélérer un bootstrap et une agrégation de surveillance | [Cours J2](palier-3-expert/cours/J2-performance.qmd) · [Exercices J2](palier-3-expert/exercices/J2-exercices.md) |
| **J3** Créer un package | Structure d'un package ; `usethis` et `devtools` ; documentation `roxygen2` ; tests `testthat` ; vérification `R CMD check` ; intégration continue avec GitHub Actions ; `renv` | Construire le package `episurv` (indicateurs épidémiologiques) | [Cours J3](palier-3-expert/cours/J3-package.qmd) · [Exercices J3](palier-3-expert/exercices/J3-exercices.md) |
| **J4** Modèles avancés | Régression de Poisson et binomiale négative pour des comptages ; modèles mixtes (`lme4`) ; modèles additifs (`mgcv`) ; bootstrap et validation croisée ; pondération par score de propension | Modélisation de la grippe ; analyse longitudinale de l'essai multicentrique ; effet causal du tabac | [Cours J4](palier-3-expert/cours/J4-modeles-avances.qmd) · [Exercices J4](palier-3-expert/exercices/J4-exercices.md) |
| **J5** Mise en production | Applications Shiny (réactivité, modules) ; pipelines reproductibles avec `targets` ; journalisation ; déploiement | **Projet** : tableau de bord de surveillance + package testé ; **quiz** | [Cours J5](palier-3-expert/cours/J5-production.qmd) · [Projet](palier-3-expert/projet/projet-expert.md) · [Quiz](palier-3-expert/quiz/quiz-expert.md) |
| **J6** *(module complémentaire)* Maladies transmissibles et détection | R₀, Rt et intervalle sériel ; estimation de Rt avec `EpiEstim` ; modèles SIR / SEIR avec `deSolve` ; scénarios d'intervention | Décomposition saisonnière ; seuil de Serfling ; algorithme de Farrington (`surveillance`) ; évaluation des alertes ; `episurv::detecter_exces()` | [Cours J6](palier-3-expert/cours/J6-maladies-transmissibles.qmd) · [Exercices J6](palier-3-expert/exercices/J6-exercices.md) |
| **J7** *(module complémentaire)* Gros volumes | Bases de données avec `DBI` ; `duckdb` et `dbplyr` (dplyr traduit en SQL) ; format Parquet et `arrow` ; requêtes paresseuses, `collect()` au dernier moment ; connexion sécurisée à un entrepôt | Deux millions de séjours hospitaliers simulés : taux standardisés, ratios standardisés de mortalité, fonctions de fenêtre | [Cours J7](palier-3-expert/cours/J7-gros-volumes.qmd) · [Exercices J7](palier-3-expert/exercices/J7-exercices.md) |
| **J8** *(module complémentaire)* Causalité et apprentissage | Graphes causaux (`dagitty`, `ggdag`) et choix des ajustements ; appariement (`MatchIt`), pondération (`WeightIt`, `cobalt`) ; effets marginaux (`marginaleffects`) ; E-value | Modèle prédictif avec `tidymodels` : découpage, validation croisée, lasso et forêt aléatoire, calibration ; prédire n'est pas expliquer | [Cours J8](palier-3-expert/cours/J8-causalite-apprentissage.qmd) · [Exercices J8](palier-3-expert/exercices/J8-exercices.md) |

**Évaluation** : quiz (20 questions, seuil 70 %) et projet (package qui passe `R CMD check` + application Shiny).

**Exemple de mise en production** : le dossier [`production/`](palier-3-expert/production/) relie les briques de la semaine (pipeline `targets`, bulletin Quarto, API `plumber` exposant le package `episurv`, image Docker, exécution hebdomadaire par GitHub Actions).

---

## Organisation pédagogique

- **Supports de cours** : fichiers Quarto (`.qmd`) rendus en page HTML et en diapositives au style sobre commun (`Rscript outils/rendre_diapositives.R`), réunis dans la page [Diapositives et scripts](supports.qmd).
- **Scripts récapitulatifs** : un fichier R par jour dans [`scripts/`](scripts/), généré automatiquement à partir du cours et du corrigé du jour.
- **Exercices** : un fichier d'énoncés par jour, de difficulté croissante (★ à ★★★).
- **Corrigés** : un script R exécutable par jour, dans `corriges/`. Tous les corrigés sont testés automatiquement.
- **Projets** : un projet de synthèse par palier, avec grille d'évaluation et corrigé.
- **Quiz** : 20 questions à choix multiples par palier, réponses commentées repliables.

## Modules complémentaires

Chaque palier tient en une semaine de 5 jours. Les journées **J6 à J8** sont des modules complémentaires : à ajouter en sixième jour, à proposer en session séparée, ou à substituer à une journée selon le public (voir les guides du formateur).

## Espace formateur

Le dossier [`formateur/`](formateur/) contient les guides d'animation par palier (minutage, messages clés, erreurs fréquentes, variantes), un test de positionnement, des évaluations avant / après, un questionnaire de satisfaction et un modèle d'attestation.

## Accessibilité et formation à distance

Chaque figure porte un texte alternatif (vérifié par `outils/verifier_accessibilite.R`), les exercices du palier 1 ont des indices repliables, et les supports suivent les recommandations de [`formateur/accessibilite.md`](formateur/accessibilite.md). Un [planning à distance](formateur/planning-distance.md) découpe chaque palier en demi-journées synchrones et en travail autonome.

## Site de la formation

Les cours, exercices, mémos et quiz sont réunis dans un site Quarto (`quarto render --to html`, résultat dans `_site/`). Le workflow `site.yaml` le construit sur GitHub avec les diapositives et les scripts récapitulatifs, et peut le publier sur GitHub Pages.

## Logiciels

R ≥ 4.3, RStudio (ou Positron), Quarto. Packages : voir [`installation.R`](installation.R).
