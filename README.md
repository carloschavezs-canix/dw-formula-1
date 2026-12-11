# Data Warehouse Fórmula 1 (dw_formula_1)

Proyecto final de SIS-226 (Universidad Católica Boliviana). Trabajo en pareja: modelo Gold con 6 dimensiones y 5 tablas de hechos.

Flujo: **RAW** (Storage Account) → **Bronze** (Azure SQL) → **Silver** (datos limpios) → **Gold** (modelo estrella `dw_formula_1`) → **Tableau**.

## Estructura

| Carpeta | Contenido |
| --- | --- |
| `datos/` | Los 14 CSV del dataset de Fórmula 1 (1950-2024) |
| `terraform/` | Infraestructura en Azure y scripts SQL que crean las tablas |
| `adf/` | Plantilla ARM exportada de Data Factory (pipelines y data flows) |
| `sql/` | Consultas de validación por capa y de análisis |
| `docs/capturas/` | Evidencias de cada paso |

> En construcción: este README se completa al final del proyecto.
