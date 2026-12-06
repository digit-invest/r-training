# Mémo J4 — ggplot2

```r
ggplot(donnees, aes(x = age, y = pas, colour = sexe)) +
  geom_point(alpha = 0.4) +
  geom_smooth(method = "lm") +
  facet_wrap(~ region) +
  labs(title = "Titre qui dit le message", x = "Âge (années)", y = "PAS (mmHg)",
       colour = "Sexe", caption = "Source : …") +
  theme_minimal()
```

| Je veux montrer… | geom |
|---|---|
| la distribution d'une variable quantitative | `geom_histogram(binwidth = 5)` · `geom_density()` |
| une variable qualitative | `geom_bar()` (compte) · `geom_col()` (valeurs déjà calculées) |
| une quantitative selon des groupes | `geom_boxplot()` · `geom_violin()` |
| deux quantitatives | `geom_point()` + `geom_smooth()` |
| une évolution | `geom_line()` |
| un seuil | `geom_hline(yintercept = 180, linetype = "dashed")` |
| des valeurs | `geom_text(aes(label = valeur))` |

| Réglage | Code |
|---|---|
| Barres côte à côte / proportions | `position = "dodge"` · `position = "fill"` |
| Un panneau par groupe | `facet_wrap(~ var)` · `facet_grid(lignes ~ colonnes)` |
| Couleurs lisibles | `scale_fill_brewer(palette = "Set2")` · `scale_colour_viridis_d()` |
| Couleurs choisies | `scale_fill_manual(values = c(F = "#E69F00", H = "#56B4E9"))` |
| Trier des barres | `aes(x = reorder(region, valeur))` |
| Barres horizontales | `aes(y = categorie)` ou `coord_flip()` |
| Thème | `theme_minimal()` · `theme_bw()` · `theme(legend.position = "bottom")` |
| Exporter | `ggsave("figures/f.png", g, width = 20, height = 12, units = "cm", dpi = 300)` |

**Rappel** : dans ggplot on ajoute les couches avec `+`, pas avec `|>`. Une variable dans `aes()` ; une couleur fixe hors de `aes()`.
