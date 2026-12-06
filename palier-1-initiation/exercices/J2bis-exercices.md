# J2 bis — Exercices : importer les fichiers du monde réel

Fichiers dans `donnees/formats/`. Corrigé : [`corriges/J2bis-corrige.R`](../corriges/J2bis-corrige.R).

## Exercice 1 ★ — Excel
1. Listez les onglets de `passages_urgences.xlsx` et lisez l'onglet « Notes ».
2. Lisez les données en sautant les lignes de titre, puis convertissez les dates et les nombres.
3. Calculez la part (%) des passages pour bronchiolite parmi tous les passages, par département et par semaine. Quelle semaine atteint le pic dans chaque département ?

## Exercice 2 ★★ — CSV à la française
1. Lisez `indicateurs_departements.csv` en gérant le séparateur, la virgule décimale, l'encodage et la valeur « n.d. ».
2. Nettoyez les noms de colonnes.
3. Quel département a le taux de vaccination le plus bas ? Lequel a une valeur manquante ?

## Exercice 3 ★★ — Enquête Stata
1. Lisez `enquete_sante.dta`. Affichez l'étiquette de chaque variable.
2. Convertissez les variables étiquetées en facteurs ; traitez « Ne sait pas » comme une valeur manquante.
3. Calculez la proportion de renoncement aux soins selon l'état de santé perçu.
4. Vérifiez que la lecture du fichier SPSS (`.sav`) donne le même résultat.

## Exercice 4 ★★ — Exporter
Exportez dans un même fichier Excel (`writexl`) deux onglets : le tableau de l'exercice 1 (pic par département) et celui de l'exercice 3.

## Exercice 5 ★★★ — Données ouvertes réelles (connexion internet nécessaire)
1. Exécutez `donnees/ouvertes/telecharger_donnees_ouvertes.R`.
2. Inspectez le fichier téléchargé avec `readLines(n = 5)` : séparateur, ligne de titre, format de la semaine (`AAAASS`).
3. Importez-le, convertissez la semaine en date (lundi de la semaine ISO : `as.Date(paste0(annee, "-W", semaine, "-1"), "%Y-W%W-%u")` ou `ISOweek::ISOweek2date()`).
4. Tracez l'incidence nationale des dix dernières saisons et citez la source sous le graphique.
