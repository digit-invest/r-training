# Flyers de la formation

Quatre flyers A4 au style sobre des diapositives, prêts à imprimer ou à diffuser en ligne.

| Flyer | Source modifiable | PDF | PNG |
|---|---|---|---|
| Général (les trois paliers) | [`flyer-general.html`](flyer-general.html) | [PDF](export/flyer-general.pdf) | [PNG](export/flyer-general.png) |
| Palier 1 · Initiation | [`flyer-palier-1-initiation.html`](flyer-palier-1-initiation.html) | [PDF](export/flyer-palier-1-initiation.pdf) | [PNG](export/flyer-palier-1-initiation.png) |
| Palier 2 · Intermédiaire | [`flyer-palier-2-intermediaire.html`](flyer-palier-2-intermediaire.html) | [PDF](export/flyer-palier-2-intermediaire.pdf) | [PNG](export/flyer-palier-2-intermediaire.png) |
| Palier 3 · Expert | [`flyer-palier-3-expert.html`](flyer-palier-3-expert.html) | [PDF](export/flyer-palier-3-expert.pdf) | [PNG](export/flyer-palier-3-expert.png) |

## Compléter les informations pratiques

Les dates, le lieu, le tarif et le contact sont des emplacements surlignés en jaune, entre crochets.
Dans chaque fichier HTML, chercher `a-completer`, remplacer le texte entre crochets, puis supprimer
la classe (sinon le surlignage reste à l'impression). Par exemple :

```html
<dd><span class="a-completer">[Tarif]</span></dd>   <!-- avant -->
<dd>450 € par palier</dd>                           <!-- après -->
```

## Modifier et rendre

- Le style commun est dans [`flyer.css`](flyer.css) : couleurs (une nuance de bleu par palier), tailles, mise en page.
- Ouvrir un fichier HTML dans un navigateur donne un aperçu fidèle ; « Imprimer → Enregistrer en PDF » (format A4, marges aucune, arrière-plans activés) suffit pour un PDF ponctuel.
- Pour régénérer tous les PDF et PNG : `Rscript outils/rendre_flyers.R` (packages `pagedown` et `pdftools`, Chrome ou Chromium).
- La courbe épidémique du flyer général reprend la saison 2023-2024 de `donnees/surveillance_grippe.csv` (somme des régions par semaine).
- Le QR code ([`images/qr-site.svg`](images/qr-site.svg)) pointe vers https://digit-invest.github.io/r-training/.

La police Source Sans 3 est incluse dans [`polices/`](polices/) (licence SIL Open Font License, voir [`polices/LICENSE.md`](polices/LICENSE.md)).
