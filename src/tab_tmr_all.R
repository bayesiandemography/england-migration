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

cmd_assign_collect(.files = c("out/vals_tmr_london_se.rds",
                              "out/vals_tmr_london_ne.rds",
                              "out/vals_tmr_se_london.rds",
                              "config.yaml",
                              "out/tab_tmr_all.tex"))

n <- length(.files)
.tmr <- .files[1:(n-2)]
.config <- .files[n-1]
.out <- .files[n]

config <- read_yaml(.config)

out <- .tmr |>
  map(read_rds) |>
  bind_rows() |>
  mutate(draws_ci(tmr, width = config$heldback_width_outer)) |>
  mutate(value = sprintf("%s (%s, %s)",
                         tmr.mid = formatC(tmr.mid, digits = 3, format = "fg"),
                         tmr.lower = formatC(tmr.lower, digits = 3, format = "fg"),
                         tmr.upper = formatC(tmr.upper, digits = 3, format = "fg"))) |>
  select(reg_orig, reg_dest, sex, time, value) |>
  pivot_wider(names_from = time,
              values_from = value) |>
  rename(Origin = reg_orig,
         Destination = reg_dest,
         Sex = sex) |>
  xtable(caption = paste("Estimates and forecasts for Total Migration Rate",
                         "for selected origins, destinations, and years"),
         label = "tab:tmr",
         align = rep(c("l", "c"), times = c(4, 3))) |>
  print(file = .out,
        size = "small",
        sanitize.colnames.function = identity,
        sanitize.text.function = identity,
        include.rownames = FALSE,
        caption.placement = "top")
