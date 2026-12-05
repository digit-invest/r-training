# episurv

Package pédagogique de la formation R (palier 3) : indicateurs pour la surveillance épidémiologique.

```r
# Depuis la racine du dépôt r-training
devtools::install("palier-3-expert/projet/package-episurv")
library(episurv)
taux_incidence(342, 1250000)
risque_relatif(62, 11, 31, 136)
```

Développement : `devtools::document()`, `devtools::test()`, `devtools::check()`.
