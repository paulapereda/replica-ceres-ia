# Uso sustitutivo/colaborativo por ocupación (Anthropic Economic Index) y empleo de EE.UU. (BLS OEWS mayo 2024).
# Sustitutivo = directive + feedback_loop; colaborativo = task_iteration + validation + learning.
source(here::here("R", "00_setup.R"))

je <- read_csv(file.path(RAW, "job_exposure.csv"), show_col_types = FALSE)
av <- read_csv(file.path(RAW, "automation_vs_augmentation_by_task.csv"), show_col_types = FALSE)
ts <- read_csv(file.path(RAW, "onet_task_statements.csv"), show_col_types = FALSE)
tp <- read_csv(file.path(RAW, "task_penetration.csv"), show_col_types = FALSE)
oe <- read_excel(file.path(RAW, "national_M2024_dl.xlsx"), sheet = 1) |>
  filter(O_GROUP == "detailed") |>
  transmute(OCC_CODE, TOT_EMP = suppressWarnings(as.numeric(TOT_EMP)))

# Proporción de automatización por tarea
av <- av |>
  mutate(auto = directive + feedback_loop,
         aug = task_iteration + validation + learning) |>
  filter(auto + aug > 0) |>
  mutate(sh_auto = auto / (auto + aug))

ts <- ts |>
  mutate(task_name = trimws(tolower(Task)), soc = substr(`O*NET-SOC Code`, 1, 7)) |>
  distinct(soc, task_name)
tp <- tp |>
  mutate(task_name = trimws(tolower(task))) |>
  distinct(task_name, .keep_all = TRUE) |>
  select(task_name, penetration)

tareas <- ts |>
  inner_join(select(av, task_name, sh_auto, auto, aug), by = "task_name", relationship = "many-to-many") |>
  left_join(tp, by = "task_name")
cat("Tareas con uso:", nrow(av), " vínculos tarea-ocupación:", nrow(tareas),
    " ocupaciones con dato:", n_distinct(tareas$soc), "\n")
cat(sprintf("Promedio simple de automatización por tarea: %.3f\n", mean(av$sh_auto)))

ocupaciones <- tareas |>
  group_by(soc) |>
  summarise(sh_auto_pen = weighted.mean(sh_auto, coalesce(penetration, 0) + 1e-9),
            n_tareas = n(),
            sh_auto = mean(sh_auto),
            .groups = "drop")

soc_uso <- ocupaciones |>
  right_join(je, by = c("soc" = "occ_code")) |>
  rename(occ_code = soc) |>
  left_join(oe, by = c("occ_code" = "OCC_CODE"))
write_csv(soc_uso, file.path(INT, "soc_uso_exposicion.csv"))

d <- filter(soc_uso, !is.na(sh_auto))
cat(sprintf("Correlación exposición vs automatización (ocupaciones con uso): %.3f\n",
            cor(d$observed_exposure, d$sh_auto)))

# Umbrales 60/20/20 con el empleo de EE.UU.
u <- soc_uso |> filter(!is.na(TOT_EMP)) |> arrange(observed_exposure) |>
  mutate(cw = cumsum(TOT_EMP) / sum(TOT_EMP))
umbral <- function(q) u$observed_exposure[which(u$cw >= q)[1]]
cat("Empleo de EE.UU. cubierto por OEWS:", sum(u$TOT_EMP), "\n")
cat(sprintf("Umbrales EE.UU. 60/20/20: t1 = %.4f  t2 = %.4f\n", umbral(0.60), umbral(0.80)))
