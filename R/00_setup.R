# Paquetes y rutas. Todos los scripts se corren desde la raíz del proyecto (o con here).
suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(readr)
  library(readxl)
  library(survey)
  library(here)
})

RAW <- here("data", "raw")         # fuentes descargadas (no se versionan)
INT <- here("data", "intermedio")  # cruces y tablas derivadas
RES <- here("resultados")
dir.create(INT, showWarnings = FALSE, recursive = TRUE)
dir.create(RES, showWarnings = FALSE, recursive = TRUE)

# Umbrales de exposición
# T_US: percentiles 60 y 80 del empleo de EE.UU. ordenado por exposición (los calcula 03_uso_anthropic.R).
# T_CAL: umbrales que reproducen la distribución que publica CERES (915.000 baja, 437.000 media, 167.000 alta).
T_US  <- c(t1 = 0.0846, t2 = 0.2901)
T_CAL <- c(t1 = 0.0534, t2 = 0.2627)
