# J1 — Exercices : nettoyer et restructurer

Corrigé : [`corriges/J1-corrige.R`](../corriges/J1-corrige.R).

## Exercice 1 ★ — Nettoyer la liste linéaire

Importez `donnees/epidemie_gastro.csv`.

1. Affichez les modalités de `sexe`. Harmonisez-les en `F` / `H`.
2. Repérez les âges impossibles et remplacez-les par `NA`. Combien de corrections ?
3. Convertissez `date_heure_debut` en date-heure, puis calculez la durée d'incubation en heures (repas : 14/06/2025 à 12 h 30).
4. Les cas ont-ils tous une date de début ? Les non-malades en ont-ils une ?

## Exercice 2 ★★ — Symptômes

La colonne `symptomes` contient des symptômes séparés par `;`.

1. Créez les indicatrices `diarrhee`, `vomissements`, `fievre` avec `str_detect()`.
2. Calculez la fréquence de chaque symptôme chez les malades.
3. Variante : utilisez `separate_longer_delim()` pour obtenir une ligne par symptôme, puis comptez.

## Exercice 3 ★★ — Format long

Importez `donnees/essai_hta.csv`.

1. Passez en format long : une ligne par patient et par visite (colonnes `mois`, `pas`).
2. Calculez la PAS moyenne par bras et par mois, puis remettez en format large (une colonne par mois).
3. Combien de mesures sont manquantes à chaque visite ?

## Exercice 4 ★★ — Jointures et contrôle qualité

1. Créez une table `centres` avec les colonnes `centre` (C01 à C10, volontairement incomplète) et `ville`.
2. Joignez-la à l'essai avec `left_join()` : combien de patients n'ont pas de ville ?
3. Retrouvez ces patients avec `anti_join()`. Quels centres manquent ?

## Exercice 5 ★★★ — Variation de PAS

1. À partir du format long, calculez pour chaque patient la variation de PAS entre M0 et M12.
2. Comparez la variation moyenne entre les bras (test t).
3. Tracez l'évolution moyenne de la PAS par bras avec des barres d'erreur (moyenne ± 1,96 × erreur type).
