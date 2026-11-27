
suppressPackageStartupMessages({
  library(command)
  library(readr)
})

cmd_assign(.out = "out/times_tmr.rds")

out <- c(2024, 2027, 2030)

write_rds(out, file = .out)
