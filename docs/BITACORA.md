# Bitácora de uso de IA y fuentes consultadas

> Completar las partes marcadas con **[COMPLETAR]** antes de entregar. La bitácora tiene
> que reflejar lo que realmente hiciste vos: qué pediste, qué aceptaste, qué cambiaste
> y cómo lo comprobaste.

## 1. Uso de herramientas de IA

| # | Fecha | Herramienta | Qué se pidió | Qué se obtuvo | Qué verifiqué / modifiqué yo |
|---|-------|-------------|--------------|---------------|------------------------------|
| 1 | 29/11/2026 | Claude (Anthropic) | A partir de la consigna del TP y el material del curso: elegir stack, armar Dockerfiles, `docker-compose.yml`, scripts de prueba y evidencia, diagrama y documentación. | Proyecto completo: API FastAPI, frontend Nginx, `init.sql`, compose con 2 redes y volumen, workflow de GitHub Actions, scripts `smoke-test`, `evidencia` y `backup`, diagrama SVG/PNG y borradores de README, decisiones, bitácora y autoevaluación. La IA probó la API contra un PostgreSQL 16 local (todas las pruebas de `smoke-test.sh` pasaron) y validó el compose con `docker compose config`; **no pudo** construir ni levantar los contenedores en su entorno. | **[COMPLETAR]** Ej.: leí cada archivo; levanté el stack en mi PC con `docker compose up`; corrí `smoke-test.sh`; probé la persistencia; cambié X porque Y. |
| 2 | **[COMPLETAR]** | | | | |
| 3 | **[COMPLETAR]** | | | | |

### Decisiones que tomé yo (no la IA)

- **[COMPLETAR]** Ej.: elegí PostgreSQL sobre MySQL porque…
- **[COMPLETAR]** Ej.: decidí no exponer el puerto de la base porque…

### Errores o problemas encontrados y cómo los resolví

| Problema | Causa | Solución |
|----------|-------|----------|
| **[COMPLETAR]** Ej.: puerto 8080 ocupado | otra app usaba el puerto | cambié `WEB_PORT` en `.env` |
| | | |

### Reflexión breve

**[COMPLETAR]** 3–5 líneas: qué aprendiste, qué partes entendés bien y cuáles te
costaron, en qué la IA ayudó y en qué hubo que corregirla.

## 2. Fuentes consultadas

Material de la cátedra:
- Entornos Virtualizados — Módulos 1 a 4 (material de estudio).
- Presentación "Docker: Installation and Basic Commands" (conceptos de imagen,
  contenedor, Dockerfile, Docker Hub y comandos básicos).
- Enunciado "TP 2025: Mini Plataforma Web con Persistencia y Escalabilidad".

Documentación oficial de referencia:
- Docker — Dockerfile reference: https://docs.docker.com/reference/dockerfile/
- Docker — Multi-stage builds: https://docs.docker.com/build/building/multi-stage/
- Docker Compose — Compose file reference: https://docs.docker.com/reference/compose-file/
- Docker Compose — Networking: https://docs.docker.com/compose/how-tos/networking/
- Imagen oficial de PostgreSQL (variables e `initdb.d`): https://hub.docker.com/_/postgres
- Imagen oficial de Adminer: https://hub.docker.com/_/adminer
- Imagen oficial de Nginx: https://hub.docker.com/_/nginx
- FastAPI — Behind a proxy (`root_path`): https://fastapi.tiangolo.com/advanced/behind-a-proxy/
- GitHub Actions — Publishing Docker images: https://docs.github.com/actions/publishing-packages/publishing-docker-images

**[COMPLETAR]** Agregar cualquier otra página, video o foro que hayas usado.
