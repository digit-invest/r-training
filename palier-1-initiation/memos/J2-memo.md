# Mémo J2 — Structures et import

| Je veux… | J'écris… |
|---|---|
| Un facteur ordonné | `factor(x, levels = c("Jamais", "Ancien", "Actuel"))` |
| Les niveaux | `levels(f)` · `table(f)` |
| Une liste | `list(nom = "Cohorte", n = 800)` · `l$nom` · `l[["nom"]]` |
| Un data frame | `data.frame(id = 1:3, age = c(34, 71, 52))` |
| Dimensions | `dim(df)` · `nrow(df)` · `ncol(df)` · `names(df)` |
| Une colonne | `df$age` |
| Lignes et colonnes | `df[lignes, colonnes]` · `df[df$age > 50, c("id", "age")]` |
| Ajouter une colonne | `df$senior <- df$age >= 65` |
| Repérer les NA | `is.na(x)` · `sum(is.na(x))` · `colSums(is.na(df))` |
| Ignorer les NA | `mean(x, na.rm = TRUE)` |
| Installer / charger | `install.packages("readr")` (une fois) · `library(readr)` (chaque session) |
| Lire un CSV | `read_csv("donnees/f.csv")` · `read_csv2()` si `;` et virgule décimale |
| Lire Excel / SAS / Stata | `readxl::read_excel()` · `haven::read_sas()` · `haven::read_dta()` |
| Explorer | `head()` · `str()` · `summary()` · `glimpse()` |
| Tableau de fréquences | `table(x, useNA = "ifany")` · `prop.table(table(x))` |
| Exporter | `write_csv()` · `write_csv2()` (Excel FR) · `saveRDS()` · `writexl::write_xlsx()` |

**Chemins** : relatifs au projet, `here::here("donnees", "patients.csv")`.

**Piège** : `NA == NA` vaut `NA` → toujours `is.na()`.
