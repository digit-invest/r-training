# J4 — Exercices : méthodes épidémiologiques

Corrigé : [`corriges/J4-corrige.R`](../corriges/J4-corrige.R).

## Exercice 1 ★ — Taux standardisés

Avec `surveillance_grippe.csv` et `regions.csv` : on suppose que les plus de 65 ans ont un risque relatif de 0,6 par rapport aux moins de 65 ans.

1. Calculez le taux d'attaque brut de la saison 2024-2025 par région.
2. Pourquoi la comparaison directe des taux bruts peut-elle être trompeuse ? Quelle information de `regions.csv` est pertinente ?

## Exercice 2 ★★ — Standardisation directe

Dans la cohorte `patients.csv` :

1. Calculez par région et classe d'âge (`<45`, `45-64`, `65-74`, `75+`) le nombre d'événements CV et les personnes-années.
2. Calculez le taux brut et le taux standardisé sur l'âge (population de référence : la structure en personnes-années de la cohorte entière) pour 1 000 PA.
3. Le classement des régions change-t-il ?

## Exercice 3 ★★ — Investigation d'épidémie

1. Tracez la courbe épidémique par tranche de 4 heures.
2. Calculez l'incubation médiane et l'étendue.
3. Pour chaque aliment, calculez le taux d'attaque chez les exposés et non-exposés, le RR et son IC (réutilisez la fonction du J2).
4. Confirmez avec une régression logistique multivariée incluant tous les aliments.

## Exercice 4 ★★ — Kaplan-Meier

1. Estimez la survie sans événement CV à 1, 3 et 5 ans dans la cohorte.
2. Comparez les courbes selon le diabète (graphique et log-rank).
3. Tracez les courbes avec `ggplot2` à partir de `broom::tidy()`.

## Exercice 5 ★★★ — Modèle de Cox

1. Ajustez un modèle de Cox avec l'âge, le sexe, le tabac, la PAS (par 10 mmHg), le diabète, le cholestérol et l'activité physique.
2. Présentez les HR et leurs IC à 95 %.
3. Vérifiez l'hypothèse des risques proportionnels.
4. Comparez le HR du tabac actuel non ajusté et ajusté : que concluez-vous ?
