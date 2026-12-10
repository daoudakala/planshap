#!/usr/bin/env bash
# Démarrage du conteneur : migrations, puis API.
set -euo pipefail

# Render fournit postgresql:// (ou postgres://) ; SQLAlchemy async attend postgresql+asyncpg://
if [[ "${DATABASE_URL:-}" == postgres://* ]]; then
  DATABASE_URL="postgresql+asyncpg://${DATABASE_URL#postgres://}"
elif [[ "${DATABASE_URL:-}" == postgresql://* ]]; then
  DATABASE_URL="postgresql+asyncpg://${DATABASE_URL#postgresql://}"
fi
export DATABASE_URL

echo "==> Migrations"
python -m alembic upgrade head

echo "==> API sur le port ${PORT:-8000}"
exec uvicorn app.main:app \
  --host 0.0.0.0 \
  --port "${PORT:-8000}" \
  --proxy-headers \
  --forwarded-allow-ips="*" \
  --workers "${WEB_CONCURRENCY:-1}"