# ------------------------------------------------------------------
# Project:  ECP-AI-workflow
# Path:     scripts/t-data-inventory.R
# Author:   Mutaz Jaber
# Created:  2026-12-04
# ------------------------------------------------------------------

library(tidyverse)
library(pmtables)

data <- read_csv("data/xyz222-pk.csv", show_col_types = FALSE)

tab <- pt_data_inventory(data, by = ".total") %>%
  stable_long()

stable_save(tab, file = "t-data-inventory.tex", dir = "deliv/tables")
