# ------------------------------------------------------------------------------
# File:        nca-data.R
# Project:     ai-assisted-model
# Purpose:     Prepare the shared PKNCA results and terminal-phase flags.
# Author:      Mutaz Jaber
# Created:     2026-12-03
# Modified:    2026-12-03
# Source dir:  scripts/nca
# Data:        data/xyz222-pk.csv
#                - Spec: data/spec/xyz222-pk.yml
#                - Description: single oral dose PK, 12 subjects, 144 records
# Outputs:     scripts/nca/output/nca-parameters.csv
# Run:         Sourced by the NCA scripts; run scripts/nca/nca-pk.R.
# R:           >= 4.5; packages managed by rig (rproj.toml)
# ------------------------------------------------------------------------------

suppressPackageStartupMessages({
  library(tidyverse)
  library(yspec)
  library(PKNCA)
})

run_nca <- \(max_aucpext = 20, min_adj_r2 = 0.9, min_span_ratio = 2) {
  if (!fs::file_exists("rproj.toml")) {
    cli::cli_abort("Run this script from the project root.")
  }

  
  out_dat <- fs::path("scripts", "nca", "output")
  fs::dir_create(out_dat)
  cli::cli_h1("XYZ222 NCA")

  spec_file <- fs::path("data", "spec", "xyz222-pk.yml")
  data_file <- fs::path("data", "xyz222-pk.csv")
  spec <- ys_load(spec_file)
  data <- read_csv(data_file, show_col_types = FALSE)
  ys_check(data, spec)

  obs <- data |>
    filter(EVID == 0) |>
    mutate(DV = if_else(DV <= 0, 0, DV))
  dose <- filter(data, EVID != 0)
  cli::cli_alert_info(
    "{n_distinct(obs$ID)} subject{?s}, {nrow(obs)} concentration{?s}, \\
    {nrow(dose)} dose{?s}; {sum(obs$DV == 0, na.rm = TRUE)} BLQ \\
    concentration{?s} set to zero."
  )

  conc_obj <- PKNCAconc(obs, DV ~ TIME | ID)
  dose_obj <- PKNCAdose(dose, AMT ~ TIME | ID, route = "extravascular")
  units_tbl <- pknca_units_table(
    concu = "mg/L", doseu = "mg", amountu = "mg", timeu = "hr",
    conversions = tibble(
      PPORRESU = c("mg/(hr*mg/L)", "mg/(mg/L)"),
      PPSTRESU = c("L/hr", "L")
    )
  )
  intervals <- tibble(
    start = 0, end = Inf,
    cmax = TRUE, tmax = TRUE, tlast = TRUE, clast.obs = TRUE,
    auclast = TRUE, aucinf.obs = TRUE, aucpext.obs = TRUE,
    half.life = TRUE, span.ratio = TRUE, cl.obs = TRUE,
    vz.obs = TRUE, mrt.obs = TRUE
  )
  nca_data <- PKNCAdata(conc_obj, dose_obj, intervals = intervals,
                        units = units_tbl)
  nca_res <- pk.nca(nca_data)
  cli::cli_alert_success("NCA complete.")

  params_long <- as_tibble(as.data.frame(nca_res))
  write_csv(params_long, fs::path(out_dat, "nca-parameters.csv"))
  params <- params_long |>
    select(ID, PPTESTCD, PPSTRES) |>
    pivot_wider(names_from = PPTESTCD, values_from = PPSTRES) |>
    mutate(
      flag_ext = aucpext.obs > max_aucpext,
      flag_r2 = adj.r.squared < min_adj_r2,
      flag_span = is.na(span.ratio) | span.ratio < min_span_ratio,
      FLAG = pmap_chr(
        list(flag_ext, flag_r2, flag_span),
        \(ext, r2, span) {
          flags <- c(if (ext) "a", if (r2) "b", if (span) "c")
          str_c(flags, collapse = ",")
        }
      )
    )

  n_flag <- sum(params$FLAG != "")
  if (n_flag > 0) {
    cli::cli_warn(
      "{n_flag} subject{?s} fail{?s/} terminal-phase criteria: \\
      ID {.val {params$ID[params$FLAG != '']}}."
    )
  }

  list(
    obs = obs, nca_res = nca_res, params = params, n_flag = n_flag,
    max_aucpext = max_aucpext, min_adj_r2 = min_adj_r2,
    min_span_ratio = min_span_ratio
  )
}
