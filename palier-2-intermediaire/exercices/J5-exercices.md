# J5 — Exercices : rapports reproductibles

Corrigé : [`corriges/J5-corrige.qmd`](../corriges/J5-corrige.qmd).

## Exercice 1 ★ — Premier document

1. Créez `rapport_cohorte.qmd` au format HTML, avec titre, auteur, date du jour et langue française.
2. Ajoutez un bloc qui importe `patients.csv` (sans afficher les messages).
3. Écrivez une phrase dont les nombres sont calculés : effectif, âge moyen, pourcentage de femmes.

## Exercice 2 ★★ — Tableaux et figures

1. Ajoutez un tableau descriptif par sexe avec `knitr::kable()`, avec une légende.
2. Ajoutez une figure avec légende et étiquette `fig-`, et faites-y référence dans le texte avec `@fig-...`.
3. Masquez tout le code par défaut (`execute: echo: false`).

## Exercice 3 ★★ — Rapport paramétré

1. Ajoutez un paramètre `region` (valeur par défaut « Nord ») et filtrez les données en conséquence.
2. Écrivez un script `produire_rapports.R` qui génère un rapport par région avec `quarto::quarto_render()`.

## Exercice 4 ★★★ — Export Word

1. Ajoutez le format `docx` dans l'en-tête et rendez les deux formats.
2. Quelles options ou quels packages faut-il pour que les tableaux soient beaux dans Word ? (essayez `flextable`)
