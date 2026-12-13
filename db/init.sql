-- =====================================================================
-- Script de inicialización de la base de datos "tareas".
-- Lo ejecuta la imagen oficial de PostgreSQL automáticamente la PRIMERA
-- vez que arranca con el volumen vacío (carpeta /docker-entrypoint-initdb.d).
-- Si el volumen ya tiene datos, este script NO se vuelve a ejecutar.
-- =====================================================================

CREATE TABLE IF NOT EXISTS tareas (
    id              SERIAL PRIMARY KEY,
    titulo          VARCHAR(120) NOT NULL,
    descripcion     TEXT         NOT NULL DEFAULT '',
    responsable     VARCHAR(80)  NOT NULL DEFAULT '',
    -- Los tres estados que pide la consigna. El CHECK impide guardar otros.
    estado          VARCHAR(10)  NOT NULL DEFAULT 'ToDo'
                    CHECK (estado IN ('ToDo', 'Doing', 'Done')),
    creada_en       TIMESTAMPTZ  NOT NULL DEFAULT now(),
    actualizada_en  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_tareas_estado ON tareas (estado);

-- Datos de ejemplo para que la plataforma no arranque vacía.
INSERT INTO tareas (titulo, descripcion, responsable, estado) VALUES
    ('Actualizar lista de precios', 'Cargar los precios de diciembre en el sistema', 'Laura', 'ToDo'),
    ('Responder pedidos pendientes', 'Revisar el mail de ventas y contestar', 'Martín', 'Doing'),
    ('Backup mensual', 'Copia de seguridad de la base de clientes', 'Seba', 'Done');
