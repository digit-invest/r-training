# J6 — Exercices : cartographie et données manquantes

Corrigé : [`corriges/J6-corrige.R`](../corriges/J6-corrige.R).

## Partie A — Cartographie

### Exercice 1 ★ — Premier fond de carte
1. Lisez `donnees/regions.gpkg`. Quel est son système de coordonnées ? Quelle est la superficie de chaque région ?
2. Tracez la carte des régions avec leur nom.
3. Transformez la carte en WGS 84 (EPSG:4326) et affichez les coordonnées du centre de la région Centre.

### Exercice 2 ★★ — Carte des taux standardisés
1. Reprenez les taux d'incidence des événements CV **standardisés sur l'âge** par région (exercice 2 du J4).
2. Cartographiez-les en choroplèthe, avec une palette séquentielle, un titre, une source et la valeur dans chaque région.
3. Placez côte à côte la carte des taux bruts et celle des taux standardisés (`patchwork`), avec la même échelle de couleurs. Qu'observez-vous ?

### Exercice 3 ★★ — Grippe : petits multiples
1. Calculez l'incidence grippale au pic de chaque saison et de chaque région.
2. Réalisez une carte par saison avec des classes communes (méthode de Jenks, 4 classes).
3. Ajoutez des cercles proportionnels au nombre total de cas sur une carte de la saison 2024-2025.

### Exercice 4 ★★★ — Précision des taux
Ajoutez à la carte de l'exercice 2 les intervalles de confiance des taux dans les étiquettes, et indiquez visuellement (contour épais) les régions dont l'IC ne contient pas le taux global.

## Partie B — Données manquantes

### Exercice 5 ★ — Décrire
1. Pourcentage de valeurs manquantes par variable dans `patients.csv`.
2. Motifs de données manquantes avec `mice::md.pattern()`.
3. Combien de patients sont exclus d'un modèle incluant l'IMC, le cholestérol et le tabac ?

### Exercice 6 ★★ — Explorer le mécanisme
1. Comparez l'âge, le sexe, le diabète et la survenue d'un événement CV entre les patients avec et sans cholestérol renseigné.
2. Modélisez la probabilité que le cholestérol manque. Le mécanisme est-il compatible avec MCAR ?

### Exercice 7 ★★★ — Imputation multiple
1. Imputez l'IMC, le cholestérol et le tabac (m = 20) en incluant l'indicateur d'événement et le log du temps de suivi.
2. Vérifiez la convergence et la distribution des valeurs imputées.
3. Ajustez une régression logistique de l'événement CV (âge, sexe, PAS, diabète, cholestérol, tabac, IMC) sur chaque jeu et combinez.
4. Comparez les OR et leurs IC avec l'analyse en cas complets. Quelle estimation est la plus fiable et pourquoi ?
5. Quelle est la moyenne du cholestérol en cas complets et après imputation ? Expliquez la différence.
