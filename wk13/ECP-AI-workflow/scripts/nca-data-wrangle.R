# ------------------------------------------------------------------
# Project:  ECP-AI-workflow
# Path:     scripts/nca-data-wrangle.R
# Author:   Mutaz Jaber
# Created:  2026-12-04
# ------------------------------------------------------------------


library(tidyverse)

data <- read_csv("data/xyz222-pk.csv", show_col_types = FALSE)

# Concentration records (EVID 0) and single extravascular dose records (EVID 101)
conc <- data %>%
  filter(EVID == 0) %>%
  select(ID, TIME, DV, WT)

dose <- data %>%
  filter(EVID == 101) %>%
  select(ID, TIME, AMT)

stopifnot(
  !anyNA(conc$DV),
  all(count(dose, ID)$n == 1),
  all(dose$TIME == 0),
  setequal(conc$ID, dose$ID)
)

dir.create("data/derived", showWarnings = FALSE, recursive = TRUE)
write_csv(conc, "data/derived/nca-conc.csv")
write_csv(dose, "data/derived/nca-dose.csv")
