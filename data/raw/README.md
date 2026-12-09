# Fuentes

Las fuentes de Anthropic, O*NET, BLS y el cruce de ocupaciones ya están en esta carpeta. Los dos archivos del INE no, porque pesan demasiado para GitHub: descargalos y guardalos acá con estos nombres.

| Archivo | Qué es | Origen |
|---|---|---|
| `ECH_2025_implantacion.csv` | Microdatos de la Encuesta Continua de Hogares 2025, implantación | INE, Uruguay |
| `pesos_replicados_ANUAL-2025.csv` | 1.000 pesos replicados bootstrap del ponderador anual | INE, Uruguay |
| `job_exposure.csv` | Exposición observada a la IA por ocupación (756 ocupaciones SOC 2018) | Anthropic, Massenkoff y McCrory (2026), "Labor Market Impacts of AI: A New Measure and Early Evidence" |
| `automation_vs_augmentation_by_task.csv` | Tipo de uso de Claude por tarea O*NET | Anthropic Economic Index, datos públicos (versión de marzo de 2025) |
| `task_penetration.csv` | Penetración de uso por tarea | Anthropic Economic Index |
| `onet_task_statements.csv` | Tareas de cada ocupación | O*NET, Departamento de Trabajo de EE.UU. |
| `national_M2024_dl.xlsx` | Empleo por ocupación en EE.UU., mayo de 2024 | BLS, Occupational Employment and Wage Statistics (OEWS) |
| `soc10_isco08.rda` | Correspondencia SOC 2010 ↔ CIUO-08 (ISCO-08) | Paquete de R `iscoCrosswalks` (eworx-org/iscoCrosswalks), carpeta `data/`. También se puede guardar con `data(soc10_isco08, package = "iscoCrosswalks")` y `save()` |

Notas:

- La ECH codifica la ocupación principal en `f71_2` (CIUO-08, 4 dígitos) y el sector en `f73`.
- El paso de SOC 2010 a SOC 2018 usa una tabla manual para los códigos que se reorganizaron (ver `R/02_crosswalk.R`).
- El único archivo público con tipo de uso por tarea que encontramos es el de marzo de 2025. CERES usa una versión más reciente del Anthropic Economic Index, así que el nivel de automatización de esta réplica puede quedar por debajo del suyo.
