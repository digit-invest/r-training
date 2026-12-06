# Mémo J5 — Décrire et tester

| Je veux… | J'écris… |
|---|---|
| Résumer une variable quantitative | `mean()` `sd()` `median()` `quantile(x, c(.25, .75))` `IQR()` |
| IC d'une moyenne | `t.test(x)$conf.int` |
| IC d'une proportion | `binom.test(k, n)$conf.int` (exact) · `prop.test(k, n)$conf.int` |
| IC d'un taux | `poisson.test(cas, pa)$conf.int` |
| Tableau croisé | `table(x, y)` · `prop.table(table(x, y), margin = 1)` |
| « Table 1 » | `gtsummary::tbl_summary(df, by = groupe) |> add_p()` |

| Comparer… | Test | Fonction |
|---|---|---|
| 2 moyennes | t de Student / Welch | `t.test(y ~ groupe, data = df)` |
| 2 distributions (asymétriques, petits n) | Wilcoxon-Mann-Whitney | `wilcox.test(y ~ groupe, data = df)` |
| > 2 moyennes | ANOVA | `summary(aov(y ~ groupe, data = df))` |
| 2 variables qualitatives | χ² | `chisq.test(table(x, y))` |
| … avec effectifs attendus < 5 | exact de Fisher | `fisher.test(table(x, y))` |
| 2 quantitatives | corrélation | `cor.test(x, y)` · `method = "spearman"` |
| Plusieurs tests | correction | `p.adjust(p, method = "holm")` |

**Vérifier les effectifs attendus** : `chisq.test(tab)$expected`

**Lire une p-value** : probabilité d'observer un résultat au moins aussi extrême **si H0 est vraie**. Ce n'est ni la probabilité que H0 soit vraie, ni la taille de l'effet.

**Toujours rapporter** : l'effet (différence, RR, OR), son **IC à 95 %**, et la p-value exacte.
