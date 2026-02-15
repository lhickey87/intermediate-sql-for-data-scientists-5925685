#!/bin/bash
set -euo pipefail

DB_HOST="${POSTGRES_HOST:-127.0.0.1}"
DB_PORT="${POSTGRES_PORT:-5432}"
DB_USER="${POSTGRES_USER:-postgres}"
DB_NAME="${POSTGRES_DB:-postgres}"
DB_PASSWORD="${POSTGRES_PASSWORD:-postgres}"
SETUP_SQL=".devcontainer/setup-postgresql.sql"

echo "Waiting for PostgreSQL at ${DB_HOST}:${DB_PORT}..."

for i in $(seq 1 60); do
  if pg_isready -h "${DB_HOST}" -p "${DB_PORT}" -U "${DB_USER}" >/dev/null 2>&1; then
    echo "PostgreSQL is ready."
    break
  fi

  if [ "${i}" -eq 60 ]; then
    echo "PostgreSQL did not become ready within 60 seconds."
    exit 1
  fi

  sleep 1
done

if [ -f "${SETUP_SQL}" ]; then
  echo "Executing PostgreSQL setup script..."
  PGPASSWORD="${DB_PASSWORD}" psql \
    -h "${DB_HOST}" \
    -p "${DB_PORT}" \
    -U "${DB_USER}" \
    -d "${DB_NAME}" \
    -f "${SETUP_SQL}"
  echo "PostgreSQL setup script executed successfully."
else
  echo "SQL setup file not found at ${SETUP_SQL}. Skipping setup."
fi

echo "Startup script completed."
