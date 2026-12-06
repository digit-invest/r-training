# Accessibilité des supports

## Grille appliquée

| Critère | Mise en œuvre | Vérification |
|---|---|---|
| Texte alternatif de chaque figure | option `fig-alt` dans tous les blocs qui produisent un graphique | `Rscript outils/verifier_accessibilite.R` (également en CI) |
| Couleurs lisibles par les personnes daltoniennes | palettes `viridis`, ColorBrewer (`Set2`, `YlOrRd`, `Reds`), jamais rouge contre vert | script de vérification + relecture |
| L'information ne repose pas sur la couleur seule | étiquettes de valeurs, formes ou types de ligne en complément (tirets pour les seuils) | relecture |
| Taille de police | `theme_minimal(base_size = 13 ou 14)` dans les figures de cours ; diapositives au thème commun (`outils/diapositives/sobre.scss`, texte de base 32 px pour 1280 × 720) ; une diapositive dense passe en `{.smaller}` plutôt que de réduire tout le thème | relecture |
| Contraste du texte | thèmes Quarto par défaut (contraste AA) | outil du navigateur (Lighthouse) |
| Structure | titres hiérarchisés, tableaux avec en-têtes, liens explicites | relecture |
| Formats | supports HTML (lecteurs d'écran, zoom), mémos d'une page imprimables | — |

## Simuler le daltonisme

```r
# install.packages("colorblindr")  # depuis GitHub : clauswilke/colorblindr
colorblindr::cvd_grid(mon_graphique)
```

Ou, sans package : `colorspace::deutan()` / `protan()` / `tritan()` appliqués à une palette.

## Participants en situation de handicap

- Envoyer les supports **avant** la séance (lecture préalable, agrandissement)
- RStudio : *Tools → Global Options → Accessibility* (lecteur d'écran, réduction des animations)
- Prévoir des temps d'exercices plus longs et des pauses supplémentaires si besoin
- Contact référent handicap de l'organisme de formation à indiquer dans la convocation
