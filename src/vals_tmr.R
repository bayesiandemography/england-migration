
suppressPackageStartupMessages({
  library(command)
  library(dplyr)
  library(readr)
  library(rvec)
  library(yaml)
})

cmd_assign(.vals = "out/vals_forecast.rds",
           .times_tmr = "out/times_tmr.rds",
           orig = "London",
           dest = "South East",
           .out = "out/vals_tmr_london_se.rds")

vals <- read_rds(.vals)
times_tmr <- read_rds(.times_tmr)

out <- vals |>
  filter(reg_orig == orig) |>
  filter(reg_dest == dest) |>
  filter(time %in% times_tmr) |>
  count(reg_orig, reg_dest, sex, time, wt = .fitted, name = "tmr")

write_rds(out, file = .out)


