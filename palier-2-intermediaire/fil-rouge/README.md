# Fil rouge du palier 2 — Bulletin de surveillance automatisé

Chaque jour de la semaine ajoute une brique au même livrable : un **bulletin hebdomadaire de surveillance des syndromes grippaux**, produit automatiquement pour chacune des 5 régions par une seule commande.
Le fil rouge est optionnel : il remplace ou complète les exercices ★★★ de chaque jour (environ 45 minutes par jour), puis le projet du J5 le termine.

**Données** : `donnees/surveillance_grippe.csv`, `donnees/regions.csv`
**Corrigé** : [`corrige/`](corrige/) (fonctions, bulletin Quarto paramétré, script de production)

## Organisation attendue

```
fil-rouge/
├── R/fonctions.R        # toutes les fonctions (J1 à J4)
├── bulletin.qmd         # le rapport paramétré (J5)
└── produire.R           # produit les 5 bulletins (J5)
```

## J1 — Préparer les données
Écrire dans `R/fonctions.R` une fonction `preparer_grippe(chemin_grippe, chemin_regions)` qui :
- importe les deux fichiers et les joint ;
- calcule l'incidence pour 100 000 habitants ;
- crée une vraie date (le lundi de la semaine) et le rang de la semaine dans la saison (semaine 40 = 1) ;
- vérifie qu'il n'y a ni doublon région × saison × semaine, ni comptage négatif (`stopifnot()`).

## J2 — Écrire les indicateurs
Ajouter :
- `incidence_ic(cas, population)` : incidence pour 100 000 et IC exact de Poisson ;
- `indicateurs_semaine(donnees, region, saison, semaine)` : incidence de la semaine et son IC, variation par rapport à la semaine précédente (%), statut (« sous le seuil », « épidémique ») selon un seuil passé en argument ;
- `tableau_regions(donnees, saison, semaine)` : les indicateurs de toutes les régions, avec `purrr::map()`.

## J3 — Comparer aux saisons précédentes
Ajouter `comparer_saisons(donnees, region, saison)` qui ajuste un modèle de Poisson des cas hebdomadaires avec la saison et un polynôme du rang de la semaine (offset : log de la population) et renvoie le rapport de taux de la saison étudiée par rapport aux précédentes, avec son IC.

## J4 — Indicateurs épidémiologiques
Ajouter :
- `resume_saison(donnees, region, saison)` : taux d'attaque cumulé, semaine et incidence du pic, nombre de semaines au-dessus du seuil, date de début de l'épidémie (deux semaines consécutives au-dessus du seuil) ;
- `courbe_saison(donnees, region, saison, seuil)` : le graphique de la saison comparée aux précédentes.

## J5 — Le bulletin
- `bulletin.qmd` : paramètres `region`, `saison`, `semaine`, `seuil` ; points clés en texte dynamique ; courbe ; tableau des régions ; comparaison aux saisons précédentes ; note méthodologique ; date de production.
- `produire.R` : produit les 5 bulletins HTML de la dernière semaine disponible dans un dossier `bulletins/`.

## Grille d'évaluation (sur 20)

| Critère | Points |
|---|---|
| `produire.R` génère les 5 bulletins sans erreur à partir des données brutes | 5 |
| Fonctions correctes, documentées en commentaire, avec vérifications | 4 |
| Indicateurs justes (IC, variation, pic, début d'épidémie) | 4 |
| Modèle de comparaison correctement spécifié et interprété | 3 |
| Bulletin lisible : texte dynamique, graphique, tableau, méthodes | 3 |
| Organisation du projet et lisibilité du code | 1 |
