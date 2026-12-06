# J8 — Exercices : inférence causale et apprentissage automatique

Corrigé : [`corriges/J8-corrige.R`](../corriges/J8-corrige.R).

## Partie A — Inférence causale

### Exercice 1 ★★ — DAG
On veut estimer l'effet **total** de l'activité physique élevée sur l'événement CV.
1. Écrivez un DAG plausible avec : activité physique, IMC, diabète, PAS, tabac, âge, sexe, événement CV.
2. Quels ensembles d'ajustement minimaux `dagitty` propose-t-il ? Pourquoi ne faut-il pas ajuster sur l'IMC ?
3. Quelles implications testables le DAG a-t-il (`impliedConditionalIndependencies()`) ? Testez-en une sur les données.

### Exercice 2 ★★ — G-computation
1. Estimez par g-computation la différence et le rapport de risques marginaux de l'activité physique élevée, en ajustant sur l'ensemble de l'exercice 1.
2. Comparez avec l'OR conditionnel du modèle logistique. Pourquoi diffèrent-ils ?

### Exercice 3 ★★★ — Pondération et sensibilité
1. Estimez des poids stabilisés (ATE) avec `WeightIt` ; vérifiez l'équilibre avec `cobalt` (seuil 0,1).
2. Estimez le HR pondéré avec un IC robuste.
3. Calculez l'E-value du résultat et interprétez-la.
4. Comparez l'appariement (`MatchIt`), la pondération et la g-computation : les conclusions concordent-elles ?

## Partie B — Apprentissage automatique

### Exercice 4 ★★ — Démarche tidymodels
1. Séparez les données (75 / 25, stratifié sur l'événement).
2. Écrivez une recette : imputation, variables indicatrices, normalisation, et une interaction âge × sexe.
3. Comparez par validation croisée à 10 plis une régression logistique, un lasso et une forêt aléatoire (AUC et score de Brier).

### Exercice 5 ★★★ — Évaluation finale
1. Évaluez le meilleur modèle sur le jeu de test (AUC avec IC par bootstrap, score de Brier).
2. Tracez la courbe de calibration et la courbe ROC.
3. Quelles sont les cinq variables les plus importantes (importance par permutation pour la forêt) ?
4. Rédigez trois lignes sur les limites de ce modèle avant tout usage clinique.
