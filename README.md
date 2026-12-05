# Formation R — de l'initiation au niveau expert

Formation complète au langage R en **trois paliers d'une semaine**, appliquée à la **santé publique** et à l'**épidémiologie**.
Public : étudiants, chercheurs en santé publique et professionnels.

| Palier | Contenu | Dossier |
|---|---|---|
| 1. Initiation | R et RStudio, structures de données, dplyr, ggplot2, statistiques descriptives et tests | [`palier-1-initiation/`](palier-1-initiation/) |
| 2. Intermédiaire | nettoyage, programmation, régressions, méthodes épidémiologiques et survie, rapports Quarto | [`palier-2-intermediaire/`](palier-2-intermediaire/) |
| 3. Expert | R avancé, performance, création de packages, modèles avancés, Shiny et mise en production | [`palier-3-expert/`](palier-3-expert/) |

➡️ **[Programme détaillé jour par jour](PROGRAMME.md)**

## Contenu de chaque palier

```
palier-X/
├── cours/       supports de cours Quarto (.qmd), un par jour, rendus en diapositives ou en HTML
├── exercices/   énoncés, de ★ à ★★★
├── corriges/    corrigés exécutables
├── projet/      projet de synthèse, grille d'évaluation et corrigé
└── quiz/        20 questions avec réponses commentées
```

## Données

Le dossier [`donnees/`](donnees/) contient cinq jeux de données **entièrement simulés** (aucune donnée réelle de patient) :

| Fichier | Description |
|---|---|
| `patients.csv` | cohorte de 800 adultes suivis jusqu'à 5 ans pour un événement cardiovasculaire |
| `surveillance_grippe.csv` | cas hebdomadaires de syndromes grippaux, 5 régions, 3 saisons |
| `epidemie_gastro.csv` | liste linéaire d'une épidémie de gastro-entérite après un repas (avec erreurs de saisie à nettoyer) |
| `essai_hta.csv` | essai randomisé multicentrique d'un antihypertenseur, mesures répétées |
| `regions.csv` | population et structure d'âge des 5 régions fictives |

Ils sont régénérés à l'identique par `Rscript donnees/generer_donnees.R`.

## Démarrer

1. Installer [R](https://cran.r-project.org/) (≥ 4.3), [RStudio](https://posit.co/download/rstudio-desktop/) et [Quarto](https://quarto.org/).
2. Cloner ce dépôt et ouvrir `r-training.Rproj`.
3. Installer les packages : `source("installation.R")`.
4. Rendre un cours en diapositives : `quarto render palier-1-initiation/cours/J1-premiers-pas.qmd --to revealjs`.

## Vérification automatique

`Rscript outils/verifier.R` exécute tout le code des cours, des corrigés et des projets.
La même vérification tourne sur GitHub à chaque modification (onglet *Actions*).

## Licence

Contenus pédagogiques sous licence [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/deed.fr), code sous licence MIT.
