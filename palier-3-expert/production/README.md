# Mise en production : exemple de bout en bout

Ce dossier relie les briques du palier 3 en un système complet de surveillance :

```
production/
├── R/pipeline.R      # fonctions pures (lecture, contrôle qualité, modèle, indicateurs, figure)
├── _targets.R        # pipeline reproductible
├── bulletin.qmd      # bulletin produit par le pipeline
├── api/plumber.R     # API REST des indicateurs (fonctions du package episurv)
└── Dockerfile        # image figée : pipeline + API
```

Le workflow [`.github/workflows/production.yaml`](../../.github/workflows/production.yaml) exécute le pipeline chaque lundi, publie le bulletin comme artefact téléchargeable et vérifie que l'image Docker se construit.

## Pas à pas

### 1. Le pipeline `targets`

```r
setwd("palier-3-expert/production")
dir.create("sorties", showWarnings = FALSE)
targets::tar_manifest()     # liste des étapes
targets::tar_visnetwork()   # graphe des dépendances
targets::tar_make()         # exécution : seules les étapes périmées sont recalculées
targets::tar_read(indicateurs)
```

Modifiez une fonction de `R/pipeline.R`, puis `tar_outdated()` : seules les cibles en aval apparaissent.

### 2. L'API

```r
plumber::pr_run(plumber::pr("api/plumber.R"), port = 8000)
```

```bash
curl "http://localhost:8000/taux?cas=342&pt=1250000"
curl "http://localhost:8000/risque-relatif?a=62&b=11&c=31&d=136"
```

La documentation interactive (OpenAPI) est servie sur `http://localhost:8000/__docs__/`.

### 3. Docker

```bash
docker build -f palier-3-expert/production/Dockerfile -t surveillance .
docker run -p 8000:8000 surveillance                                      # API
docker run -v "$PWD/sorties:/app/palier-3-expert/production/sorties" \
  surveillance Rscript -e "targets::tar_make()"                            # pipeline
```

### 4. Figer les versions avec renv (variante)

```r
renv::init()          # dans palier-3-expert/production
renv::snapshot()      # crée renv.lock
```

Dans le Dockerfile, remplacer `install2.r` par :

```dockerfile
COPY palier-3-expert/production/renv.lock renv.lock
RUN R -e "install.packages('renv'); renv::restore()"
```

### 5. Journalisation

`logger::log_info()` trace chaque étape. En production, rediriger vers un fichier :
`logger::log_appender(logger::appender_file("sorties/pipeline.log"))`.

## À discuter en formation

- Où héberger ? (serveur interne, Posit Connect, cloud certifié HDS pour des données de santé réelles)
- Qui est alerté si le pipeline échoue ? (notification du workflow, courriel)
- Comment versionner les bulletins publiés ?
