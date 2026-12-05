# J3 — Exercices : modèles de régression

Données : `donnees/patients.csv`. Corrigé : [`corriges/J3-corrige.R`](../corriges/J3-corrige.R).

## Exercice 1 ★ — Régression linéaire simple

1. Ajustez `pas ~ imc`. Interprétez la pente et son IC à 95 %.
2. Représentez le nuage de points avec la droite ajustée.

## Exercice 2 ★★ — Régression linéaire multiple

1. Ajustez la PAS en fonction de l'âge, du sexe, de l'IMC, du diabète, du tabac et de l'activité physique.
2. Mettez `activite_physique` en facteur avec « Faible » comme référence.
3. Présentez les coefficients avec IC dans un tableau (`broom::tidy()`).
4. L'activité physique est-elle globalement associée à la PAS ? (comparez deux modèles avec `anova()`)
5. Examinez les graphiques de diagnostic.

## Exercice 3 ★★ — Régression logistique

1. Créez `hta = pas >= 140`. Ajustez un modèle logistique de l'HTA selon l'âge (par tranches de 10 ans), le sexe, l'IMC et le diabète.
2. Présentez les OR ajustés et leurs IC.
3. Quel est l'OR associé à 10 ans d'âge en plus ? À 5 points d'IMC en plus ?

## Exercice 4 ★★ — Interaction

L'association entre diabète et PAS est-elle modifiée par le sexe ? Ajustez un modèle avec interaction et interprétez.

## Exercice 5 ★★★ — Prédiction et calibration

1. À partir du modèle de l'exercice 3, prédisez la probabilité d'HTA pour chaque patient.
2. Regroupez les patients en déciles de probabilité prédite et comparez la proportion observée d'HTA à la moyenne prédite dans chaque décile. Tracez le graphique de calibration.
3. Calculez l'aire sous la courbe ROC à la main : probabilité qu'un hypertendu tiré au hasard ait une probabilité prédite supérieure à celle d'un non-hypertendu (indice : `wilcox.test()` ou un double `outer()`).
