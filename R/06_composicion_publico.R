# Composición de los funcionarios "muy expuestos y sustitutivos" y fragilidad frente al umbral.
# Compara la regla de CERES (promedio simple del uso) con la ponderación por empleo de EE.UU.
source(here::here("R", "00_setup.R"))

corte <- 0.5
t2 <- T_US[["t2"]]
cobertura <- readRDS(file.path(INT, "cobertura.rds"))

composicion <- purrr::map_dfr(c("a_simple", "a_oews"), function(uso) {
  cobertura |>
    filter(e_mid >= t2, !is.na(.data[[uso]]), .data[[uso]] > corte, publico == 1) |>
    group_by(isco4) |>
    summarise(funcionarios = sum(W_ANO), .groups = "drop") |>
    mutate(regla_uso = uso, proporcion = funcionarios / sum(funcionarios)) |>
    arrange(desc(funcionarios))
}) |>
  relocate(regla_uso)
write_csv(composicion, file.path(RES, "composicion_publico.csv"))
composicion |> group_by(regla_uso) |> slice_head(n = 5) |> print()
composicion |> group_by(regla_uso) |> summarise(total = round(sum(funcionarios))) |> print()

# Por qué los profesores quedan justo en el umbral: el percentil 80 del empleo de EE.UU. cae dentro de su ocupación
u <- read_csv(file.path(INT, "soc_uso_exposicion.csv"), show_col_types = FALSE) |>
  distinct(occ_code, .keep_all = TRUE) |>
  filter(!is.na(TOT_EMP), !is.na(observed_exposure))
cat(sprintf("Empleo de EE.UU. con exposición >  umbral: %.3f\n", sum(u$TOT_EMP[u$observed_exposure >  t2]) / sum(u$TOT_EMP)))
cat(sprintf("Empleo de EE.UU. con exposición >= umbral: %.3f\n", sum(u$TOT_EMP[u$observed_exposure >= t2]) / sum(u$TOT_EMP)))
print(filter(u, observed_exposure == t2) |> select(occ_code, title, TOT_EMP))

# Si el umbral exige estar estrictamente por encima
estricto <- function(uso) round(sum(cobertura$W_ANO[cobertura$e_mid > t2 & !is.na(cobertura[[uso]]) &
                                                   cobertura[[uso]] > corte & cobertura$publico == 1]))
cat("Con umbral estricto: promedio simple", estricto("a_simple"), "| ponderado", estricto("a_oews"), "\n")
