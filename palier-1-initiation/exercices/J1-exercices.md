# J1 — Exercices : premiers pas

Créez un projet RStudio à la racine du dépôt, puis un script `J1.R`. Corrigé : [`corriges/J1-corrige.R`](../corriges/J1-corrige.R).

## Exercice 1 ★ — Calculatrice

1. Calculez 17 × 23, 2 puissance 16 et la racine carrée de 2 025.
2. Calculez le reste et le quotient entier de la division de 100 par 7.

## Exercice 2 ★ — IMC

Une patiente pèse 68 kg et mesure 1,62 m.

1. Créez les objets `poids` et `taille`, puis `imc`.
2. Arrondissez l'IMC à une décimale.
3. Créez un objet logique `surpoids` qui vaut `TRUE` si l'IMC est supérieur ou égal à 25.

## Exercice 3 ★ — Vecteurs

Voici les cas de rougeole déclarés pendant 8 semaines : 3, 5, 4, 9, 14, 22, 18, 11.

1. Stockez-les dans un vecteur `cas` et les numéros de semaine 1 à 8 dans `semaine`.
2. Calculez le total, la moyenne, le maximum.
3. Quelle semaine a le plus de cas ? (indice : `which.max()`)

   <details><summary>💡 Indice</summary>

   `which.max(cas)` donne la **position** du maximum ; utilisez-la pour indexer `semaine`.

   </details>
   <details><summary>🔑 Solution courte</summary>

   `semaine[which.max(cas)]`

   </details>

4. Quelles semaines ont plus de 10 cas ?
5. Calculez l'évolution d'une semaine à l'autre avec `diff()`.

## Exercice 4 ★★ — Taux d'incidence

Une région de 540 000 habitants a enregistré 1 296 cas de grippe en une semaine.

1. Calculez le taux d'incidence pour 100 000 habitants.
2. Le seuil épidémique est de 180 pour 100 000. Créez un objet logique `epidemie`.
3. Les régions voisines ont eu 2 100, 1 850 et 940 cas pour 1 250 000, 980 000 et 760 000 habitants. Calculez les 3 taux en une seule opération vectorielle.

   <details><summary>💡 Indice</summary>

   Créez un vecteur de cas et un vecteur de populations de même longueur : la division se fait élément par élément.

   </details>
   <details><summary>🔑 Solution courte</summary>

   `c(2100, 1850, 940) / c(1250000, 980000, 760000) * 1e5`

   </details>


## Exercice 5 ★★ — Types et conversions

1. Que renvoient `class(5)`, `class(5L)`, `class("5")`, `class(TRUE)` ?
2. Que donne `c(1, "a", TRUE)` ? Pourquoi ?
3. Que donnent `as.numeric("3.5")`, `as.numeric("trois")`, `as.logical("TRUE")`, `sum(c(TRUE, FALSE, TRUE))` ?

## Exercice 6 ★★★ — Âges et classes

`ages <- c(4, 17, 25, 38, 52, 64, 71, 85, 90, 12)`

1. Combien de personnes ont 65 ans ou plus ? Quelle proportion ?
2. Quelle est la moyenne d'âge des adultes (18 ans ou plus) ?
3. Utilisez `cut()` pour créer des classes `[0,18)`, `[18,65)`, `[65,Inf)`, puis `table()` pour les compter.

   <details><summary>💡 Indice</summary>

   Les bornes vont dans `breaks = c(0, 18, 65, Inf)` ; pour des intervalles fermés à gauche, regardez l'argument `right`.

   </details>
   <details><summary>🔑 Solution courte</summary>

   `table(cut(ages, c(0, 18, 65, Inf), right = FALSE))`

   </details>

4. Lisez l'aide de `cut()` : à quoi sert l'argument `right` ?
