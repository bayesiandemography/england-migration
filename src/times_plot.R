
suppressPackageStartupMessages({
  library(command)
  library(readr)
})

cmd_assign( .out = "out/times_plot.rds")

out <- c(2012, 2018, 2024, 2027, 2030)

write_rds(out, file = .out)
