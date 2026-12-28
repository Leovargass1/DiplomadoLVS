# Clínica Aleph — Análisis de Carga Crónica y Concentración de Atenciones (P4)

Proyecto final del Diplomado en Ciencia de Datos (UCSC 2026). Se analiza la red ficticia de 4 consultorios de **Clínica Aleph** (9.737 registros crudos de atenciones 2024–2025, 3.200 pacientes y 7 profesionales) para responder la pregunta de negocio **P4**:

> **¿Qué pacientes concentran el 80 % de las atenciones? Rol de las patologías crónicas (Pareto).**

---

## 1. Estructura del Repositorio

```text
├── data/
│   ├── original/                     # Datasets crudos sin modificar (atenciones, pacientes, agenda)
│   └── procesada/                    # Datasets limpios, revisión (PK-00008) y maestro unificado (9.500 filas)
├── notebooks/
│   ├── H1_exploracion.ipynb          # Diccionario de datos, diagnóstico de calidad, hipótesis y gráficos
│   └── H2_analisis.ipynb             # Pipeline de limpieza reproducible, unificación y análisis P4
├── resultados/                       # Tablas de respaldo (Pareto, decisiones) y gráficos exportados (.png)
├── backend/
│   ├── main.py                       # API REST en FastAPI conectada a SQLite
│   └── clinica.db                    # Base de datos SQLite generada desde el pipeline limpio
├── frontend/                         # Tablero interactivo en React + Vite
├── requirements.txt                  # Dependencias de Python
└── README.md                         # Documentación, instrucciones de ejecución y registro de uso de IA
```

*(El archivo `.gitignore` se mantiene en la raíz del repositorio.)*

---

## 2. Hallazgos Principales (Respuesta a P4)

1. **Efecto del paciente atípico (`PK-03192`):** En el dataset existe un registro extremo (`PK-03192`, paciente de 8 años de Cerrillos con hipertensión) que acumula **8.453 registros (89,0 % de los 9.500 en `maestro`)**, o **7.100 de las 7.983 atenciones efectivamente realizadas (88,9 %)** al filtrar `estado == 'Atendida'`. Por ello, el análisis y la aplicación incorporan un **análisis de sensibilidad** (con y sin `PK-03192`).
2. **Distribución real sin el outlier:**
   * **En la API / SQLite (`maestro`, todas las citas válidas):** al excluir `PK-03192`, los **1.047 registros restantes** se distribuyen entre **92 pacientes activos** (de **3.199 pacientes válidos** en `pacientes`), donde **8 pacientes (8,7 % de los activos)** concentran más del 80 % (81,1 % acumulado).
   * **En `H2_analisis.ipynb` / `analisis_pareto_p4.csv` (solo `estado == 'Atendida'`):** al excluir `PK-03192`, las **883 atenciones restantes** se distribuyen entre **85 pacientes activos**, donde **8 pacientes (9,4 % de los activos)** concentran más del 80 % (81,3 % acumulado).
3. **Rol de las patologías crónicas (HTA, Diabetes, Asma):** Excluyendo a `PK-03192`, los pacientes con al menos una condición crónica presentan una mayor recurrencia promedio:
   * **En `maestro` (API/SQLite):** **15,3** registros/paciente (398 en 26 pac.) vs. **9,8** sin condición crónica (649 en 66 pac.).
   * **Solo `Atendida` (`analisis_pareto_p4.csv`):** **13,0** atenciones/paciente (324 en 25 pac.) vs. **9,3** sin condición crónica (559 en 60 pac.).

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
En una segunda terminal, también ubicado dentro de la carpeta `EVALUACION FINAL`:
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
| `atenciones` | Registros duplicados | Eliminación con `drop_duplicates()` | Evitar doble conteo de citas | **237** (9.737 → 9.500) |
| `atenciones` | Especialidades mal escritas o abreviadas | Normalización a minúsculas y mapeo al catálogo oficial | Agrupar las 6 especialidades oficiales | **1.001** |
| `atenciones` | Valor centinela `999` en `espera_min` | Reemplazo de `999` por nulo (`NaN`) | `999` representa dato faltante y altera promedios | **214** |
| `atenciones` | Fechas en texto con formatos mixtos | Conversión con `pd.to_datetime()` | Permitir análisis de fechas consistente | **9.500** |
| `pacientes` | Edades nulas o con texto (`"33 años"`) | Limpieza de texto e imputación de nulos desde `fecha_nacimiento` | Recuperar edad válida | **60** |
| `pacientes` | Edad fuera de rango clínico (140 años en `PK-00008`) | Separar a `pacientes_revision.csv` y excluir del análisis | Criterio clínico: no imputar edades inverosímiles sin auditoría (`PK-00008` no tenía citas en `atenciones.csv`) | **1** (3.200 → 3.199) |
| `pacientes` | Comunas con distinta escritura (`Nunoa` / `ÑUÑOA`) | Aplicar `.title()` y normalizar a `Ñuñoa` | Evitar comunas duplicadas en gráficos | **41** |

---

## 5. Registro Transparente de Uso de IA (IA como ayudante)

Se utilizó inteligencia artificial generativa únicamente como asistente técnico para revisar sintaxis, optimizar consultas y depurar errores de rutas, manteniendo mi autoría sobre el diseño analítico, las reglas de limpieza y la validación de resultados:

| # | Consulta realizada a la IA (Prompt) | Rol de asistencia | Decisión, ajuste y validación humana (Autoría) |
| :--- | :--- | :--- | :--- |
| **1** | *"Revisa mi diagnóstico de calidad y código en Python para H1 y H2 sobre atenciones, pacientes y agenda. Necesito mantener una estructura sencilla y clara para explicar cada bloque."* | Revisión de sintaxis y sugerencia de expresiones regulares para limpiar edades y fechas mixtas. | Definí las reglas de negocio (separar `PK-00008` a `pacientes_revision.csv`, reemplazar centinelas `999` por `NaN`), ajusté la unificación de comunas (`Nunoa` → `Ñuñoa`) y diseñé el análisis de sensibilidad para `PK-03192`. |
| **2** | *"¿Cómo puedo validar con `assert` en Python que el cruce (`LEFT JOIN`) entre mis tres CSV limpios no multiplique filas antes de exportarlos a SQLite?"* | Validación de buenas prácticas para control de integridad referencial en `pandas` y `sqlite3`. | Implementé las verificaciones de unicidad sobre `id_paciente` y `profesional`, confirmando que `datos_unificados.csv` mantuviera exactamente las 9.500 filas válidas. |
| **3** | *"Ayúdame a estructurar los endpoints en FastAPI y los componentes en React para consultar mi tabla `maestro` en SQLite y visualizar la curva de Pareto de P4 con un filtro para el paciente atípico."* | Apoyo en estructura de rutas REST (`FastAPI`) y configuración de la interfaz (`React`). | Diseñé la lógica de cálculo del 80 % acumulado, probé cada endpoint en `/docs` y validé que el filtro recalculara los porcentajes en tiempo real. |
