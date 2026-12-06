# Mémo J3 — dplyr

```r
library(dplyr)
donnees |>                         # « puis » (Ctrl + Maj + M)
  filter(age >= 65, sexe == "F") |>
  mutate(obese = imc >= 30) |>
  group_by(region) |>
  summarise(n = n(), age_moyen = mean(age, na.rm = TRUE)) |>
  arrange(desc(n))
```

| Verbe | Rôle | Exemple |
|---|---|---|
| `filter()` | garder des lignes | `filter(region %in% c("Nord", "Sud"), !is.na(imc))` |
| `select()` | garder des colonnes | `select(id, age, starts_with("pas"))` · `select(-region)` |
| `mutate()` | créer / modifier | `mutate(pa = delai_suivi_jours / 365.25)` |
| `case_when()` | recoder en classes | `case_when(age < 45 ~ "<45", age < 65 ~ "45-64", TRUE ~ "65+")` |
| `arrange()` | trier | `arrange(region, desc(pas))` |
| `summarise()` | résumer | `summarise(n = n(), moy = mean(pas))` |
| `group_by()` | par groupe | `group_by(region, sexe)` |
| `count()` | compter | `count(sexe, tabac)` |
| `slice_max()` | ligne(s) du maximum | `slice_max(incidence, n = 1)` |
| `left_join()` | ajouter les colonnes d'une autre table | `left_join(regions, by = "region")` |
| `rename()` | renommer | `rename(age_ans = age)` |
| `distinct()` | dédoublonner | `distinct(id, .keep_all = TRUE)` |

**Fonctions de résumé** : `n()` · `sum()` · `mean()` · `median()` · `sd()` · `min()` · `max()` · `n_distinct()` · `first()`

**Taux par groupe** : `summarise(evt = sum(evenement), pa = sum(pa)) |> mutate(taux = 1000 * evt / pa)`

**Pièges** : `==` et non `=` dans `filter()` · `case_when()` : la première condition vraie gagne · après `group_by()` + `summarise()` à deux variables, ajouter `.groups = "drop"`.
