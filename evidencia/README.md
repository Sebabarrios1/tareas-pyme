# Evidencia del despliegue

Poné en esta carpeta lo siguiente antes de entregar.

## Computadora 1 (desarrollo)

- [ ] `01-compose-ps.png` — terminal con `docker compose ps` (los 4 servicios *healthy*).
- [ ] `02-web.png` — http://localhost:8080 con el tablero ToDo / Doing / Done.
- [ ] `03-swagger.png` — http://localhost:8080/api/docs.
- [ ] `04-adminer.png` — Adminer mostrando la tabla `tareas`.
- [ ] `05-persistencia.png` — terminal: crear tarea → `docker compose down` → `up` → la tarea sigue.
- [ ] `06-github-actions.png` — pestaña *Actions* del repo con el workflow en verde.

## Computadora 2 (otra PC)

1. Instalar Docker Desktop (o Docker Engine) y Git.
2. Clonar el repo y crear `.env`:
   ```bash
   git clone https://github.com/TU_USUARIO/tareas-pyme.git
   cd tareas-pyme
   cp .env.example .env
   ```
3. Correr el script de evidencia:
   - Linux / macOS / Git Bash: `./scripts/evidencia.sh`
   - Windows PowerShell: `powershell -ExecutionPolicy Bypass -File .\scripts\evidencia.ps1`
4. Guardar:
   - [ ] el archivo `evidencia-<equipo>-<fecha>.txt` que genera el script,
   - [ ] `07-otra-pc-terminal.png` — captura de la terminal donde se ve el nombre del equipo,
   - [ ] `08-otra-pc-web.png` — la web abierta en esa PC (el pie muestra el contenedor que atendió).
5. Subir esos archivos al repo desde cualquiera de las dos PCs (`git add evidencia/ && git commit && git push`).

> Tip: el nombre del equipo (`hostname`) y la fecha en el `.txt` son lo que demuestra
> que el despliegue se hizo en otra computadora distinta a la de desarrollo.
