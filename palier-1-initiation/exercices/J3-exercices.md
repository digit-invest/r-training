# J3 — Exercices : manipuler avec dplyr

Chargez `dplyr` et `readr`, importez `donnees/patients.csv` et `donnees/regions.csv`.
Corrigé : [`corriges/J3-corrige.R`](../corriges/J3-corrige.R).

## Exercice 1 ★ — filter et select

1. Gardez les femmes de 70 ans ou plus. Combien sont-elles ?
2. Gardez les patients des régions Est ou Ouest dont la PAS est d'au moins 140 mmHg.
3. Gardez uniquement les colonnes `id_patient`, `age`, `imc` et toutes celles qui contiennent `"suivi"`.
4. Retirez les lignes dont l'IMC est manquant.

## Exercice 2 ★ — mutate et case_when

1. Créez `classe_imc` : « Maigreur » (< 18,5), « Normal » (< 25), « Surpoids » (< 30), « Obésité » (≥ 30), NA si l'IMC est manquant.

   <details><summary>💡 Indice</summary>

   Dans `case_when()`, placez d'abord la condition `is.na(imc) ~ NA_character_`, puis les seuils du plus petit au plus grand.

   </details>
   <details><summary>🔑 Solution courte</summary>

   Voir l'exercice 2 du corrigé : `mutate(classe_imc = case_when(is.na(imc) ~ NA_character_, imc < 18.5 ~ "Maigreur", ...))`

   </details>

2. Créez `hta_grade` : « Normale » (< 140), « Grade 1 » (< 160), « Grade 2 » (< 180), « Grade 3 » (≥ 180).
3. Comptez les patients par `classe_imc`.

## Exercice 3 ★★ — Résumés par groupe

1. Par sexe : effectif, âge moyen, PAS moyenne, pourcentage de diabétiques.
2. Par région et sexe : nombre d'événements cardiovasculaires et taux pour 1 000 personnes-années. Triez par taux décroissant.

   <details><summary>💡 Indice</summary>

   Les personnes-années sont la somme de `delai_suivi_jours / 365.25` ; calculez événements et personnes-années dans `summarise()`, puis le taux dans un `mutate()`.

   </details>
   <details><summary>🔑 Solution courte</summary>

   `group_by(region, sexe) |> summarise(evt = sum(evenement_cv), pa = sum(delai_suivi_jours) / 365.25) |> mutate(taux = 1000 * evt / pa) |> arrange(desc(taux))`

   </details>

3. Par statut tabagique (sans les NA) : proportion d'événements CV.

## Exercice 4 ★★ — Jointure

1. Comptez les patients inclus par région, joignez `regions.csv` et calculez le nombre d'inclus pour 100 000 habitants.
2. Quelle région est la plus représentée par rapport à sa population ?

## Exercice 5 ★★★ — Surveillance de la grippe

Importez `donnees/surveillance_grippe.csv`.

1. Calculez l'incidence hebdomadaire pour 100 000 habitants dans chaque région.
2. Pour chaque saison et chaque région, trouvez la semaine du pic et l'incidence au pic (indice : `slice_max()`).

   <details><summary>💡 Indice</summary>

   Groupez par saison et région, puis `slice_max(incidence, n = 1)` garde la ligne du maximum dans chaque groupe.

   </details>
   <details><summary>🔑 Solution courte</summary>

   `group_by(saison, region) |> slice_max(incidence, n = 1, with_ties = FALSE)`

   </details>

3. Pour chaque saison, calculez le nombre total de cas au niveau national et le taux d'attaque cumulé pour 100 000.
4. Combien de semaines par saison la région Nord a-t-elle dépassé 200 cas pour 100 000 ?
