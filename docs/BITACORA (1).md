# Bitácora

## Uso de IA

Usé Claude (de Anthropic) durante todo el trabajo. Le pasé la consigna y el material de la materia y le pedí que armara el proyecto: la API, la página web, los Dockerfile, el docker-compose, los scripts de prueba, el diagrama y una primera versión de la documentación.

Después lo usé más que nada como guía. Publicar el repo, levantar todo, probarlo, sacar las capturas y montar la máquina virtual lo hice yo. Cada vez que algo fallaba le mandaba una captura del error y lo resolvíamos.

Cómo fue, más o menos en orden:

- **29/11** – Le pedí el proyecto completo a partir de la consigna. Revisé la estructura y los archivos principales antes de subirlo.
- **13/12** – Creé el repositorio con GitHub Desktop y lo publiqué. Me quedó privado sin querer, así que lo pasé a público desde Settings.
- **13/12** – El primer workflow de GitHub Actions falló. Claude revisó el repo y encontró que los scripts .sh habían perdido el permiso de ejecución al descomprimir el proyecto en Windows. Lo corregí con `git update-index --chmod=+x`, controlé que quedaran en 100755 y el segundo workflow pasó.
- **13/12** – Levanté el proyecto en mi PC con Docker Desktop. Probé la web, Swagger y Adminer, creé una tarea, la moví a Doing, bajé y volví a levantar los contenedores y la tarea seguía ahí.
- **13/12** – Para probarlo en otra computadora armé una VM en VMware con Ubuntu Server 26.04.1, le instalé Docker, cloné el repo desde GitHub y corrí el script de evidencia. Pasó todo, incluida la prueba de persistencia. El archivo de resultados lo pasé a Windows con scp.
- **13/12** – Claude me ayudó a ordenar las capturas y a redactar esta bitácora y la autoevaluación. Las revisé antes de entregar.

## Decisiones propias

- Para el despliegue en "otra computadora" usé una máquina virtual en lugar de otra PC. Me pareció la mejor opción porque es justamente lo que vimos en los primeros módulos, y así quedan juntas las dos cosas: máquinas virtuales y contenedores.
- Elegí Ubuntu Server 26.04 LTS y no la 26.10, porque la LTS tiene soporte por cinco años y es la que se usa en servidores.
- Instalé la versión sin entorno gráfico y la manejé por SSH desde Windows. Consume menos y me dejaba copiar y pegar los comandos.
- Dejé el repo público para que se pueda ver sin invitación.

## Problemas que tuve

- **Falló el primer CI.** Los scripts perdieron el permiso de ejecución al pasar por Windows. Lo resolví marcándolos como ejecutables en Git.
- **Pegar comandos en Git Bash.** Al pegar se agregaban caracteres raros (`^[[200~`, `~`) y los comandos daban error. Terminé escribiéndolos a mano, y en la VM usé PowerShell con SSH, donde pegar funciona bien.
- **El .env.** Al cambiar la contraseña borré sin querer el `DB_PASSWORD=` y quedó solo la clave. Lo vi antes de levantar el proyecto.
- **Adminer no conectaba.** Tenía seleccionado MySQL en vez de PostgreSQL.
- **Las capturas no aparecían en GitHub.** Había hecho el commit pero no el push.
- **La IP de la VM cambió** después de reiniciar (de .129 a .130). La asigna el DHCP de la red NAT de VMware. Usé la que muestra Ubuntu al iniciar sesión.

## Reflexión

Lo que más me sirvió fue ver el mismo repositorio funcionando igual en tres lugares: mi PC, una VM que armé desde cero y la máquina de GitHub Actions. Ahí terminé de entender para qué sirve Docker, porque todo lo que necesita el sistema está en el Dockerfile y en el compose, no en la configuración de cada máquina.

También me quedó clara la diferencia entre borrar los contenedores y borrar los datos. Con `docker compose down` el volumen queda, y por eso las tareas seguían ahí.

La IA me ahorró mucho tiempo con el código, pero muchos de los problemas no eran de código: permisos al pasar de Windows a Linux, la IP de la VM, la diferencia entre commit y push. Esos los tuve que entender para poder seguir. Lo que más me costó fue Git y la terminal de Linux.

## Fuentes

- Material de la materia: módulos 1 a 4, presentaciones de Docker y la consigna de referencia 2025.
- Documentación de Docker: Dockerfile, builds multi-stage, Compose, redes e instalación en Ubuntu (docs.docker.com).
- Páginas de las imágenes oficiales en Docker Hub: postgres, adminer y nginx.
- Documentación de FastAPI, sección "Behind a proxy".
- Documentación de GitHub Actions.
- Descarga de Ubuntu Server (ubuntu.com/download/server).
