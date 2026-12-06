# Projet de fin de palier 1 — Portrait d'une cohorte cardiovasculaire

**Durée** : après-midi du J5 (3 h), seul ou en binôme
**Données** : `donnees/patients.csv` et `donnees/regions.csv`
**Livrable** : un script `projet_initiation.R` commenté, qui s'exécute sans erreur du début à la fin, et un dossier `figures/` avec au moins 3 graphiques.

## Contexte

Vous êtes chargé·e d'études dans un observatoire régional de la santé. Une cohorte de 800 adultes a été suivie jusqu'à 5 ans pour la survenue d'un premier événement cardiovasculaire (infarctus, AVC). La direction vous demande un premier portrait descriptif.

## Questions

### 1. Import et contrôle qualité (15 %)
- Importez les données et vérifiez les types des colonnes.
- Comptez les valeurs manquantes par variable.
- Vérifiez la plausibilité des valeurs (âge, IMC, PAS) : minimum, maximum, valeurs suspectes.

### 2. Description de la population (25 %)
- Construisez un tableau descriptif : âge, sexe, région, IMC (en classes), PAS, diabète, tabac, activité physique.
- Utilisez moyenne (écart-type) ou médiane [IIQ] selon la distribution, et n (%) pour les variables qualitatives.

### 3. Facteurs de risque (25 %)
- Calculez la prévalence de l'hypertension (PAS ≥ 140 mmHg), de l'obésité et du diabète, avec IC à 95 %.
- Comparez ces prévalences entre hommes et femmes avec un test adapté.

### 4. Événements cardiovasculaires (20 %)
- Proportion de patients ayant eu un événement.
- Taux d'incidence pour 1 000 personnes-années, globalement et par classe d'âge, sexe et statut tabagique.
- La proportion d'événements diffère-t-elle selon le statut tabagique ?

### 5. Visualisations (15 %)
Au moins trois graphiques soignés et exportés, par exemple :
- distribution de l'âge par sexe ;
- PAS en fonction de l'âge ;
- taux d'incidence par classe d'âge et statut tabagique.

### Bonus
- Reproduisez le tableau descriptif de la partie 2 avec `gtsummary` et exportez-le au format Word (voir l'exercice 6 du J5).

## Grille d'évaluation

| Critère | Points |
|---|---|
| Le script s'exécute sans erreur depuis un projet propre | 4 |
| Contrôle qualité des données | 3 |
| Tableau descriptif complet et correct | 4 |
| Prévalences avec IC et tests adaptés | 3 |
| Taux d'incidence correctement calculés | 3 |
| Graphiques lisibles (titres, unités, légende) | 2 |
| Commentaires et interprétation | 1 |
| **Total** | **20** |

Corrigé proposé : [`projet-initiation-corrige.R`](projet-initiation-corrige.R).
