-- ============================================================
-- SET 2 — TIENDA RELACIONAL (nivel intermedio)
-- Módulos del curso: 05 y 06 (JOIN, GROUP BY, HAVING)
-- Incluye clientes SIN pedidos a propósito (para LEFT JOIN).
-- Cargar con: sqlite3 tienda2.db < datasets/02_tienda_relacional.sql
-- ============================================================

DROP TABLE IF EXISTS pedido_detalle;
DROP TABLE IF EXISTS pedidos;
DROP TABLE IF EXISTS productos;
DROP TABLE IF EXISTS clientes;

CREATE TABLE clientes (
  id     INTEGER PRIMARY KEY,
  nombre TEXT NOT NULL,
  email  TEXT NOT NULL UNIQUE,
  ciudad TEXT
);

CREATE TABLE productos (
  id        INTEGER PRIMARY KEY,
  nombre    TEXT NOT NULL,
  categoria TEXT NOT NULL,
  precio    REAL NOT NULL CHECK (precio > 0)
);

CREATE TABLE pedidos (
  id         INTEGER PRIMARY KEY,
  cliente_id INTEGER NOT NULL REFERENCES clientes(id),
  fecha      TEXT NOT NULL,          -- formato YYYY-MM-DD
  estado     TEXT NOT NULL           -- 'pendiente' | 'enviado' | 'entregado'
             CHECK (estado IN ('pendiente', 'enviado', 'entregado'))
);

CREATE TABLE pedido_detalle (
  pedido_id   INTEGER NOT NULL REFERENCES pedidos(id),
  producto_id INTEGER NOT NULL REFERENCES productos(id),
  cantidad    INTEGER NOT NULL CHECK (cantidad > 0),
  precio_unit REAL NOT NULL,         -- precio al momento de la venta
  PRIMARY KEY (pedido_id, producto_id)
);

-- ---------- Clientes (6; Jorge Castro NO tiene pedidos, útil para LEFT JOIN) ----------
INSERT INTO clientes (id, nombre, email, ciudad) VALUES
  (1, 'Ana Pérez',   'ana@mail.com',    'Santiago'),
  (2, 'Luis Soto',   'luis@mail.com',   'Valparaíso'),
  (3, 'Marta Ruiz',  'marta@mail.com',  'Concepción'),
  (4, 'Pedro Díaz',  'pedro@mail.com',  'Santiago'),
  (5, 'Carmen Vega', 'carmen@mail.com', 'La Serena'),
  (6, 'Jorge Castro','jorge@mail.com',  'Temuco');

-- ---------- Productos ----------
INSERT INTO productos (id, nombre, categoria, precio) VALUES
  (1,  'Notebook',     'Tecnología', 850.00),
  (2,  'Mouse',        'Tecnología', 25.00),
  (3,  'Teclado',      'Tecnología', 48.00),
  (4,  'Monitor',      'Tecnología', 210.00),
  (5,  'Silla Oficina','Hogar',      95.00),
  (6,  'Lámpara',      'Hogar',      30.00),
  (7,  'Escritorio',   'Hogar',      150.00),
  (8,  'Cafetera',     'Cocina',     60.00);

-- ---------- Pedidos ----------
INSERT INTO pedidos (id, cliente_id, fecha, estado) VALUES
  (1001, 1, '2024-01-15', 'entregado'),
  (1002, 2, '2024-02-03', 'entregado'),
  (1003, 1, '2024-02-20', 'enviado'),
  (1004, 3, '2024-03-05', 'entregado'),
  (1005, 4, '2024-03-18', 'pendiente'),
  (1006, 2, '2024-04-02', 'entregado'),
  (1007, 5, '2024-04-25', 'enviado'),
  (1008, 3, '2024-05-10', 'entregado');

-- ---------- Detalle de pedidos ----------
INSERT INTO pedido_detalle (pedido_id, producto_id, cantidad, precio_unit) VALUES
  (1001, 1, 1, 850.00),   -- Ana: Notebook
  (1001, 2, 2, 25.00),    -- Ana: 2 Mouse
  (1002, 3, 1, 48.00),    -- Luis: Teclado
  (1003, 4, 1, 210.00),   -- Ana: Monitor
  (1003, 6, 2, 30.00),    -- Ana: 2 Lámparas
  (1004, 5, 1, 95.00),    -- Marta: Silla
  (1004, 8, 1, 60.00),    -- Marta: Cafetera
  (1005, 7, 1, 150.00),   -- Pedro: Escritorio
  (1006, 2, 3, 25.00),    -- Luis: 3 Mouse
  (1006, 3, 1, 48.00),    -- Luis: Teclado
  (1007, 1, 1, 850.00),   -- Carmen: Notebook
  (1008, 8, 2, 60.00);    -- Marta: 2 Cafeteras