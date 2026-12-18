-- ============================================================
-- SET 1 — TIENDA SIMPLE (nivel básico)
-- Módulos del curso: 01 a 04 (SELECT, WHERE, funciones)
-- Cargar con: sqlite3 tienda.db < datasets/01_tienda_simple.sql
-- ============================================================

DROP TABLE IF EXISTS productos;
DROP TABLE IF EXISTS clientes;

CREATE TABLE clientes (
  id              INTEGER PRIMARY KEY,
  nombre          TEXT NOT NULL,
  email           TEXT NOT NULL UNIQUE,
  ciudad          TEXT,
  fecha_registro  TEXT NOT NULL DEFAULT (date('now'))
);

CREATE TABLE productos (
  id        INTEGER PRIMARY KEY,
  nombre    TEXT NOT NULL,
  categoria TEXT NOT NULL,
  marca     TEXT NOT NULL,
  precio    REAL NOT NULL CHECK (precio > 0),
  stock     INTEGER NOT NULL DEFAULT 0,
  activo    INTEGER NOT NULL DEFAULT 1 CHECK (activo IN (0, 1))
);

-- ---------- Clientes ----------
INSERT INTO clientes (id, nombre, email, ciudad, fecha_registro) VALUES
  (1, 'Ana Pérez',   'ana@mail.com',   'Santiago',    '2024-03-15'),
  (2, 'Luis Soto',   'luis@mail.com',  'Valparaíso', '2024-07-22'),
  (3, 'Marta Ruiz',  'marta@mail.com', 'Concepción',  '2025-01-10'),
  (4, 'Pedro Díaz',  'pedro@mail.com', 'Santiago',    '2025-02-28'),
  (5, 'Carmen Vega', 'carmen@mail.com','La Serena',   '2025-06-05'),
  (6, 'Jorge Castro','jorge@mail.com', 'Temuco',      '2025-09-14'),
  (7, 'Sofía Rojas', 'sofia@mail.com', 'Valparaíso', '2025-11-03'),
  (8, 'Andrés Muñoz','andres@mail.com','Concepción',  '2025-12-01');

-- ---------- Productos ----------
INSERT INTO productos (id, nombre, categoria, marca, precio, stock, activo) VALUES
  (1,  'Notebook',        'Tecnología', 'Lenovo',   850.00, 12,  1),
  (2,  'Mouse',           'Tecnología', 'Logitech', 25.00,  80,  1),
  (3,  'Teclado',         'Tecnología', 'Logitech', 48.00,  65,  1),
  (4,  'Monitor',         'Tecnología', 'Samsung',  210.00, 20,  1),
  (5,  'Silla Oficina',   'Hogar',      'IKEA',     95.00,  15,  1),
  (6,  'Lámpara',         'Hogar',      'Philips',  30.00,  40,  1),
  (7,  'Escritorio',      'Hogar',      'IKEA',     150.00, 8,   1),
  (8,  'Cafetera',        'Cocina',     'Oster',    60.00,  25,  1),
  (9,  'Licuadora',       'Cocina',     'Oster',    45.00,  30,  1),
  (10, 'Notebook Pro',    'Tecnología', 'Apple',    1200.00, 5,  1),
  (11, 'Mouse Pad',       'Tecnología', 'Logitech', 8.00,   200, 0),
  (12, 'Audífonos',       'Tecnología', 'HyperX',   75.00,  35,  1),
  (13, 'Teclado Mecánico','Tecnología', 'Redragon', 95.00,  18,  1),
  (14, 'Hervidor',        'Cocina',     'Philips',  38.00,  22,  1);