# J1 — Exercices : R en profondeur

Corrigé : [`corriges/J1-corrige.R`](../corriges/J1-corrige.R).

## Exercice 1 ★ — Fermetures

1. Écrivez `fabrique_seuil(seuil)` qui renvoie une fonction `f(incidence)` indiquant si l'incidence dépasse le seuil.
2. Créez `alerte_grippe` (seuil 180) et `alerte_bronchiolite` (seuil 60) et testez-les sur `c(50, 100, 200)`.

## Exercice 2 ★★ — Mémoïsation

1. Écrivez `memoiser(f)` qui renvoie une version de `f` gardant en cache les résultats déjà calculés (clé : `deparse(list(...))`).
2. Testez-la sur une fonction lente (`Sys.sleep(0.5)`) et mesurez le gain au second appel.

## Exercice 3 ★★ — Tidy evaluation

1. Écrivez `taux_par(df, ..., cas, pt, pour = 1000)` qui groupe par les variables de `...` et calcule le taux `sum(cas) / sum(pt) * pour`, où `cas` et `pt` sont des noms de colonnes non quotés.
2. Testez-la sur `patients.csv` (`cas = evenement_cv`, `pt = delai_suivi_jours / 365.25` préalablement calculé), par région puis par région et sexe.
3. Écrivez `resume_numerique(df, vars)` où `vars` est un vecteur de **chaînes**, qui renvoie moyenne et écart-type de chaque variable.

## Exercice 4 ★★ — Classe S3

1. Créez un constructeur `nouvel_indicateur()` et un validateur `valider_indicateur()` (valeur dans l'IC, IC ordonné).
2. Ajoutez les méthodes `print()`, `format()` et `as.data.frame()`.
3. Écrivez `taux_incidence()` qui renvoie un objet `indicateur`.

## Exercice 5 ★★★ — R6

Créez une classe R6 `FileAlertes` qui :
- stocke des alertes (région, semaine, incidence) dans un data frame privé ;
- a une méthode `ajouter()` chaînable qui refuse les doublons région-semaine ;
- a une méthode `actives(seuil)` qui renvoie les alertes au-dessus du seuil ;
- a un champ actif (`active`) `n` qui renvoie le nombre d'alertes.
