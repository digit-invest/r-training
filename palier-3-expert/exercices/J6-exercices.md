# J6 — Exercices : maladies transmissibles et détection d'épidémies

Corrigé : [`corriges/J6-corrige.R`](../corriges/J6-corrige.R).

## Partie A — Transmission

### Exercice 1 ★★ — Estimer Rt
Avec `donnees/epidemie_respiratoire.csv` :
1. Estimez Rt avec `EpiEstim` (intervalle sériel de moyenne 4,5 jours et d'écart-type 2,1 jours), fenêtres de 7 jours.
2. À quelle date l'estimation passe-t-elle sous 1 ? Avec combien de jours de retard par rapport au changement réel (jour 35) ?
3. Refaites l'estimation avec des fenêtres de 3 et de 14 jours. Quel compromis observez-vous entre réactivité et précision ?

### Exercice 2 ★★ — Sensibilité à l'intervalle sériel
Estimez Rt avec des intervalles sériels de moyenne 3, 4,5 et 6 jours. Comment le Rt estimé en phase de croissance varie-t-il ? Pourquoi ?

### Exercice 3 ★★★ — SEIR et calibration
1. Simulez un SEIR (incubation 2 jours, contagiosité 2,5 jours : le temps de génération moyen, 4,5 jours, est alors cohérent avec l'intervalle sériel) dans une population de 1 million d'habitants avec R₀ = 2,2, et des mesures au jour 35 qui réduisent la transmission de 61 % (Rt ≈ 0,85).
2. Calculez l'incidence quotidienne simulée (nouveaux passages de E vers I) et superposez-la aux cas observés.
3. Estimez par moindres carrés (`optim()`) le paramètre β avant les mesures, en ajustant les 30 premiers jours. Comparez le R₀ estimé à la valeur simulée.

## Partie B — Détection

### Exercice 4 ★★ — Seuil de Serfling
Avec `donnees/surveillance_salmonellose.csv` :
1. Ajustez un modèle de Serfling sur 2018-2020 et calculez le seuil pour 2021-2024.
2. Comparez un modèle à 1 et à 2 paires d'harmoniques (AIC sur un modèle de Poisson, ou graphique).
3. Calculez sensibilité, spécificité et nombre de fausses alertes par an.

### Exercice 5 ★★ — Farrington
1. Appliquez `farringtonFlexible()` sur 2021-2024 avec `alpha` = 0,001, 0,01 et 0,05.
2. Pour chaque valeur, calculez la sensibilité, les fausses alertes par an et le délai de détection moyen (nombre de semaines entre le début de chaque épidémie simulée et la première alerte).
3. Quel paramétrage recommanderiez-vous pour une maladie grave, à investigation coûteuse ?

### Exercice 6 ★★★ — Intégrer au package
1. Utilisez `episurv::detecter_exces()` pour retrouver le résultat de l'exercice 4.
2. Ajoutez au package une fonction `evaluer_alertes(alerte, verite)` qui renvoie sensibilité, spécificité, fausses alertes par an et délai moyen, avec sa documentation et ses tests.
