# ------------------------------------------------------------------------------
# File:        nca-pk.R
# Project:     ai-assisted-model
# Purpose:     Run the NCA and generate PK tables and lambda-z fit figures.
# Author:      Mutaz Jaber
# Created:     2026-12-03
# Modified:    2026-12-03
# Source dir:  scripts/nca
# Data:        data/xyz222-pk.csv
#                - Spec: data/spec/xyz222-pk.yml
#                - Description: single oral dose PK, 12 subjects, 144 records
# Outputs:     scripts/nca/tables/ (.tex, .pdf)
#              scripts/nca/figures/ (.pdf, .png)
#              scripts/nca/output/nca-parameters.csv
# Run:         rig run --rscript scripts/nca/nca-pk.R
# R:           >= 4.5; packages managed by rig (rproj.toml)
# ------------------------------------------------------------------------------

if (!fs::file_exists("rproj.toml")) {
  cli::cli_abort("Run this script from the project root.")
}

source(fs::path("scripts", "nca", "nca-data.R"))
source(fs::path("scripts", "nca", "t-nca-pk.R"))
source(fs::path("scripts", "nca", "g-nca-pk.R"))

nca <- run_nca()
write_nca_tables(nca)
write_nca_figures(nca)
