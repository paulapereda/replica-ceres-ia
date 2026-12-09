# Corre la réplica completa. Requiere las fuentes en data/raw (ver data/raw/README.md).
scripts <- c("01_prep_ech.R", "02_crosswalk.R", "03_uso_anthropic.R",
             "04_grilla_escenarios.R", "05_errores_estandar.R", "06_composicion_publico.R")
for (s in scripts) {
  message("== ", s)
  source(here::here("R", s), local = new.env())
}
