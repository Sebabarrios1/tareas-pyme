# =====================================================================
# Imagen de la API (FastAPI) — build en dos etapas (multi-stage)
# =====================================================================

# ---------- Etapa 1: instalar dependencias en un entorno virtual -------
FROM python:3.12-slim AS builder

WORKDIR /build
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Se copia SOLO requirements.txt primero: si el código cambia pero las
# dependencias no, Docker reutiliza esta capa de la caché y el build es rápido.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt


# ---------- Etapa 2: imagen final, liviana y sin herramientas de build --
FROM python:3.12-slim

LABEL org.opencontainers.image.title="tareas-pyme-api" \
      org.opencontainers.image.description="API de tareas (ToDo/Doing/Done) - TP Entornos Virtualizados"

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/venv/bin:$PATH"

# Usuario sin privilegios: si alguien comprometiera la app, no sería root.
RUN useradd --create-home --uid 10001 appuser

WORKDIR /app
COPY --from=builder /opt/venv /opt/venv
COPY app ./app

USER appuser
EXPOSE 8000

# Docker marca el contenedor como "healthy" sólo si /health responde 200
# (es decir, si la API está viva Y llega a la base de datos).
HEALTHCHECK --interval=10s --timeout=3s --start-period=10s --retries=5 \
  CMD python -c "import urllib.request,sys; sys.exit(0 if urllib.request.urlopen('http://127.0.0.1:8000/health').status==200 else 1)"

# --root-path /api: la API se publica detrás de Nginx bajo /api
# (así la documentación Swagger funciona en http://localhost:8080/api/docs).
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000", "--root-path", "/api", "--proxy-headers"]
