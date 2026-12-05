# Quiz — Palier 1 : Initiation

20 questions, une seule bonne réponse sauf mention contraire. Seuil de réussite : 14/20.
Cliquez sur « Réponse » pour voir la correction.

---

**1. Quel opérateur est recommandé pour créer un objet en R ?**
a) `=` b) `<-` c) `==` d) `:=`

<details><summary>Réponse</summary>b) <code>&lt;-</code>. <code>=</code> fonctionne aussi mais <code>&lt;-</code> est la convention. <code>==</code> est une comparaison.</details>

**2. Que renvoie `c(2, 4, 6)[2]` ?**
a) 2 b) 4 c) 6 d) `c(2, 4)`

<details><summary>Réponse</summary>b) 4. L'indexation commence à 1 en R.</details>

**3. Que renvoie `class(c(1, "2", 3))` ?**
a) numeric b) integer c) character d) list

<details><summary>Réponse</summary>c) character. Un vecteur n'a qu'un type ; tout est converti en texte.</details>

**4. Que renvoie `mean(c(10, NA, 20))` ?**
a) 15 b) 10 c) NA d) une erreur

<details><summary>Réponse</summary>c) NA. Il faut <code>na.rm = TRUE</code> pour obtenir 15.</details>

**5. Comment tester si une valeur est manquante ?**
a) `x == NA` b) `is.na(x)` c) `x = NA` d) `na(x)`

<details><summary>Réponse</summary>b) <code>is.na(x)</code>. <code>x == NA</code> renvoie toujours NA.</details>

**6. Pourquoi travailler dans un projet RStudio ?**
a) pour accélérer R b) pour que les chemins soient relatifs au dossier du projet c) c'est obligatoire pour utiliser dplyr d) pour sauvegarder automatiquement sur internet

<details><summary>Réponse</summary>b) Le répertoire de travail est fixé au dossier du projet ; le code devient portable.</details>

**7. Quelle fonction importe un CSV au format français (séparateur `;`, virgule décimale) ?**
a) `read_csv()` b) `read_csv2()` c) `read_excel()` d) `read_tsv()`

<details><summary>Réponse</summary>b) <code>read_csv2()</code>.</details>

**8. Quelle différence entre `install.packages()` et `library()` ?**
a) aucune b) le premier télécharge le package une fois, le second le charge à chaque session c) le premier charge, le second installe d) `library()` met à jour le package

<details><summary>Réponse</summary>b)</details>

**9. Dans `df[df$age > 65, c("id", "sexe")]`, que sélectionne-t-on ?**
a) les colonnes des plus de 65 ans b) les lignes où l'âge dépasse 65, colonnes id et sexe c) une erreur d) la 65e ligne

<details><summary>Réponse</summary>b)</details>

**10. Quel verbe dplyr garde certaines lignes ?**
a) `select()` b) `filter()` c) `mutate()` d) `arrange()`

<details><summary>Réponse</summary>b) <code>filter()</code>. <code>select()</code> choisit des colonnes.</details>

**11. Que fait ce code ?**
```r
patients |> group_by(region) |> summarise(n = n())
```
a) trie par région b) compte les patients par région c) supprime la colonne région d) crée une colonne n dans chaque ligne

<details><summary>Réponse</summary>b) Équivalent à <code>count(patients, region)</code>.</details>

**12. Dans `case_when()`, que se passe-t-il si plusieurs conditions sont vraies ?**
a) erreur b) la dernière l'emporte c) la première l'emporte d) R fait la moyenne

<details><summary>Réponse</summary>c) La première condition vraie l'emporte : l'ordre compte.</details>

**13. Quelle jointure garde toutes les lignes de la table de gauche ?**
a) `inner_join()` b) `left_join()` c) `right_join()` d) `anti_join()`

<details><summary>Réponse</summary>b) <code>left_join()</code>.</details>

**14. Pour représenter la distribution d'une variable quantitative, on utilise :**
a) `geom_bar()` b) `geom_histogram()` c) `geom_line()` d) `geom_col()`

<details><summary>Réponse</summary>b) <code>geom_histogram()</code> (ou <code>geom_density()</code>, <code>geom_boxplot()</code>).</details>

**15. Dans `ggplot(df, aes(x = age, colour = sexe))`, à quoi sert `aes()` ?**
a) à ajouter un thème b) à associer des variables à des propriétés visuelles c) à filtrer les données d) à exporter le graphique

<details><summary>Réponse</summary>b)</details>

**16. Quelle fonction crée un panneau par modalité d'une variable ?**
a) `facet_wrap()` b) `group_by()` c) `split()` d) `theme()`

<details><summary>Réponse</summary>a) <code>facet_wrap()</code> (ou <code>facet_grid()</code>).</details>

**17. On obtient p = 0,03 en comparant deux moyennes. Quelle affirmation est correcte ?**
a) Il y a 3 % de chances que H0 soit vraie b) Si H0 était vraie, on aurait 3 % de chances d'observer une différence au moins aussi grande c) La différence est cliniquement importante d) L'effet vaut 0,03

<details><summary>Réponse</summary>b) La p-value ne donne ni la probabilité de H0, ni la taille de l'effet.</details>

**18. Pour croiser deux variables qualitatives avec un effectif attendu de 2 dans une case, on utilise :**
a) test t b) χ² c) test exact de Fisher d) corrélation de Pearson

<details><summary>Réponse</summary>c) Fisher, car les effectifs attendus sont trop petits pour le χ².</details>

**19. Un taux d'incidence de 12 pour 1 000 personnes-années signifie :**
a) 12 % de la population est malade b) 12 nouveaux cas pour 1 000 années de suivi cumulées c) 12 cas existants pour 1 000 personnes d) 12 décès pour 1 000 cas

<details><summary>Réponse</summary>b) C'est une mesure d'incidence (nouveaux cas) rapportée au temps-personne.</details>

**20. Quelle est la bonne façon de présenter un résultat de comparaison ?** *(plusieurs réponses)*
a) seulement « p < 0,05 » b) l'estimation de l'effet c) son intervalle de confiance à 95 % d) la p-value exacte

<details><summary>Réponse</summary>b), c) et d).</details>
