#!/usr/bin/env bash
# Copia de seguridad de la base (pg_dump) a la carpeta backups/.
# Restaurar:  docker compose exec -T db psql -U "$DB_USER" -d "$DB_NAME" < backups/ARCHIVO.sql
set -euo pipefail
cd "$(dirname "$0")/.."
set -a; source .env; set +a
mkdir -p backups
ARCHIVO="backups/tareas-$(date +%Y%m%d-%H%M%S).sql"
docker compose exec -T db pg_dump -U "$DB_USER" -d "$DB_NAME" > "$ARCHIVO"
echo "Backup guardado en $ARCHIVO"
