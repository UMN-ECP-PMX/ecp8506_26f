# ------------------------------------------------------------------
# Project:  ECP-AI-workflow
# Path:     scripts/g-wt-hist.R
# Author:   Mutaz Jaber
# Created:  2026-12-04
# ------------------------------------------------------------------

library(tidyverse)
library(pmplots)
library(mrggsave)

options(mrg.script = "g-wt-hist.R")
options(mrggsave.path.type = "none")
figdir <- "deliv/figures"
data <- read_csv("data/xyz222-pk.csv", show_col_types = FALSE)
obs <- filter(data, EVID == 0)

subj <- distinct(data, ID, WT)

p <- cont_hist(subj, x = "WT//Weight (kg)")

mrggsave(p, stem = "wt-hist", dir = figdir, width = 5, height = 4)
