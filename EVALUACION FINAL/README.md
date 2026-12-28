markdown
# Clínica Aleph — Análisis de Carga Crónica y Concentración de Atenciones (P4)

Proyecto final del Diplomado en Ciencia de Datos (UCSC 2026). Se analiza la red ficticia de 4 consultorios de **Clínica Aleph** (~9.700 registros de atenciones 2024–2025, 3.200 pacientes y 7 profesionales) para responder la pregunta de negocio **P4**:

> **¿Qué pacientes concentran el 80 % de las atenciones? Rol de las patologías crónicas (Pareto).**

---

## 1. Estructura del Repositorio

```text
├── data/
│   ├── original/                     # Datasets crudos sin modificar (atenciones, pacientes, agenda)
│   └── procesada/                    # Datasets limpios individuales, revisión y maestro unificado (9.500 filas)
├── notebooks/
│   ├── H1_exploracion.ipynb          # Diccionario de datos, diagnóstico de calidad, hipótesis y gráficos
│   └── H2_analisis.ipynb             # Pipeline de limpieza reproducible, unificación y análisis P4
├── resultados/                       # Tablas de respaldo (Pareto, decisiones) y gráficos exportados (.png)
├── backend/
│   ├── main.py                       # API REST en FastAPI conectada a SQLite
│   └── clinica.db                    # Base de datos SQLite generada desde el pipeline limpio
├── frontend/                         # Tablero interactivo en React + Vite + Recharts
├── .gitignore                        # Exclusión de node_modules, entornos virtuales y caché
├── requirements.txt                  # Dependencias exactas de Python
└── README.md                         # Documentación, instrucciones de ejecución y registro de uso de IA
```

---

## 2. Hallazgos Principales (Respuesta a P4)

1. **Efecto del paciente atípico (`PK-03192`):** En el dataset existe un registro extremo (`PK-03192`, paciente de 8 años de Cerrillos con hipertensión) que acumula **8.453 atenciones (89,0 % del total)**. Por ello, el análisis y la aplicación incorporan un **análisis de sensibilidad** (con y sin `PK-03192`).
2. **Distribución real sin el outlier:** Al excluir `PK-03192`, las **1.047 atenciones restantes** se distribuyen entre **8 pacientes activos** (de 3.200 inscritos), donde el **80 % de las atenciones** se concentra en **13 pacientes (52 % de los usuarios activos)**.
3. **Rol de las patologías crónicas (HTA, Diabetes, Asma):** Los pacientes con al menos una condición crónica presentan una mayor recurrencia promedio de consultas y predominan en controles de *Medicina General* y *Cardiovascular*, evidenciando la necesidad de seguimiento preventivo diferenciado.

---

## 3. Cómo Ejecutar el Proyecto (Entorno Limpio)

### Paso 1: Clonar e instalar dependencias de Python
```bash
git clone <URL_DE_TU_REPOSITORIO>
cd "EVALUACION FINAL"
python -m venv .venv
source .venv/bin/activate      # En Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

### Paso 2: Ejecutar los Notebooks (H1 y H2)
```bash
jupyter notebook notebooks/
```
Ejecutar `H1_exploracion.ipynb` y luego `H2_analisis.ipynb` (*Restart & Run All*) para reproducir la limpieza, generar `data/procesada/datos_unificados.csv`, exportar los gráficos a `resultados/` y actualizar `backend/clinica.db`.

### Paso 3: Levantar el Backend (FastAPI)
Ubicado dentro de la carpeta `EVALUACION FINAL`:
```bash
cd backend
uvicorn main:app --reload --port 8000
```
* Documentación interactiva disponible en: `http://localhost:8000/docs`

### Paso 4: Levantar el Frontend (React)
En una segunda terminal,también ubicado dentro de la carpeta `EVALUACION FINAL`:
```bash
cd frontend
npm install
npm run dev
```
* Abrir en el navegador: `http://localhost:5173`
* **Si se ejecuta en GitHub Codespaces:** En la pestaña inferior **PORTS**, cambiar la visibilidad de los puertos **8000** y **5173** a **Public** antes de abrir la página.

---

## 4. Decisiones de Limpieza Documentadas (H2)

| Tabla | Problema detectado | Acción aplicada | Justificación | Filas afectadas |
| :--- | :--- | :--- | :--- | :--- |
| `atenciones` | Registros duplicados exactos (`id_atencion`) | Eliminación con `drop_duplicates()` | Evitar doble conteo de atenciones | ~200 filas eliminadas (9.700 → 9.500) |
| `atenciones` | Fechas mixtas (`YYYY-MM-DD` y `DD/MM/YYYY`) | Estandarización con `pd.to_datetime(..., format='mixed')` | Permitir cálculos temporales consistentes | Toda la columna `fecha_atencion` |
| `atenciones` | Valor centinela `999` en `espera_min` | Reemplazo por `NaN` | `999` representa dato faltante/error de sistema y distorsiona promedios | ~50 registros |
| `atenciones` | Variantes de texto en `especialidad` (`MED GEN`, `cardio`, `GINECO`, `trauma`) | Mapeo al catálogo oficial de `agenda.csv` | Unificar categorías para cruces y agregaciones | ~1.150 registros |
| `pacientes` | Texto y espacios en `edad` (`"33 años"`, `"20,"`) y outlier `140` años (`PK-00008`) | Limpieza con regex a entero (`Int64`) y bandera `edad_atipica` | Conservar el paciente sin sesgar promedios etarios | ~25 registros limpios + 1 atípico |
| `pacientes` | Variantes en `comuna` (`ÑUÑOA`, `nuñoa`, `Nunoa`) | Normalización con `.str.title()` y reemplazo a `Ñuñoa` | Evitar fragmentación geográfica | ~35 registros |

---

## 5. Registro Transparente de Uso de IA (IA como ayudante)

Se utilizó inteligencia artificial generativa únicamente como asistente técnico para revisar sintaxis, optimizar consultas y depurar errores de rutas, manteniendo mi autoría sobre el diseño analítico, las reglas de limpieza y la validación de resultados:
| # | Consulta realizada a la IA (Prompt) | Rol de asistencia | Decisión, ajuste y validación humana (Autoría) |
| :--- | :--- | :--- | :--- |
| **1** | *"Revisa mi diagnóstico de calidad y código en Python para H1 y H2 sobre atenciones, pacientes y agenda. Necesito mantener una estructura sencilla y clara para explicar cada bloque."* | Revisión de sintaxis y sugerencia de expresiones regulares para limpiar edades y fechas mixtas. | Definí las reglas de negocio (mantener `PK-00008` con bandera `edad_atipica`, reemplazar centinelas `999` por `NaN`), ajusté la unificación de comunas (`Nunoa` -> `Ñuñoa`) y diseñé el análisis de sensibilidad para `PK-03192`. |
| **2** | *"¿Cómo puedo validar con `assert` en Python que el cruce (`LEFT JOIN`) entre mis tres CSV limpios no multiplique filas antes de exportarlos a SQLite?"* | Validación de buenas prácticas para control de integridad referencial en `pandas` y `sqlite3`. | Implementé las verificaciones de unicidad sobre `id_paciente` y `profesional`, confirmando que `datos_unificados.csv` mantuviera exactamente las 9.500 filas válidas. |
| **3** | *"Ayúdame a estructurar los endpoints en FastAPI y los componentes en React para consultar mi tabla `maestro` en SQLite y visualizar la curva de Pareto de P4 con un filtro para el paciente atípico."* | Apoyo en estructura de rutas REST (`FastAPI`) y configuración de gráficos (`Recharts`). | Diseñé la lógica de cálculo del 80 % acumulado, probé cada endpoint en `/docs`, validé que el filtro recalculara los porcentajes en tiempo real y fijé las dependencias en `requirements.txt`. |