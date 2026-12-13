# Documento de decisiones tecnológicas

## 1. Contexto

Una pyme necesita una plataforma interna simple para cargar tareas, ver su estado
(ToDo / Doing / Done) y sacar reportes. Los requisitos del TP: al menos API + base
dockerizadas, orquestadas con Docker Compose, con volumen para persistencia, redes
Docker entre servicios y, opcionalmente, un administrador web y `.env` para secretos.

Criterios que guiaron las elecciones:
- **Imágenes oficiales y livianas** (menos superficie de ataque, descargas rápidas).
- **Reproducible**: un `git clone` + `docker compose up` tiene que alcanzar en cualquier PC.
- **Simple de mantener** para una pyme sin equipo de sistemas.

## 2. Decisiones

### Backend: FastAPI (Python 3.12)

| Alternativa | Por qué no |
|---|---|
| Spring Boot (Java) | Es mi stack habitual, pero la imagen final pesa varios cientos de MB y el build con Maven es lento; excesivo para 6 endpoints. |
| Express (Node.js) | Válido; FastAPI se eligió por la validación automática y la documentación incluida. |
| Flask | Hay que agregar a mano validación y documentación. |

**Por qué FastAPI:** valida los datos con Pydantic (un estado distinto de ToDo/Doing/Done
devuelve 422 sin escribir código extra), genera documentación Swagger en `/api/docs`
(sirve como "Postman" incorporado) y es de las opciones sugeridas por la consigna.
Acceso a datos con **psycopg 3** y un pool de conexiones: SQL directo, sin ORM, porque
el modelo es una sola tabla.

### Base de datos: PostgreSQL 16 (`postgres:16-alpine`)

- Imagen **oficial** de Docker Hub, mantenida por el equipo de Docker y PostgreSQL.
- Variante **alpine**: bastante más chica que la basada en Debian.
- Versión fijada en `16` (no `latest`) para que una actualización no rompa el despliegue.
- Soporta `CHECK` (validación de estados también en la base) y `COUNT(*) FILTER`, que
  simplifica el reporte por responsable.
- El script `db/init.sql` se monta en `/docker-entrypoint-initdb.d/`: la imagen oficial
  lo ejecuta sola la primera vez que el volumen está vacío.

Frente a MySQL/MariaDB: ambas servían; se eligió PostgreSQL por los `CHECK` y por ser
la opción más común con FastAPI.

### Frontend + proxy: Nginx (`nginx:1.27-alpine`, imagen propia)

- Sirve la interfaz (HTML + JS sin frameworks, no requiere build).
- Funciona como **proxy inverso**: `/api/*` se reenvía a `http://api:8000`.
  Ventajas: la API no publica puertos, el navegador ve un solo origen (sin problemas
  de CORS) y en el futuro se puede agregar HTTPS en un solo lugar.

### Administración: Adminer (`adminer:4.8.1`)

| Alternativa | Comparación |
|---|---|
| pgAdmin | Más completo pero la imagen pesa varias veces más y requiere configurar un usuario propio. |
| Metabase | Excelente para reportes, pero consume bastante memoria (Java); excesivo para la pyme. |

Adminer es un solo archivo PHP, arranca en segundos y alcanza para ver y editar datos.
Se configura `ADMINER_DEFAULT_SERVER=db` para que el login ya apunte a la base.

## 3. Decisiones de Docker

### Dockerfile de la API: multi-stage

1. **Etapa builder**: crea un entorno virtual e instala dependencias.
2. **Etapa final**: copia sólo el entorno virtual y el código.

Además:
- `COPY requirements.txt` **antes** del código para aprovechar la caché de capas.
- Corre con un **usuario sin privilegios** (`appuser`), no como root.
- `HEALTHCHECK` que consulta `/health` (que a su vez prueba la conexión a la base).
- Versiones de dependencias **fijadas** en `requirements.txt`.
- `.dockerignore` para no copiar cachés ni el `.env`.

### Compose

| Elemento | Decisión | Motivo |
|---|---|---|
| Volumen | `db_data` con nombre | Persiste aunque se borren los contenedores; fácil de identificar y respaldar. |
| Bind mount | `./db/init.sql` en modo `:ro` | El esquema queda versionado en Git. |
| Redes | `frontend` + `backend` (`internal: true`) | Segmentación: la base sólo es alcanzable por api y adminer; sin salida a Internet. |
| Puertos | sólo `web` (8080) y `adminer` (8081) | Menor exposición; db y api quedan internos. |
| `depends_on` | con `condition: service_healthy` | La API no arranca hasta que Postgres acepta conexiones; la web espera a la API. |
| `restart` | `unless-stopped` | Si el host se reinicia, la plataforma vuelve sola. |
| `.env` | credenciales y puertos | Los secretos no se versionan; `.env.example` documenta qué hace falta. |
| `image:` + `build:` | variables `API_IMAGE` / `WEB_IMAGE` | La misma definición sirve para compilar localmente o bajar de GHCR. |

### GitHub y GitHub Actions

- El repositorio es la fuente única: cualquiera lo clona y levanta el sistema.
- El workflow de CI hace en una máquina limpia lo mismo que haría otra PC
  (`compose up`, pruebas, `down`/`up` para verificar persistencia). Si algo depende de
  mi computadora, el CI falla.
- En `main` publica las imágenes en GHCR (gratis para repos públicos, se autentica con el
  `GITHUB_TOKEN` del propio workflow; no hay que guardar contraseñas).

## 4. Limitaciones y mejoras futuras

- **Sin autenticación de usuarios**: aceptable en una red interna, pero sería lo primero
  a agregar (por ejemplo, login con JWT).
- **Sin HTTPS**: Nginx podría terminar TLS con un certificado (Let's Encrypt o interno).
- **Backups manuales** (`scripts/backup.sh`): automatizarlos con un contenedor programado.
- **Escalabilidad**: la API no guarda estado, así que se podría escalar con
  `docker compose up --scale api=3` (Nginx reparte entre las réplicas que resuelve el DNS de Docker al arrancar); para más que eso,
  Docker Swarm o Kubernetes.
- **Secretos**: en producción conviene usar *Docker secrets* en vez de variables de entorno.
