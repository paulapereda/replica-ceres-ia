# Ocupados de la ECH 2025 (INE) con ocupación CIUO-08 a 4 dígitos, sector público y educación media.
source(here::here("R", "00_setup.R"))

# La primera columna del CSV del INE es un índice sin nombre
ech <- suppressMessages(read_csv(file.path(RAW, "ECH_2025_implantacion.csv"), show_col_types = FALSE, guess_max = 1e5))

ocupados <- ech |>
  filter(POBPCOAC == 2) |>
  mutate(
    isco4 = sprintf("%04d", as.integer(f71_2)),
    gg = substr(isco4, 1, 1),
    publico = as.integer(f73 == 2),                     # asalariado público
    # Educación media completa: terminó bachillerato (secundario o tecnológico) o asistió a terciaria
    ems_completa = as.integer(
      e201_1c %in% 1 | e201_1d %in% 1 |
      coalesce(e51_8, 0) > 0 | coalesce(e51_9, 0) > 0 |
      coalesce(e51_10, 0) > 0 | coalesce(e51_11, 0) > 0
    )
  ) |>
  select(ID, nper, isco4, gg, publico, ems_completa, f73, W_ANO, dpto, e27, e26)

saveRDS(ocupados, file.path(INT, "ocupados.rds"))
cat("Ocupados (muestra):", nrow(ocupados), " expandidos:", round(sum(ocupados$W_ANO)), "\n")
cat("Públicos:", round(sum(ocupados$W_ANO[ocupados$publico == 1])), "\n")
