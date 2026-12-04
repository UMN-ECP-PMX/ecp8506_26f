# ------------------------------------------------------------------
# Project:  ECP-AI-workflow
# Path:     scripts/t-dv-summary.R
# Author:   Mutaz Jaber
# Created:  2026-12-04
# ------------------------------------------------------------------

library(tidyverse)
library(pmtables)

data <- read_csv("data/xyz222-pk.csv", show_col_types = FALSE)

obs <- data %>%
  filter(EVID == 0) %>%
  mutate(TIMEBIN = cut(TIME, c(-Inf, 1, 4, 8, Inf),
                       labels = c("<=1 h", "1-4 h", "4-8 h", ">8 h")))

tab <- pt_cont_long(
  obs,
  cols = "DV",
  by = "TIMEBIN",
  units = list(DV = "concentration")
) %>%
  stable_long()

stable_save(tab, file = "t-dv-summary.tex", dir = "deliv/tables")
