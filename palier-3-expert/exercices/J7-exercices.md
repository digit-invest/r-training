# J7 — Exercices : gros volumes et bases de données

Corrigé : [`corriges/J7-corrige.R`](../corriges/J7-corrige.R). Commencez par exécuter le bloc de simulation des séjours du cours.

## Exercice 1 ★ — SQL et dbplyr
1. Écrivez la base dans un fichier DuckDB.
2. En SQL, puis avec `dplyr`, calculez par établissement le nombre de séjours, la durée moyenne de séjour et la mortalité hospitalière. Gardez les 10 établissements les plus actifs.
3. Affichez la requête SQL produite par `dplyr` avec `show_query()`.

## Exercice 2 ★★ — Indicateurs standardisés
1. Calculez la mortalité hospitalière des infarctus (I21) par établissement, avec le nombre de séjours.
2. Calculez une mortalité **attendue** par établissement à partir des taux par classe d'âge et sexe de l'ensemble des établissements (standardisation indirecte), entièrement dans la base, puis le ratio observé / attendu (SMR).
3. Quels établissements ont un SMR significativement supérieur à 1 (IC exact de Poisson, calculé dans R après `collect()`) ?

## Exercice 3 ★★ — Parquet
1. Écrivez les séjours au format Parquet partitionné par année d'entrée.
2. Comparez la taille sur disque avec un CSV des mêmes données.
3. Mesurez le temps d'une requête limitée à l'année 2024, en Parquet et en CSV (`readr::read_csv()` puis `filter()`).

## Exercice 4 ★★★ — Parcours de soins
Avec une fonction fenêtre exécutée dans DuckDB :
1. Pour chaque patient, numérotez ses séjours dans l'ordre chronologique.
2. Calculez le délai entre deux séjours successifs et la part des réhospitalisations à 30 jours par diagnostic du premier séjour.
3. Ne ramenez dans R que le tableau final, en masquant les cellules de moins de 11 séjours.
