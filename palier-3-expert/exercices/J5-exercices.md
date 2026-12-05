# J5 — Exercices : mise en production

Corrigé : l'application de référence se trouve dans [`projet/app/`](../projet/app/).

## Exercice 1 ★ — Première application

Créez une application Shiny avec un menu de sélection de la région et un graphique de l'incidence hebdomadaire de la grippe (toutes saisons).

## Exercice 2 ★★ — Réactivité

1. Ajoutez un curseur pour le seuil épidémique et une case à cocher « afficher le seuil ».
2. Ajoutez un tableau du nombre de semaines au-dessus du seuil par saison.
3. Placez le filtrage dans un `reactive()` utilisé par les deux sorties.
4. Ajoutez un bouton de téléchargement des données filtrées (`downloadHandler()`).

## Exercice 3 ★★ — Module

Transformez le graphique en module `courbeUI()` / `courbeServer()` et affichez deux régions côte à côte pour les comparer.

## Exercice 4 ★★★ — Tester

1. Placez la logique de calcul dans des fonctions testées avec `testthat`.
2. Testez le serveur avec `shiny::testServer()` : quand `input$region` change, la sortie réactive contient bien la bonne région.

## Exercice 5 ★★★ — Pipeline targets

Écrivez un `_targets.R` qui : lit le fichier de surveillance, nettoie, ajuste le GAM de la journée 4, produit une figure et rend le bulletin Quarto du palier 2. Modifiez une fonction et vérifiez avec `tar_outdated()` que seules les cibles concernées sont recalculées.
