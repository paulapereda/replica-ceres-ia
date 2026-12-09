# Especificación principal (la más cercana a CERES) con errores estándar por pesos replicados del INE.
# Exposición: punto medio entre ocupaciones de EE.UU.; uso: promedio simple; corte de sustitución: 0,5;
# umbrales 60/20/20 de EE.UU.
source(here::here("R", "00_setup.R"))

corte <- 0.5
pesos <- read_csv(file.path(RAW, "pesos_replicados_ANUAL-2025.csv"), show_col_types = FALSE)
pesos <- pesos[, -1]                                   # la primera columna es un índice

d <- readRDS(file.path(INT, "cobertura.rds")) |>
  left_join(pesos, by = "ID") |>
  mutate(
    nivel = ifelse(e_mid >= T_US[["t2"]], "alta", ifelse(e_mid >= T_US[["t1"]], "media", "baja")),
    sust = !is.na(a_simple) & a_simple > corte,
    colab = !is.na(a_simple) & !sust,
    alta = nivel == "alta",
    alta_sust = alta & sust,
    alta_colab = alta & colab,
    media = nivel == "media",
    media_sust = media & sust,
    alta_sust_publico = alta_sust & publico == 1,
    alta_sust_publico_4110 = alta_sust_publico & isco4 == "4110",   # oficinistas
    alta_sust_publico_2330 = alta_sust_publico & isco4 == "2330",   # profesores de enseñanza media
    alta_sust_sinEMS = alta_sust & ems_completa == 0,
    # puestos equivalentes: suma de la exposición de cada funcionario (cota generosa de tiempo liberado)
    equiv_alta_sust_publico = alta_sust_publico * e_mid
  )

# Bootstrap del INE: varianza = promedio de los desvíos al cuadrado de cada réplica respecto a la estimación
diseno <- svrepdesign(data = d, weights = ~W_ANO, repweights = "^wr", type = "bootstrap",
                      combined.weights = TRUE, scale = 1 / sum(grepl("^wr", names(d))), rscales = 1, mse = TRUE)

indicadores <- c("alta", "alta_sust", "alta_colab", "media", "media_sust", "alta_sust_publico",
                 "alta_sust_publico_4110", "alta_sust_publico_2330", "alta_sust_sinEMS",
                 "equiv_alta_sust_publico")
# Equivalente con srvyr:
# diseno <- d |> srvyr::as_survey_rep(weights = W_ANO, repweights = starts_with("wr"), type = "bootstrap",
#                                      combined_weights = TRUE, scale = 1 / 1000, rscales = 1, mse = TRUE)
# diseno |> srvyr::summarise(alta = srvyr::survey_total(alta))

resultado <- purrr::map_dfr(indicadores, function(v) {
  est <- svytotal(as.formula(paste0("~as.numeric(", v, ")")), diseno)
  tibble(indicador = v, estimacion = coef(est)[[1]], se = SE(est)[[1]]) |>
    mutate(ic95_inf = estimacion - 1.96 * se, ic95_sup = estimacion + 1.96 * se)
})

write_csv(resultado, file.path(RES, "especificacion_principal.csv"))
print(mutate(resultado, across(where(is.numeric), round)))
