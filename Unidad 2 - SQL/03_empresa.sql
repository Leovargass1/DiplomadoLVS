-- ============================================================
-- SET 3 — EMPRESA (nivel avanzado)
-- Módulos del curso: 07 y repaso general (subconsultas, CTE,
-- WITH RECURSIVE para la jerarquía de jefes).
-- Cargar con: sqlite3 empresa.db < datasets/03_empresa.sql
-- ============================================================

DROP TABLE IF EXISTS asignaciones;
DROP TABLE IF EXISTS proyectos;
DROP TABLE IF EXISTS empleados;
DROP TABLE IF EXISTS departamentos;

CREATE TABLE departamentos (
  id      INTEGER PRIMARY KEY,
  nombre  TEXT NOT NULL UNIQUE
);

CREATE TABLE empleados (
  id            INTEGER PRIMARY KEY,
  nombre        TEXT NOT NULL,
  email         TEXT NOT NULL UNIQUE,
  salario       REAL NOT NULL CHECK (salario > 0),
  departamento_id INTEGER REFERENCES departamentos(id),
  jefe_id       INTEGER REFERENCES empleados(id)   -- auto-referencia: jerarquía
);

CREATE TABLE proyectos (
  id              INTEGER PRIMARY KEY,
  nombre          TEXT NOT NULL,
  presupuesto     REAL NOT NULL CHECK (presupuesto > 0),
  departamento_id INTEGER REFERENCES departamentos(id)
);

CREATE TABLE asignaciones (
  empleado_id INTEGER NOT NULL REFERENCES empleados(id),
  proyecto_id INTEGER NOT NULL REFERENCES proyectos(id),
  horas       INTEGER NOT NULL CHECK (horas > 0),
  PRIMARY KEY (empleado_id, proyecto_id)
);

-- ---------- Departamentos ----------
INSERT INTO departamentos (id, nombre) VALUES
  (1, 'TI'),
  (2, 'Ventas'),
  (3, 'Marketing'),
  (4, 'Recursos Humanos');

-- ---------- Empleados (jerarquía: 1 CEO → gerentes → analistas) ----------
INSERT INTO empleados (id, nombre, email, salario, departamento_id, jefe_id) VALUES
  (1,  'Roberto Fuentes', 'roberto@empresa.com', 3000.00, NULL,  NULL), -- CEO
  (2,  'Claudia Reyes',   'claudia@empresa.com', 2200.00, 1,    1),     -- Gerente TI
  (3,  'Ignacio Bravo',   'ignacio@empresa.com', 2100.00, 2,    1),     -- Gerente Ventas
  (4,  'Paula Miranda',   'paula@empresa.com',   2000.00, 3,    1),     -- Gerente Marketing
  (5,  'Diego Torres',    'diego@empresa.com',   1400.00, 1,    2),     -- Dev Sr
  (6,  'Valentina Silva', 'valentina@empresa.com', 1300.00, 1,  2),     -- Dev Sr
  (7,  'Matías Rojas',    'matias@empresa.com',  950.00,  1,    5),     -- Dev Jr
  (8,  'Fernanda López',  'fernanda@empresa.com', 900.00, 1,    6),     -- Dev Jr
  (9,  'Ricardo Salas',   'ricardo@empresa.com', 1200.00, 2,    3),     -- Vendedor Sr
  (10, 'Camila Herrera',  'camila@empresa.com',  1000.00, 2,    3),     -- Vendedor
  (11, 'José Pinto',      'jose@empresa.com',    850.00,  2,    9),     -- Vendedor Jr
  (12, 'Antonia Garrido', 'antonia@empresa.com', 1100.00, 3,    4);     -- Diseñadora

-- ---------- Proyectos ----------
INSERT INTO proyectos (id, nombre, presupuesto, departamento_id) VALUES
  (1, 'Migración a la nube',   50000.00, 1),
  (2, 'App móvil ventas',      35000.00, 2),
  (3, 'Rediseño de marca',     20000.00, 3),
  (4, 'Portal de RRHH',        15000.00, 4),
  (5, 'Campaña veraniega',     10000.00, 3);

-- ---------- Asignaciones ----------
INSERT INTO asignaciones (empleado_id, proyecto_id, horas) VALUES
  (5,  1, 120),
  (6,  1, 100),
  (7,  1, 80),
  (8,  1, 60),
  (9,  2, 90),
  (10, 2, 110),
  (11, 2, 70),
  (5,  2, 40),   -- un dev también apoya la app móvil
  (12, 3, 130),
  (6,  3, 30),
  (12, 5, 80),
  (10, 5, 25);