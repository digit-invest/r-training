# Mémo J1 — Premiers pas

| Je veux… | J'écris… |
|---|---|
| Créer un objet | `x <- 5` (Alt + -) |
| Exécuter la ligne courante | **Ctrl + Entrée** (Cmd + Entrée sur Mac) |
| Créer un vecteur | `c(12, 25, 40)` · `1:10` · `seq(0, 100, by = 10)` · `rep("A", 3)` |
| Connaître le type | `class(x)` · `is.numeric(x)` · `str(x)` |
| Convertir | `as.numeric("3.5")` · `as.character(12)` · `as.integer(3.9)` |
| Élément n° 3 | `x[3]` |
| Éléments selon une condition | `x[x > 10]` |
| Position du maximum | `which.max(x)` |
| Résumer | `sum()` `mean()` `median()` `min()` `max()` `length()` `round(x, 1)` |
| Comparer | `==` `!=` `<` `>` `<=` `>=` · `%in%` |
| Combiner des conditions | `&` (et) · `|` (ou) · `!` (non) |
| Taux pour 100 000 | `cas / population * 1e5` |
| Obtenir de l'aide | `?mean` · `help("round")` · `??incidence` |
| Commenter | `# texte ignoré par R` |

**Types** : `numeric` (3.5) · `integer` (3L) · `character` ("grippe") · `logical` (TRUE / FALSE)

**Règles** : un projet RStudio par analyse · noms en `snake_case` · R est sensible à la casse (`imc` ≠ `IMC`) · `TRUE` vaut 1 et `FALSE` vaut 0 dans un calcul.

**Erreur fréquente** : `+` en début de ligne dans la console = parenthèse ou guillemet non fermé → **Échap**.
