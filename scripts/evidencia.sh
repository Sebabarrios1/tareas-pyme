#!/usr/bin/env bash
# =====================================================================
# Genera la evidencia del despliegue en ESTA computadora.
# Correr en la segunda PC después de clonar el repo:
#     git clone https://github.com/TU_USUARIO/tareas-pyme.git
#     cd tareas-pyme && cp .env.example .env
#     ./scripts/evidencia.sh
# Deja un archivo evidencia/evidencia-<host>-<fecha>.txt para entregar.
# =====================================================================
set -uo pipefail
cd "$(dirname "$0")/.."

[ -f .env ] || { echo "Falta .env  ->  cp .env.example .env"; exit 1; }
set -a; source .env; set +a
BASE="http://localhost:${WEB_PORT:-8080}/api"

mkdir -p evidencia
SALIDA="evidencia/evidencia-$(hostname)-$(date +%Y%m%d-%H%M%S).txt"
exec > >(tee "$SALIDA") 2>&1

titulo() { printf '\n==================== %s ====================\n' "$1"; }

titulo "EQUIPO"
echo "Fecha:   $(date '+%Y-%m-%d %H:%M:%S %Z')"
echo "Host:    $(hostname)"
echo "Usuario: $(whoami)"
echo "SO:      $(uname -srmo 2>/dev/null || uname -a)"

titulo "VERSIONES"
docker --version
docker compose version

titulo "ORIGEN DEL CÓDIGO (GitHub)"
git remote get-url origin 2>/dev/null || echo "(sin remoto git)"
git log -1 --format='Commit: %h  %s  (%ci)' 2>/dev/null || true

titulo "DESPLIEGUE: docker compose up -d --build --wait"
docker compose up -d --build --wait

titulo "SERVICIOS"
docker compose ps

titulo "REDES Y VOLUMEN"
docker network ls --filter name=tareas-pyme
docker volume ls --filter name=tareas-pyme

titulo "SALUD DE LA API"
curl -fsS "$BASE/health"; echo

titulo "PRUEBA DE ENDPOINTS"
./scripts/smoke-test.sh "$BASE"

titulo "PRUEBA DE PERSISTENCIA"
MARCA="persistencia-$(hostname)-$(date +%s)"
curl -fsS -X POST "$BASE/tareas" -H 'Content-Type: application/json' \
     -d "{\"titulo\":\"$MARCA\",\"responsable\":\"evidencia\"}"; echo
echo "-> docker compose down   (se eliminan los contenedores, NO el volumen)"
docker compose down
echo "-> docker compose up -d --wait"
docker compose up -d --wait
if curl -fsS "$BASE/tareas" | grep -q "$MARCA"; then
  echo "OK: la tarea '$MARCA' sigue en la base después de recrear los contenedores."
else
  echo "ERROR: la tarea no se encontró después del reinicio."
fi

titulo "REPORTE"
curl -fsS "$BASE/reportes/resumen"; echo

titulo "FIN"
echo "Evidencia guardada en $SALIDA"
echo "Sacá además capturas de http://localhost:${WEB_PORT:-8080} y http://localhost:${ADMINER_PORT:-8081}"
