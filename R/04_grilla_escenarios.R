# Grilla de 64 escenarios: umbrales x agregación de exposición x agregación de uso x corte de sustitución.
source(here::here("R", "00_setup.R"))

crosswalk <- read_csv(file.path(INT, "crosswalk_isco_soc18.csv"), show_col_types = FALSE,
                      col_types = cols(isco4 = col_character())) |>
  filter(!is.na(soc18)) |>
  distinct(isco4, soc18, .keep_all = TRUE)
soc_uso <- read_csv(file.path(INT, "soc_uso_exposicion.csv"), show_col_types = FALSE) |>
  select(occ_code, sh_auto, sh_auto_pen, TOT_EMP)

# Una ocupación uruguaya puede corresponder a varias de EE.UU.: se resumen de cuatro formas la exposición
# y de dos formas el uso (promedio simple, como CERES, o ponderado por empleo de EE.UU.).
isco <- crosswalk |>
  left_join(soc_uso, by = c("soc18" = "occ_code")) |>
  group_by(isco4) |>
  summarise(
    e_min = min(observed_exposure),
    e_max = max(observed_exposure),
    e_mid = (e_min + e_max) / 2,
    e_oews = if (sum(coalesce(TOT_EMP, 0)) > 0) weighted.mean(observed_exposure, coalesce(TOT_EMP, 0)) else e_mid,
    a_simple = if (any(!is.na(sh_auto))) mean(sh_auto, na.rm = TRUE) else NA_real_,
    a_oews = {
      ok <- !is.na(sh_auto); w <- coalesce(TOT_EMP[ok], 0)
      if (any(ok) && sum(w) > 0) weighted.mean(sh_auto[ok], w) else a_simple
    },
    .groups = "drop"
  )
write_csv(isco, file.path(INT, "isco_exposicion_uso.csv"))

cobertura <- readRDS(file.path(INT, "ocupados.rds")) |> inner_join(isco, by = "isco4")
saveRDS(cobertura, file.path(INT, "cobertura.rds"))
cat("Ocupados cubiertos:", round(sum(cobertura$W_ANO)),
    " con dato de uso:", round(sum(cobertura$W_ANO[!is.na(cobertura$a_simple)])), "\n")

tabla <- function(e, a, t1, t2, corte) {
  o <- cobertura
  nivel <- ifelse(o[[e]] >= t2, "alta", ifelse(o[[e]] >= t1, "media", "baja"))
  sust <- !is.na(o[[a]]) & o[[a]] > corte   # sin dato de uso cuenta como no sustitutivo
  dato <- !is.na(o[[a]])
  W <- o$W_ANO
  m <- nivel == "alta" & sust
  tibble(
    alta = sum(W[nivel == "alta"]),
    alta_sust = sum(W[nivel == "alta" & sust]),
    alta_colab = sum(W[nivel == "alta" & !sust & dato]),
    alta_sindato = sum(W[nivel == "alta" & !dato]),
    media = sum(W[nivel == "media"]),
    media_sust = sum(W[nivel == "media" & sust]),
    media_colab = sum(W[nivel == "media" & !sust & dato]),
    media_sindato = sum(W[nivel == "media" & !dato]),
    alta_sust_publico = sum(W[m & o$publico == 1]),
    alta_sust_sinEMS = sum(W[m & o$ems_completa == 0]),
    equiv_alta_sust_publico = sum((W * o[[e]])[m & o$publico == 1])
  )
}

lista_umbrales <- list("EEUU 60/20/20" = T_US, "calibrado CERES" = T_CAL)
grilla <- expand_grid(umbrales = names(lista_umbrales),
                      exposicion = c("e_mid", "e_min", "e_max", "e_oews"),
                      uso = c("a_simple", "a_oews"),
                      corte = c(0.5, 0.45, 0.4, 0.357)) |>
  rowwise() |>
  mutate(tabla(exposicion, uso, lista_umbrales[[umbrales]][["t1"]], lista_umbrales[[umbrales]][["t2"]], corte)) |>
  ungroup()

write_csv(grilla, file.path(RES, "grilla_escenarios.csv"))
print(select(grilla, umbrales:corte, alta, alta_sust, alta_sust_publico), n = 64)
