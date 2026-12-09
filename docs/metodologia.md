# Réplica del mapa de exposición a la IA con la ECH 2025

Réplica del ejercicio de CERES "De los datos de la IA al empleo uruguayo" con la ECH 2025 (implantación, ponderador anual W_ANO, 1.000 réplicas bootstrap del INE) y los datos públicos de Anthropic: exposición observada por ocupación de Massenkoff y McCrory (`job_exposure.csv`, 756 ocupaciones SOC 2018), tipo de uso por tarea (`automation_vs_augmentation_by_task.csv`), tareas O*NET y empleo de EE.UU. de OEWS mayo 2024.

## Resumen

Con los supuestos más parecidos a los de CERES, la réplica se acerca bastante a sus números: 157.000 personas en exposición alta (CERES: 167.000), 97.000 de ellas en ocupaciones de uso sustitutivo (CERES: 125.000) y 44.000 funcionarios públicos en ese grupo (CERES: 38.000). El problema es que esos números dependen de decisiones de método que CERES no informa. La más importante es cómo se resume el tipo de uso cuando una ocupación uruguaya corresponde a varias de EE.UU. Si se promedian en partes iguales, los oficinistas quedan como "sustitutivos". Si se ponderan por empleo, quedan como "colaborativos". Ese solo cambio baja los funcionarios en exposición alta sustitutiva de 44.000 a 14.000. Y aun en el escenario parecido al de CERES, esos 44.000 equivalen a unos 14.600 puestos de tiempo de tareas cubierto por IA, no a 38.000 cargos prescindibles.

## Datos y decisiones de método

- La exposición transcripta en la primera versión de esta réplica coincide exactamente con el archivo oficial (0 diferencias en 756 ocupaciones).
- El empleo de EE.UU. que cubren las 756 ocupaciones en OEWS 2024 es 139,7 millones, la cifra de "140 millones" que menciona CERES. Eso indica que CERES usó OEWS para definir los niveles.
- Umbrales: CERES dice que en EE.UU. 60% del empleo tiene exposición baja, 20% media y 20% alta. Con OEWS, esos cortes quedan en 0,085 y 0,290. Se usan como escenario principal. Como alternativa se usan los umbrales calibrados para reproducir las proporciones uruguayas de CERES (0,053 y 0,263).
- Cruce CIUO-08 → SOC 2010 (tabla del paquete de R iscoCrosswalks) → SOC 2018. Cubre 98,4% del empleo, contra 86% en CERES.
- Exposición de cada ocupación uruguaya con varias equivalentes en EE.UU.: mínimo, máximo, punto medio (lo que hace CERES en su ejemplo de vendedores) y promedio ponderado por empleo de EE.UU.
- Tipo de uso: por tarea, automatización (directivo y bucle de retroalimentación) sobre el total clasificado. Por ocupación, promedio de sus tareas con datos. Para la ocupación uruguaya, promedio simple o ponderado por empleo de EE.UU. entre sus equivalentes. Una ocupación es "sustitutiva" si la automatización supera 50%, como en CERES. Hay datos de uso para ocupaciones que reúnen 79% del empleo cubierto.
- Limitación importante: el único archivo público con tipo de uso por tarea es el de marzo de 2025. Ahí la automatización promedio por tarea es 36%. CERES usa un reparto global más reciente (49% y 51%), así que el nivel de automatización de esta réplica probablemente está por debajo del suyo. Por eso se prueban también cortes de 45%, 40% y 36%.

## Escenario principal frente a CERES

Umbrales de EE.UU. (60/20/20), exposición en punto medio, tipo de uso en promedio simple, corte en 50%.

| Indicador | CERES | Réplica | IC 95% |
|---|---|---|---|
| Exposición alta | 167.000 | 157.100 | 149.800 a 164.500 |
| Alta y sustitutiva | 125.000 | 97.000 | 91.400 a 102.700 |
| Alta y colaborativa | 42.000 | 43.400 | 40.000 a 46.800 |
| Alta sin dato de uso | no informa | 16.700 | |
| Exposición media | 437.000 | 393.000 | 381.400 a 404.600 |
| Media y sustitutiva | 73.000 | 74.100 | 69.100 a 79.200 |
| Funcionarios en alta y sustitutiva | 38.000 | 43.900 | 40.300 a 47.600 |
| Sin educación media completa en alta y sustitutiva | 24.500 | 18.500 | 16.100 a 20.800 |

## Quiénes son los funcionarios "prescindibles"

En el escenario principal, 96% de los funcionarios en exposición alta y uso sustitutivo están en dos ocupaciones:

- Oficinistas generales (CIUO 4110): 29.400.
- Profesores de enseñanza media (CIUO 2330): 12.900. Quedan como sustitutivos porque 58% del uso de Claude en las tareas de los profesores secundarios de EE.UU. es de automatización. CERES no los menciona.

La clasificación de los oficinistas depende de un detalle del cruce. La CIUO 4110 corresponde a dos ocupaciones de EE.UU.:

| SOC 2018 | Exposición | Automatización | Tareas con uso | Empleo EE.UU. |
|---|---|---|---|---|
| Office Clerks, General | 0,450 | 39% | 8 | 2.510.550 |
| Procurement Clerks | 0,244 | 100% | 1 | 59.900 |

Con promedio simple, la automatización queda en 70% y los oficinistas pasan a ser "sustitutivos" por el peso de una única tarea de una ocupación con 2% del empleo. Ponderando por empleo queda en 41% y son "colaborativos". Si CERES resolvió el tipo de uso como resolvió la exposición (punto medio), sus 38.000 se apoyan en ese detalle.

## Sensibilidad

Rango de resultados según las combinaciones de umbrales (EE.UU. o calibrados), exposición (mínimo, punto medio, máximo, ponderada por empleo), agregación del uso (simple o ponderada) y corte (50%, 45%, 40%, 36%). La grilla completa de 64 escenarios está en `resultados/grilla_escenarios.csv`.

| Indicador | Mínimo | Máximo |
|---|---|---|
| Exposición alta | 57.200 | 367.000 |
| Alta y sustitutiva | 22.000 | 234.000 |
| Funcionarios en alta y sustitutiva | 13.700 | 82.500 |

El error muestral es chico (intervalos de ±5% más o menos). Lo que mueve los resultados es el método. CERES reporta un solo punto de este rango, sin umbrales, sin regla de agregación y sin intervalos.

## De personas expuestas a cargos

La exposición observada mide qué fracción del tiempo de tareas de una ocupación aparece cubierta por el uso de Claude, con peso completo para la automatización y medio peso para el aumento. Aun leyéndola como reemplazo directo de tiempo de trabajo, los 43.900 funcionarios en exposición alta y sustitutiva suman unos 14.600 equivalentes (IC 95%: 13.400 a 15.800). Eso es un techo: no descuenta la adopción real, la revisión de lo que hace la IA ni las tareas nuevas. Hablar de "al menos 38.000 cargos de los que se podría prescindir" confunde personas expuestas con puestos sobrantes.

## Correlación entre exposición y uso

La exposición observada ya pondera más la automatización, así que podría pensarse que el cruce entre exposición alta y uso sustitutivo está armado por construcción. Con los datos, la correlación entre exposición y proporción de automatización entre ocupaciones es 0,18: positiva pero débil. Lo que explica los resultados son las decisiones de agregación.

## Archivos

| Script | Qué hace | Salida |
|---|---|---|
| `R/01_prep_ech.R` | Ocupados de la ECH con ocupación, sector público y educación media | `data/intermedio/ocupados.rds` |
| `R/02_crosswalk.R` | Cruce CIUO-08 → SOC 2010 → SOC 2018 | `data/intermedio/crosswalk_isco_soc18.csv` |
| `R/03_uso_anthropic.R` | Tipo de uso por ocupación y umbrales de EE.UU. | `data/intermedio/soc_uso_exposicion.csv` |
| `R/04_grilla_escenarios.R` | Los 64 escenarios | `resultados/grilla_escenarios.csv` |
| `R/05_errores_estandar.R` | Especificación principal con IC 95% | `resultados/especificacion_principal.csv` |
| `R/06_composicion_publico.R` | Ocupaciones detrás de los funcionarios y chequeo del umbral | `resultados/composicion_publico.csv` |
