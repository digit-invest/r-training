# Formation R — de l'initiation au niveau expert

Formation complète au langage R en **trois paliers d'une semaine**, appliquée à la **santé publique** et à l'**épidémiologie**.
Public : étudiants, chercheurs en santé publique et professionnels.

| Palier | Contenu | Dossier |
|---|---|---|
| 1. Initiation | R et RStudio, structures de données, dplyr, ggplot2, statistiques descriptives et tests | [`palier-1-initiation/`](palier-1-initiation/) |
| 2. Intermédiaire | nettoyage, programmation, régressions, méthodes épidémiologiques et survie, rapports Quarto | [`palier-2-intermediaire/`](palier-2-intermediaire/) |
| 3. Expert | R avancé, performance, création de packages, modèles avancés, Shiny et mise en production ; modules sur les maladies transmissibles, les gros volumes, la causalité et l'apprentissage | [`palier-3-expert/`](palier-3-expert/) |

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

Le dossier [`donnees/`](donnees/) contient des jeux de données **entièrement simulés** (aucune donnée réelle de patient) :

| Fichier | Description |
|---|---|
| `patients.csv` | cohorte de 800 adultes suivis jusqu'à 5 ans pour un événement cardiovasculaire |
| `surveillance_grippe.csv` | cas hebdomadaires de syndromes grippaux, 5 régions, 3 saisons |
| `epidemie_gastro.csv` | liste linéaire d'une épidémie de gastro-entérite après un repas (avec erreurs de saisie à nettoyer) |
| `essai_hta.csv` | essai randomisé multicentrique d'un antihypertenseur, mesures répétées |
| `regions.csv` | population et structure d'âge des 5 régions fictives |
| `regions.gpkg` | fond de carte des 5 régions fictives (Lambert-93) |
| `epidemie_respiratoire.csv` | incidence quotidienne d'une épidémie respiratoire, avec le Rt réel simulé |
| `surveillance_salmonellose.csv` | 7 années de cas hebdomadaires, avec 6 épidémies injectées à détecter |
| `enquete_ponderee.csv` | enquête de santé par sondage stratifié en grappes, avec poids |
| `cas_temoins_apparies.csv` | étude cas-témoins appariée (1 cas pour 3 témoins) sur la légionellose |
| `test_diagnostique.csv` | test rapide comparé à la PCR chez 400 patients |
| `formats/` | les mêmes types de données aux formats Excel, CSV Latin-1, Stata, SPSS et SAS |
| `ouvertes/` | script de téléchargement de données ouvertes réelles (réseau Sentinelles) |

Ils sont régénérés à l'identique par `Rscript donnees/generer_donnees.R` (et `donnees/generer_carte.R` pour le fond de carte).

## Démarrer

0. Suivre le module [J0 — préparer son poste](palier-1-initiation/cours/J0-installation.qmd).
1. Installer [R](https://cran.r-project.org/) (≥ 4.3), [RStudio](https://posit.co/download/rstudio-desktop/) et [Quarto](https://quarto.org/).
2. Cloner ce dépôt et ouvrir `r-training.Rproj`.
3. Installer les packages : `source("installation.R")`, puis vérifier : `source("outils/verifier_installation.R")`.
4. Rendre un cours en diapositives : `quarto render palier-1-initiation/cours/J1-premiers-pas.qmd --to revealjs`.

## Site web

Tout le contenu pédagogique se consulte comme un site : `quarto render --to html` à la racine, puis ouvrir `_site/index.html`.
Sur GitHub, le workflow *Site de la formation* construit le site à chaque modification de `main` et le propose en téléchargement ; pour le publier sur GitHub Pages, activer Pages (source « GitHub Actions ») et créer la variable de dépôt `PUBLIER_SITE` = `true`.

## Formateurs

Voir l'[espace formateur](formateur/) : guides d'animation, test de positionnement, évaluations, attestation, [planning à distance](formateur/planning-distance.md) et [accessibilité](formateur/accessibilite.md).

## Vérification automatique

`Rscript outils/verifier.R` exécute tout le code des cours, des corrigés et des projets.
`Rscript outils/verifier_accessibilite.R` contrôle que chaque figure a un texte alternatif.
Ces vérifications tournent sur GitHub à chaque modification (onglet *Actions*), avec le contrôle du package `episurv`. Le workflow *Production* exécute chaque lundi le pipeline d'exemple du palier 3.

## Licence

Contenus pédagogiques sous licence [CC BY-SA 4.0](LICENSE-CONTENUS.md), code sous licence [MIT](LICENSE). Les données sont simulées et libres de toute restriction.
