# ------------------------------------------------------------------------------
# File:        eda-pk.R
# Project:     ai-assisted-model
# Purpose:     Exploratory analysis of the XYZ222 PK data set. Builds pmtables
#              tables and pmplots figures, saved with mrggsave.
# Author:      Mutaz Jaber
# Created:     2026-12-03
# Modified:    2026-12-03
# Source dir:  scripts/eda
# Data:        data/xyz222-pk.csv
#                - Spec: data/spec/xyz222-pk.yml
#                - Description: single oral dose PK, 12 subjects, 144 records
# Outputs:     scripts/eda/tables/ (.tex, .pdf)
#              scripts/eda/figures/ (.pdf, .png)
# Run:         rig run --rscript scripts/eda/eda-pk.R
# R:           >= 4.5; packages managed by rig (rproj.toml)
# ------------------------------------------------------------------------------

suppressPackageStartupMessages({
  library(tidyverse)
  library(patchwork)
  library(yspec)
  library(pmtables)
  library(pmplots)
  library(mrggsave)
})

if (!fs::file_exists("rproj.toml")) {
  cli::cli_abort("Run this script from the project root.")
}

out_tab <- fs::path("scripts", "eda", "tables")
out_fig <- fs::path("scripts", "eda", "figures")
fs::dir_create(c(out_tab, out_fig))

options(
  mrg.script = "eda-pk.R",
  mrggsave.dir = out_fig,
  mrggsave.dev = "pdf,png",
  pmtables.dir = out_tab
)

# Data and spec ----------------------------------------------------------
cli::cli_h1("XYZ222 PK EDA")

spec_file <- fs::path("data", "spec", "xyz222-pk.yml")
data_file <- fs::path("data", "xyz222-pk.csv")

spec <- ys_load(spec_file)
data <- read_csv(data_file, show_col_types = FALSE)
cli::cli_alert_info(
  "Read {nrow(data)} record{?s} from {.file {data_file}}."
)

ys_check(data, spec)

# "COL//Short (unit)" strings, the axis format pmplots expects
col <- axis_col_labs(spec, title_case = TRUE, short_max = 30)
col <- c(
  col,
  DOSE = "DOSE//Dose (mg)",
  CMAX = "CMAX//Cmax (mg/L)",
  TMAX = "TMAX//Tmax (hour)"
)

obs <- filter(data, EVID == 0)

subj <- data |>
  summarise(
    WT = first(WT),
    DOSE = sum(AMT),
    DOSE_PER_KG = DOSE / WT,
    NOBS = sum(EVID == 0),
    CMAX = max(DV[EVID == 0]),
    TMAX = TIME[EVID == 0][which.max(DV[EVID == 0])],
    TLAST = max(TIME[EVID == 0]),
    .by = ID
  )

# Tables -----------------------------------------------------------------
# Zero concentrations are flagged as BLQ for the inventory
inventory <- obs |>
  mutate(BQL = as.integer(DV <= 0)) |>
  pt_data_inventory(bq_col = "BQL") |>
  as_stable(caption = "Data inventory for the XYZ222 PK data set.")

cont_summary <- subj |>
  pt_cont_long(
    cols = c("WT", "DOSE", "DOSE_PER_KG", "CMAX", "TMAX"),
    table = list(
      WT = "Weight", DOSE = "Dose", DOSE_PER_KG = "Dose per weight",
      CMAX = "Cmax", TMAX = "Tmax"
    ),
    units = list(
      WT = "(kg)", DOSE = "(mg)", DOSE_PER_KG = "(mg/kg)",
      CMAX = "(mg/L)", TMAX = "(hour)"
    )
  ) |>
  as_stable(caption = "Summary of subject-level continuous variables.")

subject_listing <- subj |>
  mutate(
    across(c(DOSE, DOSE_PER_KG, CMAX), \(x) sig(x, 3)),
    across(c(TMAX, TLAST), \(x) sprintf("%.2f", x))
  ) |>
  st_new() |>
  st_units(
    WT = "(kg)", DOSE = "(mg)", DOSE_PER_KG = "(mg/kg)",
    CMAX = "(mg/L)", TMAX = "(h)", TLAST = "(h)"
  ) |>
  st_rename(
    "Dose/WT" = DOSE_PER_KG, "N obs" = NOBS, "Cmax" = CMAX,
    "Tmax" = TMAX, "Tlast" = TLAST
  ) |>
  st_caption("Subject-level listing of dose, weight and observed exposure.") |>
  stable()

tables <- list(
  "data-inventory" = inventory,
  "continuous-summary" = cont_summary,
  "subject-listing" = subject_listing
)
iwalk(tables, \(tbl, name) {
  stable_save(tbl, file = fs::path_ext_set(name, "tex"))
  # Build the PDF preview in a temp dir to keep LaTeX build files out
  pdf <- st2pdf(tbl, stem = name, dir = fs::path_temp())
  fs::file_copy(pdf, fs::path(out_tab, name, ext = "pdf"), overwrite = TRUE)
})
cli::cli_alert_success(
  "Wrote {length(tables)} table{?s} (.tex and .pdf) to {.path {out_tab}}."
)

# Figures ----------------------------------------------------------------
p_lin <- dv_time(obs, x = col[["TIME"]], y = col[["DV"]]) +
  ggtitle("Linear scale")
p_log <- dv_time(filter(obs, DV > 0), x = col[["TIME"]], y = col[["DV"]],
                 log = TRUE) +
  ggtitle("Log scale")
p_spag <- p_lin | p_log

p_ind <- dv_time(filter(obs, DV > 0), x = col[["TIME"]], y = col[["DV"]],
                 log = TRUE) +
  facet_wrap(~ID, labeller = label_both)

p_wt <- cont_hist(subj, x = col[["WT"]], bins = 8)
p_dose <- cont_cont(subj, x = col[["WT"]], y = col[["DOSE"]])
p_cmax <- cont_cont(subj, x = col[["WT"]], y = col[["CMAX"]])
p_tmax <- cont_cont(subj, x = col[["WT"]], y = col[["TMAX"]])
p_cov <- (p_wt | p_dose) / (p_cmax | p_tmax)

mrggsave(p_spag, stem = "conc-time-spaghetti", width = 10, height = 4.5)
mrggsave(p_ind, stem = "conc-time-individual", width = 9, height = 7)
mrggsave(p_cov, stem = "covariates", width = 9, height = 7)
cli::cli_alert_success("Wrote 3 figures (.pdf and .png) to {.path {out_fig}}.")
