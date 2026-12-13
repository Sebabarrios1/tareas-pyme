# Evidencia del despliegue

El sistema se desplegó y probó en **tres entornos distintos**:

| # | Entorno | Equipo | Sistema | Cómo se obtuvo el código |
|---|---------|--------|---------|--------------------------|
| 1 | PC de desarrollo | `sebabarrios` | Windows + Docker Desktop | carpeta local |
| 2 | **Máquina virtual (otra computadora)** | `tareas-vm` | Ubuntu Server 26.04.1 LTS en VMware Workstation 25H2 | `git clone` desde GitHub |
| 3 | GitHub Actions (CI) | runner de GitHub | Ubuntu (máquina limpia) | checkout automático en cada push |

---

## 1. PC de desarrollo (Windows)

**Build y arranque** (`docker compose up -d --build --wait`): se descargan las imágenes oficiales,
se construyen las propias y los 4 contenedores quedan *healthy*.

![compose up](00-compose-up.png)

**Estado de los servicios** (`docker compose ps`). Sólo `web` (8080) y `adminer` (8081) publican puertos;
`api` y `db` quedan internos.

![compose ps](01-compose-ps.png)

**Interfaz web** en http://localhost:8080:

![web](02-web.png)

**Documentación de la API** (Swagger) en http://localhost:8080/api/docs:

![swagger](03-swagger.png)
![endpoints](03-swagger-endpoints.png)

**Adminer**, con los datos de la tabla `tareas` en PostgreSQL:

![adminer](04-adminer.png)

**Prueba de persistencia**: `docker compose down` elimina contenedores y redes, pero **no** el volumen
`db_data`. Después de `docker compose up`, la tarea *Prueba de persistencia* sigue en la base.

![persistencia terminal](05-persistencia-terminal.png)
![persistencia web](05-persistencia-web.png)

## 2. Máquina virtual Ubuntu Server (otra computadora)

Se creó una VM nueva en VMware (2 CPU, 4 GB RAM, 25 GB de disco, red NAT) con Ubuntu Server 26.04.1 LTS.
Ahí se instalaron Docker y Git, se clonó el repositorio desde GitHub y se ejecutó `./scripts/evidencia.sh`.

![vmware](09-vmware.png)

**Archivo de evidencia**: [`evidencia-tareas-vm-20261213-183056.txt`](evidencia-tareas-vm-20261213-183056.txt).
Muestra el host (`tareas-vm`), el sistema operativo, las versiones de Docker y el commit de GitHub desplegado.

![evidencia txt](07-vm-evidencia-txt.png)

**Resultado del script**: pruebas de endpoints y persistencia OK.

![vm terminal](07-vm-terminal.png)

**La aplicación servida desde la VM**, abierta desde el navegador de Windows en `http://192.168.147.130:8080`:

![vm web](08-vm-web.png)

**Copia del archivo de evidencia** de la VM a Windows con `scp`:

![scp](08-vm-scp.png)

## 3. GitHub Actions

En cada push, el workflow levanta el stack en una máquina limpia de GitHub, corre las pruebas
y verifica la persistencia (`down` / `up`).

![github actions](06-github-actions.png)
