# ------------------------------------------------------------------
# Project:  ECP-AI-workflow
# Path:     scripts/g-dv-wt.R
# Author:   Mutaz Jaber
# Created:  2026-12-04
# ------------------------------------------------------------------

library(tidyverse)
library(pmplots)
library(mrggsave)

options(mrg.script = "g-dv-wt.R")
options(mrggsave.path.type = "none")
figdir <- "deliv/figures"
data <- read_csv("data/xyz222-pk.csv", show_col_types = FALSE)
obs <- filter(data, EVID == 0)

p <- cont_cont(obs, x = "WT//Weight (kg)", y = "DV//Concentration")

mrggsave(p, stem = "dv-wt", dir = figdir, width = 5, height = 5)
