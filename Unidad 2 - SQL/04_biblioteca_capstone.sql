-- ============================================================
-- SET 4 — BIBLIOTECA (capstone / proyecto final)
-- Combina TODO el curso: JOIN de 3 tablas, agregaciones,
-- subconsultas, CTE y ejercicios DML (INSERT/UPDATE/DELETE).
-- Cargar con: sqlite3 biblioteca.db < datasets/04_biblioteca_capstone.sql
-- ============================================================

DROP TABLE IF EXISTS prestamos;
DROP TABLE IF EXISTS libros;
DROP TABLE IF EXISTS autores;
DROP TABLE IF EXISTS socios;

CREATE TABLE socios (
  id           INTEGER PRIMARY KEY,
  nombre       TEXT NOT NULL,
  email        TEXT NOT NULL UNIQUE,
  fecha_alta   TEXT NOT NULL            -- YYYY-MM-DD
);

CREATE TABLE autores (
  id      INTEGER PRIMARY KEY,
  nombre  TEXT NOT NULL,
  pais    TEXT
);

CREATE TABLE libros (
  id         INTEGER PRIMARY KEY,
  titulo     TEXT NOT NULL,
  autor_id   INTEGER NOT NULL REFERENCES autores(id),
  anio       INTEGER NOT NULL,
  genero     TEXT NOT NULL,
  disponible INTEGER NOT NULL DEFAULT 1 CHECK (disponible IN (0, 1))
);

CREATE TABLE prestamos (
  id        INTEGER PRIMARY KEY,
  socio_id  INTEGER NOT NULL REFERENCES socios(id),
  libro_id  INTEGER NOT NULL REFERENCES libros(id),
  fecha     TEXT NOT NULL,              -- YYYY-MM-DD (inicio)
  devuelto  TEXT                        -- NULL = aún no devuelve
);

-- ---------- Socios ----------
INSERT INTO socios (id, nombre, email, fecha_alta) VALUES
  (1, 'Ana Pérez',   'ana@mail.com',    '2023-03-10'),
  (2, 'Luis Soto',   'luis@mail.com',   '2023-05-22'),
  (3, 'Marta Ruiz',  'marta@mail.com',  '2024-01-15'),
  (4, 'Pedro Díaz',  'pedro@mail.com',  '2024-06-01');

-- ---------- Autores ----------
INSERT INTO autores (id, nombre, pais) VALUES
  (1, 'Gabriel García Márquez', 'Colombia'),
  (2, 'Julio Cortázar',         'Argentina'),
  (3, 'Isabel Allende',         'Chile'),
  (4, 'Mario Vargas Llosa',     'Perú'),
  (5, 'Samuel Beckett',         'Irlanda');

-- ---------- Libros ----------
INSERT INTO libros (id, titulo, autor_id, anio, genero, disponible) VALUES
  (1, 'Cien años de soledad',        1, 1967, 'Realismo mágico', 0),
  (2, 'Rayuela',                     2, 1963, 'Novela',          1),
  (3, 'La casa de los espíritus',   3, 1982, 'Novela',          0),
  (4, 'La ciudad y los perros',     4, 1963, 'Novela',          1),
  (5, 'El amor en los tiempos del cólera', 1, 1985, 'Novela',    1),
  (6, 'Bestiario',                  2, 1951, 'Cuento',          1),
  (7, 'Esperando a Godot',          5, 1952, 'Teatro',          0);

-- ---------- Préstamos (algunos sin devolver = NULL) ----------
INSERT INTO prestamos (id, socio_id, libro_id, fecha, devuelto) VALUES
  (1, 1, 1, '2024-09-01', '2024-09-15'),  -- Ana, devuelto
  (2, 1, 3, '2024-10-05', NULL),          -- Ana, pendiente
  (3, 2, 7, '2024-10-10', NULL),          -- Luis, pendiente
  (4, 2, 2, '2024-08-20', '2024-08-28'),  -- Luis, devuelto
  (5, 3, 1, '2024-11-01', NULL),          -- Marta, pendiente
  (6, 4, 4, '2024-07-12', '2024-07-25'),  -- Pedro, devuelto
  (7, 3, 5, '2024-11-20', NULL);          -- Marta, pendiente