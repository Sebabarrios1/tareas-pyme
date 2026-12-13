# Tareas Pyme — Mini plataforma web con persistencia (Docker Compose)

Trabajo práctico final de **Entornos Virtualizados** (TUTI – UTN FRSF).

Plataforma interna para que los empleados de una pyme carguen tareas, las muevan entre
**ToDo → Doing → Done** y generen reportes simples. Todo corre en contenedores
orquestados con Docker Compose y se despliega en cualquier computadora con un `git clone`.

![Arquitectura](docs/arquitectura.png)

## Servicios

| Servicio  | Imagen                          | Función                                    | Puerto en el host |
|-----------|---------------------------------|--------------------------------------------|-------------------|
| `web`     | propia (`web/Dockerfile`, Nginx) | Interfaz web + proxy inverso hacia la API  | `8080`            |
| `api`     | propia (`api/Dockerfile`, FastAPI) | Backend REST: tareas, estados y reportes | — (sólo vía `/api`) |
| `db`      | `postgres:16-alpine` (oficial)   | Base de datos con volumen persistente       | — (no expuesta)   |
| `adminer` | `adminer:4.8.1` (oficial)        | Administración web de la base               | `8081`            |

- **Volumen** `db_data` → `/var/lib/postgresql/data` (los datos sobreviven a `docker compose down`).
- **Redes**: `frontend` (web, api, adminer) y `backend` *internal* (api, adminer, db).
  La base no tiene salida a Internet ni puertos publicados.
- **Variables sensibles** en `.env` (no se sube al repo; se parte de `.env.example`).

Las justificaciones de cada elección están en [`docs/DECISIONES.md`](docs/DECISIONES.md).

## Requisitos

- Docker Engine 24+ (o Docker Desktop) con el plugin **Docker Compose v2** (`docker compose version`).
- Git.
- Puertos 8080 y 8081 libres (se pueden cambiar en `.env`).

## Puesta en marcha

```bash
git clone https://github.com/TU_USUARIO/tareas-pyme.git
cd tareas-pyme
cp .env.example .env          # en Windows: Copy-Item .env.example .env
# editar .env y cambiar DB_PASSWORD
docker compose up -d --build --wait
```

`--wait` espera a que todos los healthchecks den OK. Después:

| Qué                       | Dónde                                |
|---------------------------|--------------------------------------|
| Interfaz web              | http://localhost:8080                |
| Documentación de la API   | http://localhost:8080/api/docs       |
| Adminer                   | http://localhost:8081                |

**Login en Adminer:** Sistema `PostgreSQL` · Servidor `db` · Usuario y contraseña los de `.env` · Base `tareas`.

### Usar las imágenes publicadas (sin compilar)

GitHub Actions publica las imágenes en GitHub Container Registry. En otra PC se pueden
bajar en vez de construirlas: descomentar `API_IMAGE` y `WEB_IMAGE` en `.env` y correr

```bash
docker compose pull
docker compose up -d --no-build --wait
```

> Si el paquete de GHCR quedó privado, hacerlo público en GitHub → Packages → Package settings.

## Comandos útiles

```bash
docker compose ps                 # estado y salud de los servicios
docker compose logs -f api        # logs de la API
docker compose down               # apaga y borra contenedores (los datos quedan)
docker compose down -v            # apaga y BORRA también el volumen (datos)
./scripts/backup.sh               # pg_dump a backups/
```

## API

| Método | Ruta                         | Descripción                                   |
|--------|------------------------------|-----------------------------------------------|
| GET    | `/api/health`                | Estado de la API y conexión a la base         |
| GET    | `/api/tareas?estado=Doing`   | Lista tareas (filtro opcional por estado)     |
| GET    | `/api/tareas/{id}`           | Una tarea                                     |
| POST   | `/api/tareas`                | Crea una tarea                                |
| PUT    | `/api/tareas/{id}`           | Modifica campos de una tarea                  |
| PATCH  | `/api/tareas/{id}/estado`    | Cambia sólo el estado                         |
| DELETE | `/api/tareas/{id}`           | Borra una tarea                               |
| GET    | `/api/reportes/resumen`      | Cantidad por estado, % completado, por responsable |
| GET    | `/api/reportes/tareas.csv`   | Exporta todas las tareas a CSV (abre en Excel) |

Estados válidos: `ToDo`, `Doing`, `Done` (validados en la API y con un `CHECK` en la base).

### Ejemplos con curl (bonus)

```bash
# Crear
curl -X POST http://localhost:8080/api/tareas \
     -H "Content-Type: application/json" \
     -d '{"titulo":"Revisar stock","responsable":"Seba"}'

# Mover a Doing
curl -X PATCH http://localhost:8080/api/tareas/4/estado \
     -H "Content-Type: application/json" -d '{"estado":"Doing"}'

# Reporte
curl http://localhost:8080/api/reportes/resumen
```

Prueba automática de todos los endpoints: `./scripts/smoke-test.sh`.

## Verificar la persistencia

```bash
curl -X POST http://localhost:8080/api/tareas -H "Content-Type: application/json" \
     -d '{"titulo":"no me borres"}'
docker compose down          # borra los contenedores
docker compose up -d --wait  # los recrea
curl http://localhost:8080/api/tareas   # "no me borres" sigue ahí
```

## Evidencia del despliegue en otra computadora

En la segunda PC, después de clonar y crear `.env`:

```bash
./scripts/evidencia.sh                                            # Linux / macOS / Git Bash
powershell -ExecutionPolicy Bypass -File .\scripts\evidencia.ps1  # Windows
```

El script despliega, prueba los endpoints, verifica la persistencia y guarda todo en
`evidencia/evidencia-<equipo>-<fecha>.txt`. Ver [`evidencia/README.md`](evidencia/README.md)
para la lista de capturas.

## CI con GitHub Actions

`.github/workflows/ci.yml` en cada push:
1. levanta el stack completo en una máquina limpia de GitHub,
2. corre `smoke-test.sh` y una prueba de persistencia (`down` / `up`),
3. si es `main`, publica las imágenes `tareas-pyme-api` y `tareas-pyme-web` en GHCR.

## Estructura

```
tareas-pyme/
├── docker-compose.yml        # orquestación (comentado)
├── .env.example              # variables de entorno de ejemplo
├── api/                      # backend FastAPI + Dockerfile multi-stage
├── web/                      # Nginx: interfaz + proxy, Dockerfile
├── db/init.sql               # esquema y datos iniciales
├── scripts/                  # smoke-test, evidencia (sh/ps1), backup
├── docs/                     # diagrama, decisiones, bitácora, autoevaluación
├── evidencia/                # capturas y salida de los scripts
└── .github/workflows/ci.yml  # CI/CD
```

## Documentación

- [Decisiones tecnológicas](docs/DECISIONES.md)
- [Bitácora de uso de IA y fuentes](docs/BITACORA.md)
- [Autoevaluación](docs/AUTOEVALUACION.md)
