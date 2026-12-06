# Récapitulatif des scripts de la formation

Un fichier R par jour, qui réunit le code du cours (découpé par diapositive) puis le corrigé des exercices du jour.
Les activités de synthèse (projet, fil rouge, mise en production) ont chacune leur fichier, et un fichier par palier enchaîne tous les jours.

Ces fichiers sont **générés automatiquement** à partir des cours et des corrigés : ne pas les modifier à la main.
Après toute modification d'un cours ou d'un corrigé, relancer depuis la racine du dépôt :

```sh
Rscript outils/recapituler_scripts.R
```

La vérification automatique (workflow *Vérifier le code de la formation*) signale un récapitulatif qui n'est plus à jour, et le site publie toujours une version régénérée.
Chaque fichier s'exécute depuis la racine du projet (ouvrir `r-training.Rproj`). Les blocs que le cours n'exécute pas (installation, exemples à adapter, erreurs volontaires) sont mis en commentaire.

## Palier 1 · Initiation

| Jour ou activité | Fichier | Sources |
|---|---|---|
| J0 — Préparer son poste | [`J0.R`](palier-1-initiation/J0.R) | `palier-1-initiation/cours/J0-installation.qmd` |
| J1 — Premiers pas avec R | [`J1.R`](palier-1-initiation/J1.R) | `palier-1-initiation/cours/J1-premiers-pas.qmd`, `palier-1-initiation/corriges/J1-corrige.R` |
| J2 — Structures de données et import | [`J2.R`](palier-1-initiation/J2.R) | `palier-1-initiation/cours/J2-structures-import.qmd`, `palier-1-initiation/corriges/J2-corrige.R` |
| J2 bis — Importer les fichiers du monde réel | [`J2bis.R`](palier-1-initiation/J2bis.R) | `palier-1-initiation/cours/J2bis-import-formats.qmd`, `palier-1-initiation/corriges/J2bis-corrige.R` |
| J3 — Manipuler les données avec dplyr | [`J3.R`](palier-1-initiation/J3.R) | `palier-1-initiation/cours/J3-dplyr.qmd`, `palier-1-initiation/corriges/J3-corrige.R` |
| J4 — Visualiser avec ggplot2 | [`J4.R`](palier-1-initiation/J4.R) | `palier-1-initiation/cours/J4-ggplot2.qmd`, `palier-1-initiation/corriges/J4-corrige.R` |
| J5 — Décrire et tester | [`J5.R`](palier-1-initiation/J5.R) | `palier-1-initiation/cours/J5-statistiques.qmd`, `palier-1-initiation/corriges/J5-corrige-gtsummary.R`, `palier-1-initiation/corriges/J5-corrige.R` |
| Projet de synthèse | [`projet.R`](palier-1-initiation/projet.R) | `palier-1-initiation/projet/` |
| Tous les jours du palier | [`palier-1-initiation-complet.R`](palier-1-initiation/palier-1-initiation-complet.R) | `palier-1-initiation/cours/`, `palier-1-initiation/corriges/` |

## Palier 2 · Intermédiaire

| Jour ou activité | Fichier | Sources |
|---|---|---|
| J1 — Nettoyer et restructurer les données | [`J1.R`](palier-2-intermediaire/J1.R) | `palier-2-intermediaire/cours/J1-nettoyage.qmd`, `palier-2-intermediaire/corriges/J1-corrige.R` |
| J2 — Programmer en R | [`J2.R`](palier-2-intermediaire/J2.R) | `palier-2-intermediaire/cours/J2-programmation.qmd`, `palier-2-intermediaire/corriges/J2-corrige.R` |
| J3 — Modèles de régression | [`J3.R`](palier-2-intermediaire/J3.R) | `palier-2-intermediaire/cours/J3-regression.qmd`, `palier-2-intermediaire/corriges/J3-corrige.R` |
| J4 — Méthodes épidémiologiques | [`J4.R`](palier-2-intermediaire/J4.R) | `palier-2-intermediaire/cours/J4-epidemiologie.qmd`, `palier-2-intermediaire/corriges/J4-corrige.R` |
| J5 — Rapports reproductibles avec Quarto | [`J5.R`](palier-2-intermediaire/J5.R) | `palier-2-intermediaire/cours/J5-rapports.qmd`, `palier-2-intermediaire/corriges/J5-corrige.qmd` |
| J6 — Cartographie et données manquantes | [`J6.R`](palier-2-intermediaire/J6.R) | `palier-2-intermediaire/cours/J6-cartographie-donnees-manquantes.qmd`, `palier-2-intermediaire/corriges/J6-corrige.R` |
| J7 — Enquêtes, cas-témoins et tests diagnostiques | [`J7.R`](palier-2-intermediaire/J7.R) | `palier-2-intermediaire/cours/J7-methodes-complementaires.qmd`, `palier-2-intermediaire/corriges/J7-corrige.R` |
| Projet de synthèse | [`projet.R`](palier-2-intermediaire/projet.R) | `palier-2-intermediaire/projet/` |
| Fil rouge | [`fil-rouge.R`](palier-2-intermediaire/fil-rouge.R) | `palier-2-intermediaire/fil-rouge/` |
| Tous les jours du palier | [`palier-2-intermediaire-complet.R`](palier-2-intermediaire/palier-2-intermediaire-complet.R) | `palier-2-intermediaire/cours/`, `palier-2-intermediaire/corriges/` |

## Palier 3 · Expert

| Jour ou activité | Fichier | Sources |
|---|---|---|
| J1 — R en profondeur | [`J1.R`](palier-3-expert/J1.R) | `palier-3-expert/cours/J1-r-avance.qmd`, `palier-3-expert/corriges/J1-corrige.R` |
| J2 — Performance | [`J2.R`](palier-3-expert/J2.R) | `palier-3-expert/cours/J2-performance.qmd`, `palier-3-expert/corriges/J2-corrige.R` |
| J3 — Créer un package R | [`J3.R`](palier-3-expert/J3.R) | `palier-3-expert/cours/J3-package.qmd` |
| J4 — Modèles avancés | [`J4.R`](palier-3-expert/J4.R) | `palier-3-expert/cours/J4-modeles-avances.qmd`, `palier-3-expert/corriges/J4-corrige.R` |
| J5 — Mise en production | [`J5.R`](palier-3-expert/J5.R) | `palier-3-expert/cours/J5-production.qmd`, `palier-3-expert/corriges/J5-corrige.R` |
| J6 — Maladies transmissibles et détection d'épidémies | [`J6.R`](palier-3-expert/J6.R) | `palier-3-expert/cours/J6-maladies-transmissibles.qmd`, `palier-3-expert/corriges/J6-corrige.R` |
| J7 — Gros volumes et bases de données | [`J7.R`](palier-3-expert/J7.R) | `palier-3-expert/cours/J7-gros-volumes.qmd`, `palier-3-expert/corriges/J7-corrige.R` |
| J8 — Inférence causale et apprentissage automatique | [`J8.R`](palier-3-expert/J8.R) | `palier-3-expert/cours/J8-causalite-apprentissage.qmd`, `palier-3-expert/corriges/J8-corrige.R` |
| Projet de synthèse | [`projet.R`](palier-3-expert/projet.R) | `palier-3-expert/projet/` |
| Exemple de mise en production | [`production.R`](palier-3-expert/production.R) | `palier-3-expert/production/` |
| Tous les jours du palier | [`palier-3-expert-complet.R`](palier-3-expert/palier-3-expert-complet.R) | `palier-3-expert/cours/`, `palier-3-expert/corriges/` |

