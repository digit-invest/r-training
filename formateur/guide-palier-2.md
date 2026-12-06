# Guide du formateur — Palier 2 : Intermédiaire

**Public** : utilisateurs réguliers, souvent autodidactes, avec des habitudes à faire évoluer (copier-coller, Excel en intermédiaire). L'enjeu est de passer du **script** à l'**analyse reproductible**.

## Minutage détaillé

| Jour | Matin | Après-midi | Points de vigilance |
|---|---|---|---|
| J1 | Données tidy, pivots (1 h) ; jointures (45 min) ; texte avec stringr (45 min) | Dates avec lubridate, aberrants (45 min) ; exercices (2 h 15) | Montrer qu'un pivot mal fait double les lignes |
| J2 | Fonctions, arguments, défensif (1 h 30) ; conditions, boucles (30 min) | purrr, `across()` (1 h) ; exercices (2 h) | Beaucoup découvrent les fonctions : partir d'un copier-coller réel |
| J3 | Linéaire simple et multiple, diagnostic (1 h 45) | Logistique, OR, interactions (1 h) ; exercices (2 h) | Rappeler que la sélection des variables part de la question, pas des p-values |
| J4 | Mesures de fréquence, standardisation, courbe épidémique (1 h 30) | Survie (1 h) ; exercices (2 h) | `Surv()` : bien vérifier le codage 0/1 de l'événement |
| J5 | Quarto (1 h 30) ; paramètres, organisation (30 min) | Projet (2 h 30) ; quiz (30 min) | Vérifier que Quarto fonctionne sur chaque poste **dès le J1** |
| J6 (option) | Cartographie (3 h) | Données manquantes (3 h) | `sf` peut demander des bibliothèques système sous Linux |

## Messages clés

1. Une fonction plutôt qu'un copier-coller au troisième usage.
2. Interpréter les coefficients ajustés avec leur IC, et connaître la modalité de référence.
3. Le rapport Quarto est le livrable : plus de copier-coller vers Word.
4. Les cas complets ne sont pas une méthode neutre.

## Erreurs fréquentes

| Symptôme | Cause | Réponse |
|---|---|---|
| Jointure : le nombre de lignes augmente | clé dupliquée | `count(y, cle) |> filter(n > 1)` |
| `the condition has length > 1` | `if` sur un vecteur | `if_else()` / `case_when()` |
| OR énormes ou infinis | séparation complète, catégorie vide | tableau croisé avant le modèle |
| `anova()` : « models were not all fitted to the same size of dataset » | NA différents entre modèles | ajuster sur `model.frame()` du modèle complet |
| Le rendu Quarto échoue, le script marche | objets présents dans l'environnement mais pas dans le document | Quarto part d'une session vide : tout doit être dans le `.qmd` |

## Variantes

- **Chercheurs** : remplacer le projet par l'analyse de leurs propres données (anonymisées) avec le même cahier des charges.
- **Agences de santé** : renforcer J4 et le module cartographie ; produire un vrai bulletin paramétré.
- **Formation courte (3 jours)** : J1 + J3 + J5, le reste en autoformation avec les corrigés.
