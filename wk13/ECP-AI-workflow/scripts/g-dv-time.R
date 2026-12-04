# ------------------------------------------------------------------
# Project:  ECP-AI-workflow
# Path:     scripts/g-dv-time.R
# Author:   Mutaz Jaber
# Created:  2026-12-04
# ------------------------------------------------------------------

library(tidyverse)
library(pmplots)
library(mrggsave)

options(mrg.script = "g-dv-time.R")
options(mrggsave.path.type = "none")
figdir <- "deliv/figures"
data <- read_csv("data/xyz222-pk.csv", show_col_types = FALSE)
obs <- filter(data, EVID == 0)

p <- dv_time(obs, xunit = "h", yname = "Concentration")

mrggsave(p, stem = "dv-time", dir = figdir, width = 6, height = 5)
