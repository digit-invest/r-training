# Projet de fin de palier 2 — Investigation d'une épidémie de gastro-entérite

**Durée** : après-midi du J5 (3 h) + finalisation
**Données** : `donnees/epidemie_gastro.csv`
**Livrable** : un rapport Quarto (`.qmd` + rendu HTML) reproductible, organisé comme un rapport d'investigation, et un fichier `R/fonctions.R`.

## Contexte

Le 15 juin 2025, l'agence régionale de santé est alertée de nombreux cas de gastro-entérite chez les participants à un repas de fête organisé le 14 juin à midi. La liste des 240 convives a été obtenue et un questionnaire alimentaire a été administré. Vous êtes chargé·e de l'analyse.

## Travail demandé

### 1. Préparation des données (20 %)
- Nettoyer `sexe` et `age` ; documenter chaque correction.
- Créer la date-heure de début des symptômes, la durée d'incubation et les indicatrices de symptômes.
- Placer les fonctions de nettoyage et de calcul dans `R/fonctions.R`.

### 2. Description de l'épidémie (25 %)
- Définition de cas, nombre de cas, taux d'attaque global, par sexe et par classe d'âge.
- Courbe épidémique et interprétation (source commune ? propagation de personne à personne ?).
- Incubation : médiane et étendue. Quels agents pathogènes sont compatibles ?
- Fréquence des symptômes, taux d'hospitalisation.

### 3. Recherche de la source (35 %)
- Tableau des taux d'attaque et RR (avec IC à 95 %) pour chaque aliment.
- Analyse multivariée (régression logistique ou log-binomiale) incluant tous les aliments.
- Relation dose-effet si possible ; analyse de la proportion de cas expliqués par l'aliment suspect.

### 4. Rapport (20 %)
- Rapport Quarto paramétrable (date du repas en paramètre), code masqué, chiffres dynamiques.
- Sections : résumé, contexte, méthodes, résultats, discussion (limites), recommandations.

## Grille d'évaluation

| Critère | Points |
|---|---|
| Rapport rendu sans erreur à partir des données brutes | 4 |
| Nettoyage documenté et fonctions réutilisables | 3 |
| Description épidémiologique correcte | 4 |
| RR et IC corrects, analyse multivariée | 5 |
| Interprétation, limites, recommandations | 3 |
| Qualité de rédaction et de présentation | 1 |
| **Total** | **20** |

Corrigé proposé : [`projet-intermediaire-corrige.qmd`](projet-intermediaire-corrige.qmd).
