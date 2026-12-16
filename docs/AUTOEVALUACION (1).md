# Autoevaluación

Repositorio: https://github.com/Sebabarrios1/tareas-pyme

Puntaje de 1 a 4 (1 no cumple, 2 parcial, 3 cumple, 4 supera).

| Requisito | Dónde está | Puntaje |
|---|---|:---:|
| API con tareas y estados ToDo / Doing / Done | `api/app/main.py` | 4 |
| Base de datos con volumen | `docker-compose.yml`, capturas 05 | 4 |
| Admin web | Adminer, captura 04 | 3 |
| Al menos dos contenedores | son cuatro: web, api, db y adminer | 4 |
| Redes Docker | redes frontend y backend | 4 |
| .env para datos sensibles | `.env.example` | 3 |
| docker-compose comentado | `docker-compose.yml` | 3 |
| Dockerfile propio | `api/Dockerfile`, `web/Dockerfile` | 4 |
| README con instrucciones | `README.md` | 3 |
| Evidencia funcionando | carpeta `evidencia` | 3 |
| Despliegue en otra computadora | VM Ubuntu, capturas 07 a 09 y el .txt | 4 |
| Documento de decisiones | `docs/DECISIONES.md` | 3 |
| Diagrama | `docs/arquitectura.png` | 3 |
| Bonus curl | README y `scripts/smoke-test.sh` | 4 |
| Bitácora | `docs/BITACORA.md` | 3 |

Además de lo que pedía la consigna, el proyecto tiene healthchecks para que los servicios arranquen en orden, la base en una red interna sin acceso desde afuera, la API sin puerto publicado (se entra por Nginx), un reporte por estado y por responsable con exportación a CSV y un workflow de GitHub Actions que prueba todo en cada push.

## Preguntas

**¿Qué pasa con los datos si hago `docker compose down`? ¿Y con `down -v`?**

Con `down` se borran los contenedores y las redes, pero el volumen `db_data` queda. Cuando vuelvo a levantar, Postgres encuentra los datos y está todo como antes. Lo probé con la tarea "Prueba de persistencia". Con `-v` se borra también el volumen, así que se pierde todo y la base arranca de cero con el `init.sql`.

**¿Por qué la API se conecta a `db` y no a `localhost`?**

Porque cada contenedor tiene su propia red. Dentro del contenedor de la API, `localhost` es la misma API. Compose arma un DNS interno donde el nombre de cada servicio apunta a su contenedor, entonces `db` llega a la base.

**¿Para qué sirve el build multi-stage?**

En la primera etapa se instalan las dependencias y a la imagen final pasa solo lo necesario para correr. Queda más liviana y con menos cosas que puedan tener vulnerabilidades.

**¿Qué diferencia hay entre contenedores y máquinas virtuales?**

La VM tiene su propio sistema operativo y su kernel, por eso pesa varios gigas y tarda en arrancar (lo vi instalando Ubuntu). El contenedor usa el kernel del host y solo lleva la aplicación con lo que necesita, así que arranca en segundos. La VM aísla más. En este trabajo usé las dos: Docker corriendo adentro de una VM.

**¿Qué le agregaría para usarlo en serio en la pyme?**

Login de usuarios, HTTPS, backups automáticos (el script de backup hoy es manual) y manejar las contraseñas con Docker secrets en vez de variables de entorno.

## Nota

Me pongo un 9. Cumplí todo lo que pedía la consigna, más algunos extras, y lo probé en tres entornos distintos. No me pongo 10 porque el código lo generé en gran parte con IA. Mi parte fue más que nada el despliegue, resolver los problemas y comprobar que todo funcionara.
