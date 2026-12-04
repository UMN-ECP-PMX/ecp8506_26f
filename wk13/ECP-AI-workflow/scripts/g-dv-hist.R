# ------------------------------------------------------------------
# Project:  ECP-AI-workflow
# Path:     scripts/g-dv-hist.R
# Author:   Mutaz Jaber
# Created:  2026-12-04
# ------------------------------------------------------------------

library(tidyverse)
library(pmplots)
library(mrggsave)

options(mrg.script = "g-dv-hist.R")
options(mrggsave.path.type = "none")
figdir <- "deliv/figures"
data <- read_csv("data/xyz222-pk.csv", show_col_types = FALSE)
obs <- filter(data, EVID == 0)

p <- cont_hist(obs, x = "DV//Concentration")

mrggsave(p, stem = "dv-hist", dir = figdir, width = 5, height = 4)
