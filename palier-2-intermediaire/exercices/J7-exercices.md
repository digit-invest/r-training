# J7 — Exercices : enquêtes, cas-témoins et tests diagnostiques

Corrigé : [`corriges/J7-corrige.R`](../corriges/J7-corrige.R).

## Exercice 1 ★★ — Enquête pondérée
Avec `enquete_ponderee.csv` :
1. Déclarez le plan de sondage (strates = régions, grappes = communes, poids).
2. Estimez la prévalence de l'obésité avec son IC à 95 %, globalement et par région. Comparez avec l'estimation sans poids.
3. Calculez l'effet de plan. Combien de personnes aurait-il fallu interroger avec un sondage aléatoire simple pour la même précision ?
4. Le renoncement aux soins est-il associé à l'obésité, à âge et sexe égaux ?

## Exercice 2 ★★ — RR ou OR ?
Dans la cohorte `patients.csv`, l'événement CV touche 25 % des patients.
1. Créez `fumeur` (tabagisme actuel ; les valeurs manquantes restent manquantes). Estimez l'association entre tabagisme actuel et événement CV (ajustée sur âge et sexe) par régression logistique (OR), log-binomiale (RR) et Poisson robuste (RR).
2. Le modèle log-binomial converge-t-il ? Vérifiez `$converged` et la probabilité prédite maximale.
3. Pourquoi l'OR est-il plus éloigné de 1 que le RR ?

## Exercice 3 ★★ — Cas-témoins appariés
Avec `cas_temoins_apparies.csv` :
1. Décrivez l'exposition (tour aéroréfrigérante à moins de 2 km) chez les cas et les témoins.
2. Estimez l'OR brut puis ajusté sur le tabac et le diabète par régression logistique conditionnelle.
3. Comparez avec une régression logistique qui ignore l'appariement.
4. Pourquoi ne peut-on pas estimer l'effet de l'âge ?

## Exercice 4 ★★ — Test diagnostique
Avec `test_diagnostique.csv` :
1. Calculez sensibilité, spécificité, VPP et VPN du test au seuil de 50, avec leurs IC exacts.
2. Tracez la courbe ROC, donnez l'aire sous la courbe et son IC.
3. Quel seuil maximise l'indice de Youden ? Quel seuil choisiriez-vous pour un dépistage (sensibilité ≥ 95 %) ?
4. Calculez la VPP attendue dans une population où la prévalence est de 2 %.

## Exercice 5 ★ — Taille d'échantillon
1. Combien de sujets par groupe pour montrer une baisse de 8 mmHg de PAS (écart-type 16) avec une puissance de 90 % ?
2. Combien pour montrer une baisse de la prévalence de l'obésité de 20 % à 15 % (puissance 80 %) ?
3. Même question pour une enquête en grappes avec un effet de plan de 1,8 et 15 % de non-réponse.
