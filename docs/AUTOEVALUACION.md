# Autoevaluación

> Puntaje sugerido: 1 = no cumple · 2 = cumple parcialmente · 3 = cumple · 4 = supera.
> Marcá tu puntaje con honestidad después de probar todo en tu PC y en la segunda
> computadora. Completar los campos **[COMPLETAR]**.

## Requisitos de la consigna

| Criterio | Dónde se ve | Puntaje (1–4) | Comentario |
|----------|-------------|:-------------:|------------|
| Backend API que maneja tareas y estados ToDo/Doing/Done | `api/app/main.py`, `/api/docs` | | |
| Base PostgreSQL/MySQL con persistencia en volumen | `docker-compose.yml` (`db_data`), prueba `down`/`up` | | |
| Admin web opcional (Adminer/pgAdmin/Metabase) | servicio `adminer`, puerto 8081 | | |
| Al menos dos contenedores (API + DB) | 4 servicios en el compose | | |
| Redes Docker para la comunicación | redes `frontend` y `backend` (internal) | | |
| `.env` para variables sensibles | `.env.example`, `.gitignore` | | |
| `docker-compose.yml` bien estructurado y comentado | `docker-compose.yml` | | |
| Dockerfile propio | `api/Dockerfile` (multi-stage), `web/Dockerfile` | | |
| Repositorio en GitHub | URL: **[COMPLETAR]** | | |
| Instrucciones de uso en README | `README.md` | | |
| Capturas / evidencia del sistema funcionando | `evidencia/` | | |
| Despliegue verificado en otra computadora | `evidencia/evidencia-<equipo>-*.txt` | | |
| Documento de decisiones | `docs/DECISIONES.md` | | |
| Diagrama de arquitectura | `docs/arquitectura.png` | | |
| Bonus: endpoints de prueba con curl documentados | README + `scripts/smoke-test.sh` | | |
| Bitácora de IA y fuentes | `docs/BITACORA.md` | | |

## Extras implementados (más allá de lo pedido)

- Healthchecks en db, api y web, con arranque ordenado (`depends_on: service_healthy`).
- Red `backend` interna: la base no tiene salida a Internet ni puertos publicados.
- API sin puerto publicado: sólo accesible a través del proxy Nginx.
- Contenedor de la API corriendo con usuario no-root.
- Reporte por estado y por responsable + exportación CSV.
- CI con GitHub Actions que despliega y prueba en una máquina limpia, y publica las imágenes en GHCR.
- Scripts de evidencia para Linux/macOS y Windows, y script de backup.

## Preguntas de reflexión

1. **¿Qué pasa con los datos si ejecuto `docker compose down`? ¿Y con `down -v`?**
   **[COMPLETAR]**

2. **¿Por qué la API se conecta a `db` y no a `localhost`?**
   **[COMPLETAR]**

3. **¿Qué ventaja tiene el build multi-stage?**
   **[COMPLETAR]**

4. **¿Qué diferencia hay entre esta solución con contenedores y montarla en máquinas
   virtuales (VMware/XenServer, vistos en los módulos 1–4)?**
   **[COMPLETAR]**

5. **¿Qué mejorarías si la pyme lo usara en producción?**
   **[COMPLETAR]**

## Nota global autoasignada

**[COMPLETAR]** / 10 — Justificación en 2–3 líneas.
