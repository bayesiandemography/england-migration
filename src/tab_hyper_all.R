suppressPackageStartupMessages({
  library(command)
  library(dplyr)
  library(forcats)
  library(purrr)
  library(readr)
  library(rlang)
  library(rvec)
  library(tidyr)
  library(xtable)
  library(yaml)
})

cmd_assign_collect(.files = c("out/hyper_0.rds",
                              "out/hyper_1.rds",
                              "out/hyper_2.rds",
                              "config.yaml",
                              "out/names_models.rds",
                              "out/tab_hyper_all.tex"))

n <- length(.files)
.hyper <- .files[1:(n-3)]
.config <- .files[n-2]
.names_models <- .files[n-1]
.out <- .files[n]

config <- read_yaml(.config)
names_models <- read_rds(.names_models)

names <- .hyper |>
  sub("out/hyper_(.*)\\.rds", "\\1", x = _) |>
  fct_recode(!!!names_models)

out <- .hyper |>
  map(read_rds) |>
  set_names(names) |>
  bind_rows(.id = "model") |>
  mutate(draws_ci(.fitted, width = config$heldback_width_outer)) |>
  mutate(value = sprintf("%s (%s, %s)",
                         .fitted.mid = formatC(.fitted.mid, digits = 2, format = "fg"),
                         .fitted.lower = formatC(.fitted.lower, digits = 2, format = "fg"),
                         .fitted.upper = formatC(.fitted.upper, digits = 2, format = "fg"))) |>
  select(model, term, level, value) |>
  pivot_wider(names_from = model,
              values_from = value) |>
  mutate(level = case_when(level == "sd" & term == "reg_orig" ~ "$\\sigma_{\\text{orig}}$",
                           level == "sd" & term == "reg_dest" ~ "$\\sigma_{\\text{dest}}$",
                           level == "sd" & term == "age" ~ "$\\sigma_{\\text{age}}$",
                           level == "sd" & term == "time" ~ "$\\sigma_{\\text{time}}$",
                           level == "coef1" ~ "$\\phi_1$",
                           level == "coef2" ~ "$\\phi_2$",
                           level == "slope" ~ "$\\eta_{\\text{time}}$",
                           level == "sd" & term == "reg_orig:reg_dest" ~ "$\\sigma_{\\text{orig:dest}}$",
                           level == "sd" & term == "reg_orig:age" ~ "$\\sigma_{\\text{orig:age}}$",
                           level == "sd" & term == "reg_orig:time" ~ "$\\sigma_{\\text{orig:time}}$",
                           level == "sd" & term == "reg_dest:age" ~ "$\\sigma_{\\text{dest:age}}$",
                           level == "sd" & term == "reg_dest:time" ~ "$\\sigma_{\\text{dest:time}}$",
                           level == "sd" & term == "age:time" ~ "$\\sigma_{\\text{age:time}}$",
                           level == "sd" & term == "age:sex" ~ "$\\sigma_{\\text{age:sex}}$",
                           level == "sd" & term == "reg_orig:reg_dest:age" ~ "$\\sigma_{\\text{orig:dest:age}}$",
                           level == "sd" & term == "reg_orig:reg_dest:age:sex" ~ "$\\sigma_{\\text{orig:dest:age:sex}}$",
                           level == "sd" & term == "reg_orig:reg_dest:age:time" ~ "$\\sigma_{\\text{orig:dest:age:time}}$"
                           )
         )|>
  mutate(term = sub("reg_orig", "Orig", term),
         term = sub("reg_dest", "Dest", term),
         term = sub("age", "Age", term),
         term = sub("sex", "Sex", term),
         term = sub("sex", "Sex", term),
         term = sub("time", "Time", term),
         term = gsub(":", "-", term)) |>
  rename(Term = term,
         "Hyper-parameter" = level) |>
  xtable(caption = "Estimates for hyper-parameters",
         label = "tab:hyper",
         align = c("l", "p{2.9cm}", "p{2cm}",
                   "p{3.2cm}", "p{3.2cm}", "p{3.2cm}")) |>
  print(file = .out,
        size = "small",
        sanitize.colnames.function = identity,
        sanitize.text.function = identity,
        include.rownames = FALSE,
        caption.placement = "top")
