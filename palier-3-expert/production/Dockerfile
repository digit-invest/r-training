# Image de production : pipeline + API
# Construire depuis la racine du dépôt :
#   docker build -f palier-3-expert/production/Dockerfile -t surveillance .
# Lancer l'API :      docker run -p 8000:8000 surveillance
# Lancer le pipeline : docker run surveillance Rscript -e "targets::tar_make()"
FROM rocker/r-ver:4.4.2

# Bibliothèques système (gérées par rocker) et Quarto pour le bulletin
RUN /rocker_scripts/install_quarto.sh

# Bibliothèque système requise par le package sodium (dépendance de plumber)
RUN apt-get update -qq && apt-get install -y -qq --no-install-recommends libsodium-dev \
    && rm -rf /var/lib/apt/lists/*

# Packages : binaires Ubuntu noble (la distribution de rocker/r-ver 4.4), versions
# figées par le dépôt binaire daté de Posit (équivalent
# simple d'un renv.lock ; voir README pour la variante renv)
ENV CRAN=https://packagemanager.posit.co/cran/__linux__/noble/2025-06-01
RUN install2.r --error --skipinstalled -r $CRAN \
    targets tarchetypes ggplot2 mgcv logger plumber quarto knitr rmarkdown

WORKDIR /app
COPY donnees/surveillance_grippe.csv donnees/
COPY palier-3-expert/projet/package-episurv/R palier-3-expert/projet/package-episurv/R
COPY palier-3-expert/production palier-3-expert/production
WORKDIR /app/palier-3-expert/production
RUN mkdir -p sorties

EXPOSE 8000
CMD ["Rscript", "-e", "plumber::pr_run(plumber::pr('api/plumber.R'), host = '0.0.0.0', port = 8000)"]
