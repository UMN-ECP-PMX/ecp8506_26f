# ------------------------------------------------------------------
# Project:  ECP-AI-workflow
# Path:     scripts/popPK-data-wrangle.R
# Author:   Mutaz Jaber
# Created:  2026-12-04
# ------------------------------------------------------------------


library(tidyverse)

data <- read_csv("data/xyz222-pk.csv", show_col_types = FALSE)

# nlmixr2 dataset: oral dose into depot (CMT 1, EVID 1); concentrations from central (CMT 2).
# Pre-dose observations at time 0 are dropped (DV = 0 is incompatible with proportional error).
popdata <- data %>%
  mutate(
    EVID = if_else(EVID == 101, 1L, as.integer(EVID)),
    CMT = if_else(EVID == 1, "depot", "central"),
    DV = if_else(EVID == 1, NA_real_, DV)
  ) %>%
  filter(!(EVID == 0 & TIME == 0)) %>%
  select(ID, TIME, DV, AMT, EVID, CMT, WT) %>%
  arrange(ID, TIME, desc(EVID))

stopifnot(all(popdata$DV[popdata$EVID == 0] > 0))

dir.create("data/derived", showWarnings = FALSE, recursive = TRUE)
write_csv(popdata, "data/derived/popPK-data.csv")
