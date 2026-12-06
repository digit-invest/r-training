# J5 — Exercices : décrire et tester

Corrigé : [`corriges/J5-corrige.R`](../corriges/J5-corrige.R).

## Exercice 1 ★ — Description

1. Moyenne, écart-type, médiane et intervalle interquartile du cholestérol (attention aux NA).
2. Effectifs et pourcentages de l'activité physique.
3. IC à 95 % de la PAS moyenne.
4. IC à 95 % de la proportion de fumeurs actuels.

## Exercice 2 ★★ — Comparer deux groupes

1. La PAS moyenne diffère-t-elle entre diabétiques et non-diabétiques ? Donnez la différence et son IC.
2. Le cholestérol diffère-t-il entre hommes et femmes ? Choisissez un test et justifiez.

   <details><summary>💡 Indice</summary>

   Regardez la distribution (histogramme) et la taille des groupes : avec n grand et une distribution à peu près symétrique, le test t convient.

   </details>
   <details><summary>🔑 Solution courte</summary>

   `t.test(cholesterol ~ sexe, data = patients)` ; en alternative robuste, `wilcox.test()`.

   </details>


## Exercice 3 ★★ — Variables qualitatives

1. Le diabète est-il associé au niveau d'activité physique ? Vérifiez les effectifs attendus (`chisq.test(...)$expected`).

   <details><summary>💡 Indice</summary>

   Construisez le tableau avec `table(activite_physique, diabete)`, puis appliquez `chisq.test()` dessus.

   </details>
   <details><summary>🔑 Solution courte</summary>

   `tab <- table(patients$activite_physique, patients$diabete); chisq.test(tab)$expected; chisq.test(tab)`

   </details>

2. L'événement CV est-il associé au sexe ?

## Exercice 4 ★★ — Épidémie de gastro-entérite

Importez `donnees/epidemie_gastro.csv`.

1. Taux d'attaque global (proportion de malades).
2. Pour chaque aliment, tableau croisé exposition × maladie et test du χ² (ou Fisher).

   <details><summary>💡 Indice</summary>

   Une boucle `for (a in aliments)` avec `epi[[a]]` pour accéder à la colonne dont le nom est dans `a`.

   </details>
   <details><summary>🔑 Solution courte</summary>

   Voir l'exercice 4 du corrigé.

   </details>

3. Quel aliment semble responsable ?

## Exercice 5 ★★★ — Corrélations et tests multiples

1. Calculez la matrice de corrélation entre âge, IMC, PAS et cholestérol (`use = "complete.obs"`).
2. Testez chaque paire avec `cor.test()` et ajustez les p-values avec la méthode de Holm.

## Exercice 6 ★★ — « Table 1 » avec gtsummary

Corrigé : [`corriges/J5-corrige-gtsummary.R`](../corriges/J5-corrige-gtsummary.R).

1. Avec `gtsummary::tbl_summary()`, produisez le tableau descriptif de la cohorte selon la survenue d'un événement cardiovasculaire : âge, sexe, région, IMC, PAS, cholestérol, diabète, tabac, activité physique.
2. Donnez des étiquettes en français et affichez moyenne (écart-type) pour l'âge et la PAS, médiane [IIQ] pour les autres variables continues.
3. Ajoutez une colonne « Total », les p-values et le nombre de valeurs manquantes.
4. Exportez le tableau au format Word (`.docx`).
5. Comparez avec le tableau construit à la main dans le projet : quels sont les avantages et les limites de chaque approche ?
