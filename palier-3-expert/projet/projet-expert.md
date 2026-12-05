# Projet de fin de palier 3 — Outil de surveillance épidémiologique

**Durée** : J5 après-midi + 1 à 2 jours de finalisation, en binôme
**Données** : `donnees/surveillance_grippe.csv`, `donnees/regions.csv`
**Livrables** : un dépôt Git contenant
1. un **package R** `episurv` documenté et testé ;
2. une **application Shiny** qui utilise ce package ;
3. un **pipeline** reproductible (`targets` ou script unique) qui produit un bulletin Quarto ;
4. un court document d'architecture (`ARCHITECTURE.md`, une page).

## Cahier des charges

### 1. Package `episurv` (35 %)
- Fonctions exportées au minimum : `taux_incidence()`, `taux_standardise()`, `risque_relatif()`, `seuil_epidemique()`, `alerte_consecutive()`.
- Une fonction de modélisation au choix : courbe attendue par GAM binomial négatif, ou détection d'excès par rapport à un modèle de Serfling.
- Documentation roxygen2 complète avec exemples exécutables.
- Tests testthat : cas normaux, cas limites, erreurs. Couverture ≥ 80 %.
- `R CMD check` : 0 erreur, 0 avertissement, 0 note.
- Intégration continue GitHub Actions.

### 2. Application Shiny (30 %)
- Choix de la région, de la saison et du seuil.
- Indicateurs clés (*value boxes*), courbe d'incidence, tableau, téléchargement des données.
- Au moins un **module** Shiny réutilisé deux fois.
- Logique métier entièrement dans le package (l'application n'appelle que des fonctions).
- Au moins un test `testServer()`.

### 3. Pipeline et bulletin (20 %)
- Le bulletin Quarto paramétré (région, saison) est produit automatiquement à partir des données brutes.
- Une modification des données ou d'une fonction ne recalcule que ce qui est nécessaire.
- Environnement figé avec `renv`.

### 4. Qualité et documentation (15 %)
- README clair (installation, utilisation, captures d'écran).
- Code lisible, style cohérent (`styler`, `lintr`).
- `ARCHITECTURE.md` : schéma des composants, choix techniques, limites.

## Grille d'évaluation

| Critère | Points |
|---|---|
| Package : fonctions correctes et documentées | 4 |
| Package : tests, couverture, `R CMD check` propre | 3 |
| Intégration continue fonctionnelle | 1 |
| Application : fonctionnalités demandées | 3 |
| Application : modules, séparation logique / interface, test | 3 |
| Pipeline reproductible et bulletin | 4 |
| Documentation et qualité du code | 2 |
| **Total** | **20** |

## Éléments de corrigé

- [`package-episurv/`](package-episurv/) : package de référence (passe `R CMD check` sans note).
- [`app/`](app/) : application Shiny de référence avec module de comparaison de régions. Lancer depuis la racine du dépôt : `shiny::runApp("palier-3-expert/projet/app")`.
- Le pipeline `targets` est esquissé dans [`corriges/J5-corrige.R`](../corriges/J5-corrige.R).
