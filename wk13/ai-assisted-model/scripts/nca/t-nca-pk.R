# ------------------------------------------------------------------------------
# File:        t-nca-pk.R
# Project:     ai-assisted-model
# Purpose:     Generate individual and summary NCA parameter tables.
# Author:      Mutaz Jaber
# Created:     2026-12-03
# Modified:    2026-12-03
# Source dir:  scripts/nca
# Data:        data/xyz222-pk.csv
#                - Spec: data/spec/xyz222-pk.yml
#                - Description: single oral dose PK, 12 subjects, 144 records
# Outputs:     scripts/nca/tables/ (.tex, .pdf)
#              scripts/nca/output/nca-parameters.csv
# Run:         rig run --rscript scripts/nca/t-nca-pk.R
# R:           >= 4.5; packages managed by rig (rproj.toml)
# ------------------------------------------------------------------------------

suppressPackageStartupMessages({
  library(tidyverse)
  library(pmtables)
})

write_nca_tables <- \(nca) {
  out_tab <- fs::path("scripts", "nca", "tables")
  fs::dir_create(out_tab)
  old_options <- options(mrg.script = "t-nca-pk.R", pmtables.dir = out_tab)
  on.exit(options(old_options))
  params <- nca$params
  nca_res <- nca$nca_res
  n_flag <- nca$n_flag
  max_aucpext <- nca$max_aucpext
  min_adj_r2 <- nca$min_adj_r2
  min_span_ratio <- nca$min_span_ratio

  flag_notes <- c(
    str_glue("a: AUC extrapolated > {max_aucpext}%; AUCinf, CL/F and Vz/F ",
             "are unreliable."),
    str_glue("b: Adjusted R-squared of the lambda-z fit < {min_adj_r2}."),
    str_glue("c: Span ratio < {min_span_ratio} or unavailable.")
  )

  listing_cols <- c(
    "cmax", "tmax", "auclast", "aucinf.obs", "aucpext.obs", "lambda.z",
    "span.ratio",
    "half.life", "adj.r.squared", "lambda.z.n.points", "cl.obs", "vz.obs"
  )

  ind_tab <- params |>
    select(ID, all_of(listing_cols), FLAG) |>
    mutate(
      across(c(tmax, lambda.z.n.points), as.character),
      across(c(cmax, auclast, aucinf.obs, aucpext.obs, lambda.z, half.life,
               span.ratio, cl.obs, vz.obs), \(x) sig(x, 3)),
      adj.r.squared = sprintf("%.3f", adj.r.squared)
    ) |>
    st_new() |>
    st_units(
      cmax = "(mg/L)", tmax = "(h)", auclast = "(h*mg/L)",
      aucinf.obs = "(h*mg/L)", aucpext.obs = "(\\%)", lambda.z = "(1/h)",
      span.ratio = "(ratio)", half.life = "(h)", cl.obs = "(L/h)",
      vz.obs = "(L)"
    ) |>
    st_rename(
      "Cmax" = cmax, "Tmax" = tmax, "AUClast" = auclast,
      "AUCinf" = aucinf.obs, "AUCext" = aucpext.obs, "$\\lambda_z$" = lambda.z,
      "Span ratio" = span.ratio, "t1/2" = half.life,
      "Adj R2" = adj.r.squared,
      "N $\\lambda_z$" = lambda.z.n.points, "CL/F" = cl.obs, "Vz/F" = vz.obs,
      "Flag" = FLAG
    ) |>
    st_notes(flag_notes) |>
    st_notes("AUCinf, CL/F and Vz/F are based on the observed Clast.") |>
    st_sizes(font = "small") |>
    st_caption("Individual non-compartmental PK parameters.") |>
    stable()

  # PKNCA summary: geometric mean [geo CV%], median [range] or mean [SD].
  # Map PKNCA's summary column names to report labels and units.
  summary_labels <- tribble(
    ~pknca,                                     ~Parameter,         ~Unit,
    "AUClast (hr*mg/L)",                        "AUClast",          "h*mg/L",
    "Cmax (mg/L)",                              "Cmax",             "mg/L",
    "Tmax (hr)",                                "Tmax",             "h",
    "Tlast (hr)",                               "Tlast",            "h",
    "Clast (mg/L)",                             "Clast",            "mg/L",
    "Half-life (hr)",                           "t1/2",             "h",
    "AUCinf,obs (hr*mg/L)",                     "AUCinf",           "h*mg/L",
    "AUCpext (based on AUCinf,obs) (%)",        "AUC extrapolated", "\\%",
    "Span ratio (fraction)",                    "Span ratio",       "ratio",
    "CL (based on AUCinf,obs) (L/hr)",          "CL/F",             "L/h",
    "MRT (based on AUCinf,obs) (hr)",           "MRT",              "h",
    "Vz (based on AUCinf,obs) (L)",             "Vz/F",             "L"
  )

  summary_stats <- c(
    "AUClast, Cmax, Clast, AUCinf, CL/F, MRT, Vz/F: geometric mean",
    "[geometric CV\\%]; Tmax, Tlast: median [range]; t1/2, AUC extrapolated:",
    "arithmetic mean [SD]."
  ) |>
    str_c(collapse = " ")

  nca_summary <- summary(nca_res)
  summ_data <- nca_summary |>
    as_tibble() |>
    select(-`Interval Start`, -`Interval End`) |>
    mutate(across(everything(), as.character)) |>
    pivot_longer(-N, names_to = "pknca", values_to = "Value")

  unmapped <- setdiff(summ_data$pknca, summary_labels$pknca)
  if (length(unmapped) > 0) {
    cli::cli_abort("No report label for PKNCA summary column{?s} {.val {unmapped}}.")
  }

  summ_tab <- summary_labels |>
    inner_join(summ_data, by = "pknca") |>
    select(Parameter, Unit, N, Value) |>
    st_new() |>
    st_notes(summary_stats) |>
    st_notes(
      if (n_flag > 0) {
        str_glue("Includes {n_flag} subject(s) flagged in the individual ",
                 "listing; interpret AUCinf, CL/F and Vz/F with caution.")
      }
    ) |>
    st_caption("Summary of non-compartmental PK parameters.") |>
    stable()

  tables <- list(
    "nca-individual" = ind_tab,
    "nca-summary" = summ_tab
  )
  iwalk(tables, \(tbl, name) {
    stable_save(tbl, file = fs::path_ext_set(name, "tex"))
    # Build the PDF preview in a temp dir to keep LaTeX build files out
    pdf <- st2pdf(
      tbl, stem = name, dir = fs::path_temp(),
      textwidth = 9, border = "1cm 0.7cm"
    )
    fs::file_copy(pdf, fs::path(out_tab, name, ext = "pdf"), overwrite = TRUE)
  })
  cli::cli_alert_success(
    "Wrote {length(tables)} table{?s} (.tex and .pdf) to {.path {out_tab}}."
  )
}

if (sys.nframe() == 0L) {
  if (!fs::file_exists("rproj.toml")) {
    cli::cli_abort("Run this script from the project root.")
  }
  source(fs::path("scripts", "nca", "nca-data.R"))
  write_nca_tables(run_nca())
}
