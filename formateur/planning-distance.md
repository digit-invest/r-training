# Planning en 10 demi-journées (formation à distance ou en autoformation)

Chaque palier se découpe en **10 demi-journées de 3 heures**, idéalement deux par semaine.
Les demi-journées alternent cours en direct (visioconférence, partage d'écran, code tapé en direct) et pratique autonome avec un temps de questions.

| Demi-journée | Palier 1 | Palier 2 | Palier 3 |
|---|---|---|---|
| 1 | J0 vérifié + J1 : RStudio, objets, vecteurs | J1 : données tidy, pivots, jointures | J1 : environnements, fermetures, tidy eval |
| 2 | J1 : fonctions, aide ; exercices | J1 : texte, dates, aberrants ; exercices | J1 : S3, R6 ; exercices |
| 3 | J2 : structures, NA | J2 : fonctions, conditions, boucles | J2 : mesurer, vectoriser, data.table |
| 4 | J2 : import, exploration ; J2 bis (formats réels) | J2 : purrr, `across()` ; exercices | J2 : parallélisme, Rcpp ; exercices |
| 5 | J3 : pipe, filter, select, mutate | J3 : régression linéaire, diagnostic | J3 : structure, cycle de développement d'un package |
| 6 | J3 : group_by, summarise, jointures ; exercices | J3 : logistique, interactions ; exercices | J3 : tests, check, CI ; exercices |
| 7 | J4 : grammaire, types de graphiques | J4 : mesures de fréquence, standardisation, épidémie | J4 : comptages, GAM, modèles mixtes |
| 8 | J4 : facettes, thèmes, export ; exercices | J4 : survie ; exercices | J4 : bootstrap, validation croisée, IPW ; exercices |
| 9 | J5 : décrire, tester, gtsummary | J5 : Quarto, rapports paramétrés | J5 : Shiny, modules, targets |
| 10 | Projet + quiz interactif | Projet + quiz | Projet + quiz |

## Conseils pour la formation à distance

- **Caméras allumées** pendant les exercices quand c'est possible : on voit qui est bloqué.
- Un **assistant** dédié au chat et aux salles de sous-groupes (1 pour 8 participants au palier 1).
- Les participants **partagent leur écran** pour être débloqués : plus rapide qu'une capture d'écran.
- Un **forum** ou un canal de discussion entre les séances, avec une règle : copier le code et le message d'erreur complets.
- Les **indices progressifs** (blocs « 💡 Indice » et « 🔑 Solution courte » dans les exercices du palier 1) permettent de travailler seul entre les séances.

## Autoformation complète

Ordre conseillé : cours (`.qmd` rendus en HTML) → exercices avec indices → corrigés → quiz interactif → projet.
Le [test de positionnement](test-positionnement.md) indique par où commencer, les [évaluations avant / après](evaluations-avant-apres.md) mesurent la progression.
