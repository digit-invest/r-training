# J4 — Exercices : modèles avancés

Corrigé : [`corriges/J4-corrige.R`](../corriges/J4-corrige.R).

## Exercice 1 ★★ — Poisson et surdispersion

Avec `surveillance_grippe.csv` (saison 2024-2025) :
1. Ajustez un modèle de Poisson des cas hebdomadaires avec la région, une fonction du rang de la semaine (polynôme de degré 4) et un offset de population.
2. Estimez le paramètre de dispersion. Ajustez un modèle quasi-Poisson puis binomial négatif. Comparez les erreurs types de l'effet région.
3. Donnez les rapports de taux d'incidence (IRR) entre régions avec IC.

## Exercice 2 ★★ — GAM

1. Remplacez le polynôme par une spline `s(rang)` dans un modèle binomial négatif (`mgcv`), une courbe par région (`by = factor(region)`).
2. Tracez les courbes ajustées et l'observé.
3. Comparez l'AIC avec le modèle polynomial.

## Exercice 3 ★★★ — Modèle mixte

Avec `essai_hta.csv` au format long :
1. Ajustez `pas ~ bras * mois_num + (1 | centre) + (1 + mois_num | id)` en n'utilisant que M0, M3 et M6.
2. Interprétez l'interaction : différence de pente entre bras (mmHg/mois).
3. Calculez la part de variance due au centre.
4. Comparez avec une analyse naïve (`lm` de la PAS à M6 selon le bras) : effet et erreur type.

## Exercice 4 ★★ — Bootstrap et validation croisée

1. Estimez par bootstrap l'IC à 95 % du taux d'attaque de l'épidémie chez les consommateurs de mousse au chocolat et du RR.
2. Par validation croisée à 10 plis, comparez l'AUC de deux modèles logistiques de l'événement CV : (âge, sexe) contre (âge, sexe, PAS, diabète, tabac, cholestérol).

## Exercice 5 ★★★ — Score de propension

Estimez l'effet de l'**activité physique élevée** (contre faible ou modérée) sur l'événement CV :
1. Score de propension selon âge, sexe, IMC, diabète, tabac.
2. Poids stabilisés ; vérifiez leur distribution et tronquez au 1er et 99e percentile.
3. Différences moyennes standardisées avant et après pondération (< 0,1 visé).
4. HR pondéré avec erreur type robuste ; comparez au HR brut et au HR ajusté par Cox classique.
