#!/usr/bin/env bash
# Prueba rápida de todos los endpoints con curl.
# Uso: ./scripts/smoke-test.sh [URL_BASE]     (por defecto http://localhost:8080/api)
set -euo pipefail

BASE="${1:-http://localhost:8080/api}"
ok()   { printf '  \033[32m✔\033[0m %s\n' "$1"; }
fail() { printf '  \033[31m✘\033[0m %s\n' "$1"; exit 1; }

echo "Probando API en $BASE"

curl -fsS "$BASE/health" | grep -q '"status":"ok"' && ok "GET /health" || fail "GET /health"

ID=$(curl -fsS -X POST "$BASE/tareas" -H 'Content-Type: application/json' \
      -d '{"titulo":"Tarea de prueba","responsable":"smoke-test"}' \
      | grep -o '"id":[0-9]*' | head -1 | cut -d: -f2) \
  && ok "POST /tareas (id=$ID)" || fail "POST /tareas"

curl -fsS "$BASE/tareas/$ID" | grep -q '"estado":"ToDo"' && ok "GET /tareas/$ID (estado ToDo)" || fail "GET /tareas/$ID"

curl -fsS -X PATCH "$BASE/tareas/$ID/estado" -H 'Content-Type: application/json' \
     -d '{"estado":"Doing"}' | grep -q '"estado":"Doing"' && ok "PATCH estado -> Doing" || fail "PATCH estado"

curl -fsS -X PUT "$BASE/tareas/$ID" -H 'Content-Type: application/json' \
     -d '{"estado":"Done","descripcion":"terminada"}' | grep -q '"estado":"Done"' && ok "PUT -> Done" || fail "PUT"

CODE=$(curl -s -o /dev/null -w '%{http_code}' -X POST "$BASE/tareas" -H 'Content-Type: application/json' \
       -d '{"titulo":"x","estado":"Pendiente"}')
[ "$CODE" = "422" ] && ok "Estado inválido rechazado (422)" || fail "Estado inválido devolvió $CODE"

curl -fsS "$BASE/tareas?estado=Done" | grep -q "\"id\":$ID" && ok "GET /tareas?estado=Done" || fail "filtro por estado"
curl -fsS "$BASE/reportes/resumen" | grep -q '"por_estado"' && ok "GET /reportes/resumen" || fail "reporte resumen"
curl -fsS "$BASE/reportes/tareas.csv" | grep -q 'titulo' && ok "GET /reportes/tareas.csv" || fail "reporte CSV"

curl -fsS -o /dev/null -X DELETE "$BASE/tareas/$ID" && ok "DELETE /tareas/$ID" || fail "DELETE"
CODE=$(curl -s -o /dev/null -w '%{http_code}' "$BASE/tareas/$ID")
[ "$CODE" = "404" ] && ok "Tarea borrada devuelve 404" || fail "Esperaba 404, vino $CODE"

echo "Todas las pruebas pasaron."
