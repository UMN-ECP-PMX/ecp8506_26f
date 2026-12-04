# ------------------------------------------------------------------
# Project:  ECP-AI-workflow
# Path:     scripts/g-dv-time-id.R
# Author:   Mutaz Jaber
# Created:  2026-12-04
# ------------------------------------------------------------------

library(tidyverse)
library(pmplots)
library(mrggsave)

options(mrg.script = "g-dv-time-id.R")
options(mrggsave.path.type = "none")
figdir <- "deliv/figures"
data <- read_csv("data/xyz222-pk.csv", show_col_types = FALSE)
obs <- filter(data, EVID == 0)

p <- dv_time(obs, xunit = "h", yname = "Concentration") +
  facet_wrap(~ID, labeller = label_both)

mrggsave(p, stem = "dv-time-id", dir = figdir, width = 8, height = 6)
