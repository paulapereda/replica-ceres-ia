# Réplica del mapa de exposición a la IA de CERES con la ECH 2025

Réplica del ejercicio sobre inteligencia artificial y empleo del informe de CERES "Levantar la mirada: nuevas fronteras para volver a crecer" (1 de diciembre de 2026), hecha con los microdatos públicos de la Encuesta Continua de Hogares 2025 del INE y los datos públicos de Anthropic, O*NET y BLS.

El objetivo no es dar una cifra alternativa a la de CERES, sino mostrar cuánto dependen sus resultados de decisiones de método que el informe no informa.

## Resultados principales

Con los supuestos más parecidos a los de CERES (especificación principal, IC 95% por pesos replicados del INE):

| Indicador | CERES | Réplica | IC 95% |
|---|---|---|---|
| Exposición alta | 167.000 | 157.146 | 149.831 a 164.461 |
| Alta y uso sustitutivo | 125.000 | 97.026 | 91.385 a 102.667 |
| Funcionarios en alta y sustitutiva | 38.000 | 43.948 | 40.305 a 47.591 |

En los 64 escenarios de la grilla, la exposición alta va de 57.172 a 366.971 personas y los funcionarios en alta y sustitutiva, de 13.699 a 82.518. El error muestral es chico; lo que mueve los resultados es el método.

Dos decisiones explican casi toda la variación en el empleo público (ver [docs/sensibilidad.md](docs/sensibilidad.md)):

- Cómo se agregan las ocupaciones de EE.UU. que corresponden a una misma ocupación uruguaya. Con promedio simple, los oficinistas quedan como "sustitutivos"; ponderando por empleo, no. Ese cambio lleva los funcionarios de 43.948 a 13.699.
- Dónde se pone el umbral de exposición alta. Los profesores de enseñanza media quedan exactamente en el umbral.

Aunque alguna de estas cifras fuera exacta, contaría personas en ocupaciones expuestas, no cargos de los que se pueda prescindir.

## Cómo correrla

1. Descargá las fuentes listadas en [data/raw/README.md](data/raw/README.md) y guardalas en `data/raw/`.
2. Instalá los paquetes: `install.packages(c("dplyr", "tidyr", "readr", "readxl", "purrr", "stringr", "survey", "here"))`.
3. Abrí `replica-ceres-ia.Rproj` y corré `source("main.R")`.

Los resultados quedan en `resultados/`. El detalle del método está en [docs/metodologia.md](docs/metodologia.md).

## Estructura

```
.
├── main.R
├── replica-ceres-ia.Rproj
├── R
│   ├── 00_setup.R
│   ├── 01_prep_ech.R
│   ├── 02_crosswalk.R
│   ├── 03_uso_anthropic.R
│   ├── 04_grilla_escenarios.R
│   ├── 05_errores_estandar.R
│   └── 06_composicion_publico.R
├── data
│   ├── raw/            fuentes descargadas (no se versionan)
│   └── intermedio/     cruces y tablas derivadas
├── docs
│   ├── metodologia.md
│   └── sensibilidad.md
└── resultados
    ├── composicion_publico.csv
    ├── especificacion_principal.csv
    └── grilla_escenarios.csv
```

## Limitaciones

- El archivo público de tipo de uso por tarea de Anthropic que se usa acá es de marzo de 2025. CERES usa una versión más reciente, así que el nivel de automatización puede diferir.
- CERES no publica su cruce de ocupaciones, sus umbrales ni su regla de agregación del uso. La réplica los reconstruye a partir de lo que dice el informe, por lo que puede no coincidir exactamente con su procedimiento.
- Los datos de Anthropic vienen de conversaciones con Claude y describen tareas de ocupaciones de EE.UU., no el trabajo en Uruguay.

Los errores estándar usan el paquete `survey` con los 1.000 pesos replicados bootstrap del INE. En `R/05_errores_estandar.R` está comentado el equivalente con `srvyr`.

## Licencia

El código está bajo licencia MIT. Los datos de terceros mantienen las licencias de sus fuentes.
