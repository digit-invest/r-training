# J2 — Exercices : structures et import

Corrigé : [`corriges/J2-corrige.R`](../corriges/J2-corrige.R).

## Exercice 1 ★ — Facteurs

`gravite <- c("modéré", "sévère", "léger", "léger", "modéré", "sévère", "léger")`

1. Transformez `gravite` en facteur avec les niveaux dans l'ordre léger < modéré < sévère.
2. Comptez les effectifs de chaque niveau.
3. Que se passe-t-il si vous ajoutez la valeur `"critique"` sans la déclarer dans `levels` ?

## Exercice 2 ★ — Data frame à la main

1. Créez un data frame `cas` de 5 lignes avec les colonnes `id` (1 à 5), `age` (12, 45, 67, 33, 80), `sexe` (F, H, H, F, F) et `vaccine` (TRUE, FALSE, FALSE, TRUE, TRUE).
2. Affichez l'âge du 3e cas.
3. Sélectionnez les cas vaccinés.
4. Calculez l'âge moyen des cas non vaccinés.
5. Ajoutez une colonne `senior` (65 ans ou plus).

## Exercice 3 ★★ — Import de la cohorte

1. Importez `donnees/patients.csv` avec `readr::read_csv()` dans un objet `patients`.
2. Combien de lignes et de colonnes ?
3. Quel est le type de la colonne `date_inclusion` ?
4. Combien de valeurs manquantes par colonne ? (indice : `colSums(is.na(patients))`)

   <details><summary>💡 Indice</summary>

   `is.na()` appliqué à un data frame renvoie un tableau de `TRUE` / `FALSE` ; `colSums()` additionne chaque colonne.

   </details>
   <details><summary>🔑 Solution courte</summary>

   `colSums(is.na(patients))`

   </details>


## Exercice 4 ★★ — Exploration

1. Donnez le résumé (`summary()`) de l'âge, de l'IMC et de la PAS.
2. Quelle est la répartition des patients par région (effectifs et pourcentages) ?
3. Croisez le sexe et le statut tabagique.
4. Transformez `tabac` en facteur avec les niveaux Jamais, Ancien, Actuel et refaites le tableau.

   <details><summary>💡 Indice</summary>

   Utilisez `factor(x, levels = c(...))` et réaffectez le résultat dans la colonne avec `patients$tabac <- ...`.

   </details>
   <details><summary>🔑 Solution courte</summary>

   `patients$tabac <- factor(patients$tabac, levels = c("Jamais", "Ancien", "Actuel"))`

   </details>


## Exercice 5 ★★★ — Sous-ensembles en R de base

1. Quel est l'âge moyen des patients diabétiques ? Des non-diabétiques ?
2. Combien de patients de la région Centre ont une PAS d'au moins 160 mmHg ?

   <details><summary>💡 Indice</summary>

   Combinez deux conditions avec `&`, puis comptez les `TRUE` avec `sum()`.

   </details>
   <details><summary>🔑 Solution courte</summary>

   `sum(patients$region == "Centre" & patients$pas >= 160)`

   </details>

3. Quelle proportion de patients a eu un événement cardiovasculaire ? Et parmi les fumeurs actuels ?
4. Enregistrez dans `resultats/fumeurs.csv` le sous-ensemble des fumeurs actuels (créez le dossier avec `dir.create()`).
