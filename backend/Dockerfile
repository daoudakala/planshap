# API PLAN SHAP — image de production (Render)
FROM python:3.13-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

WORKDIR /app

# Dépendances d'abord : couche mise en cache tant que requirements.txt ne change pas
# (asyncpg, shapely, cryptography, argon2 : roues précompilées, pas de compilateur)
COPY requirements.txt .
RUN pip install -r requirements.txt

COPY . .

# Utilisateur non-root
RUN useradd --create-home --uid 1000 planshap && chown -R planshap:planshap /app
USER planshap

EXPOSE 8000

# Migrations puis API (le worker ARQ de l'option B surcharge cette commande)
CMD ["bash", "scripts/start.sh"]