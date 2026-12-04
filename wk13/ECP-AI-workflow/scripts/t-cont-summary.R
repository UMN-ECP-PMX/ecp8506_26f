# ------------------------------------------------------------------
# Project:  ECP-AI-workflow
# Path:     scripts/t-cont-summary.R
# Author:   Mutaz Jaber
# Created:  2026-12-04
# ------------------------------------------------------------------

library(tidyverse)
library(pmtables)

data <- read_csv("data/xyz222-pk.csv", show_col_types = FALSE)

subj <- data %>%
  filter(EVID == 101) %>%
  select(ID, WT, DOSE = AMT)

tab <- pt_cont_long(
  subj,
  cols = "WT,DOSE",
  units = list(WT = "kg", DOSE = "mg")
) %>%
  stable_long()

stable_save(tab, file = "t-cont-summary.tex", dir = "deliv/tables")
