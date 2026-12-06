# J4 — Exercices : visualiser avec ggplot2

Corrigé : [`corriges/J4-corrige.R`](../corriges/J4-corrige.R).

## Exercice 1 ★ — Distributions

1. Histogramme de la PAS avec des classes de 5 mmHg.
2. Même histogramme, séparé par sexe avec `facet_wrap()`.
3. Densités de l'IMC superposées selon le statut diabétique (`fill = factor(diabete)`, `alpha = 0.4`).

## Exercice 2 ★ — Comparaisons

1. Boîtes à moustaches de l'âge par région.
2. Diagramme en barres du nombre de patients par statut tabagique, rempli selon le sexe, en barres côte à côte.
3. Même graphique en proportions (`position = "fill"`). Que montre-t-il ?

## Exercice 3 ★★ — Relations

1. Nuage de points PAS en fonction de l'âge, coloré par diabète, avec une droite de régression par groupe.
2. Ajoutez un titre, des titres d'axes avec unités et le thème `theme_bw()`.

## Exercice 4 ★★ — Indicateurs par groupe

1. Calculez le pourcentage de diabétiques par région et représentez-le en barres horizontales triées (indice : `reorder()` et `coord_flip()` ou `aes(y = ...)`).

   <details><summary>💡 Indice</summary>

   Calculez d'abord le tableau avec `summarise()`, puis utilisez `geom_col()` (valeurs déjà calculées) et non `geom_bar()`.

   </details>
   <details><summary>🔑 Solution courte</summary>

   `ggplot(tab, aes(x = pct, y = reorder(region, pct))) + geom_col()`

   </details>

2. Ajoutez les valeurs au bout des barres avec `geom_text()`.

## Exercice 5 ★★★ — Courbes de surveillance

Avec `surveillance_grippe.csv` :

1. Tracez l'incidence hebdomadaire pour 100 000 habitants en fonction du rang de la semaine dans la saison (semaine 40 = 1), une courbe par saison, une facette par région.

   <details><summary>💡 Indice</summary>

   Le rang se calcule avec `ifelse(semaine >= 40, semaine - 39, semaine + 13)`. Une courbe par saison : `colour = saison` ; une facette par région : `facet_wrap(~ region)`.

   </details>
   <details><summary>🔑 Solution courte</summary>

   Voir l'exercice 5 du corrigé.

   </details>

2. Ajoutez une ligne horizontale pointillée au seuil épidémique de 180 pour 100 000.
3. Utilisez la palette `scale_colour_viridis_d()` et exportez le graphique en PNG (20 × 12 cm, 300 dpi).
