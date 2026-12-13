# =====================================================================
# Imagen del frontend: Nginx sirviendo la interfaz + proxy hacia la API
# =====================================================================
FROM nginx:1.27-alpine

LABEL org.opencontainers.image.title="tareas-pyme-web"

# Reemplaza la configuración por defecto por la nuestra.
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY public/ /usr/share/nginx/html/

EXPOSE 80

HEALTHCHECK --interval=10s --timeout=3s --retries=3 \
  CMD wget -qO- http://127.0.0.1/nginx-health || exit 1
