# J2 — Exercices : performance

Corrigé : [`corriges/J2-corrige.R`](../corriges/J2-corrige.R).

## Exercice 1 ★ — Mesurer

Comparez avec `bench::mark()` trois façons de calculer la moyenne mobile sur 3 semaines d'un vecteur de 10 000 comptages : boucle `for`, `stats::filter()`, et `data.table::frollmean()`. Vérifiez que les résultats sont identiques.

## Exercice 2 ★★ — Optimiser un code lent

Le code suivant calcule, pour chaque patient, le nombre de patients de la même région plus âgés que lui :

```r
plus_ages <- function(df) {
  res <- c()
  for (i in 1:nrow(df)) {
    n <- 0
    for (j in 1:nrow(df)) {
      if (df$region[j] == df$region[i] && df$age[j] > df$age[i]) n <- n + 1
    }
    res <- c(res, n)
  }
  res
}
```

1. Mesurez son temps sur `patients.csv`.
2. Proposez une version vectorisée (indice : `rank()` par groupe ou `outer()`).
3. Comparez les temps et vérifiez l'égalité des résultats.

## Exercice 3 ★★ — data.table

Avec `surveillance_grippe.csv` lu par `fread()` :

1. Ajoutez par référence l'incidence et le rang de la semaine.
2. Calculez par saison et région : total, pic, semaine du pic.
3. Calculez l'incidence cumulée au fil de la saison (`cumsum` par groupe).
4. Simulez un fichier de 5 millions de lignes (régions × semaines × communes) et comparez une agrégation `dplyr` et `data.table`.

## Exercice 4 ★★★ — Bootstrap parallèle

1. Écrivez une fonction qui estime par bootstrap (B = 2 000) l'IC du hazard ratio du diabète dans un modèle de Cox simple.
2. Parallélisez-la avec `parallel::mclapply()` (ou `future.apply` / `furrr` sous Windows) avec une graine reproductible (`RNGkind("L'Ecuyer-CMRG")`).
3. Comparez le temps et l'IC avec l'IC analytique de `coxph()`.

## Exercice 5 ★★★ — Rcpp

Écrivez en C++ une fonction `serie_alerte(incidence, seuil, k)` qui renvoie, pour chaque semaine, `TRUE` si l'incidence dépasse le seuil depuis au moins `k` semaines consécutives. Comparez avec une version R.
