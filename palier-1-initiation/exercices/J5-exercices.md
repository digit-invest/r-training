# J5 — Exercices : décrire et tester

Corrigé : [`corriges/J5-corrige.R`](../corriges/J5-corrige.R).

## Exercice 1 ★ — Description

1. Moyenne, écart-type, médiane et intervalle interquartile du cholestérol (attention aux NA).
2. Effectifs et pourcentages de l'activité physique.
3. IC à 95 % de la PAS moyenne.
4. IC à 95 % de la proportion de fumeurs actuels.

## Exercice 2 ★★ — Comparer deux groupes

1. La PAS moyenne diffère-t-elle entre diabétiques et non-diabétiques ? Donnez la différence et son IC.
2. Le cholestérol diffère-t-il entre hommes et femmes ? Choisissez un test et justifiez.

## Exercice 3 ★★ — Variables qualitatives

1. Le diabète est-il associé au niveau d'activité physique ? Vérifiez les effectifs attendus (`chisq.test(...)$expected`).
2. L'événement CV est-il associé au sexe ?

## Exercice 4 ★★ — Épidémie de gastro-entérite

Importez `donnees/epidemie_gastro.csv`.

1. Taux d'attaque global (proportion de malades).
2. Pour chaque aliment, tableau croisé exposition × maladie et test du χ² (ou Fisher).
3. Quel aliment semble responsable ?

## Exercice 5 ★★★ — Corrélations et tests multiples

1. Calculez la matrice de corrélation entre âge, IMC, PAS et cholestérol (`use = "complete.obs"`).
2. Testez chaque paire avec `cor.test()` et ajustez les p-values avec la méthode de Holm.
