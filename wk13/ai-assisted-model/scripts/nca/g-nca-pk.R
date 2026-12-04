# ------------------------------------------------------------------------------
# File:        g-nca-pk.R
# Project:     ai-assisted-model
# Purpose:     Generate individual lambda-z fit figures from PKNCA results.
# Author:      Mutaz Jaber
# Created:     2026-12-03
# Modified:    2026-12-03
# Source dir:  scripts/nca
# Data:        data/xyz222-pk.csv
#                - Spec: data/spec/xyz222-pk.yml
#                - Description: single oral dose PK, 12 subjects, 144 records
# Outputs:     scripts/nca/figures/ (.pdf, .png)
#              scripts/nca/output/nca-parameters.csv
# Run:         rig run --rscript scripts/nca/g-nca-pk.R
# R:           >= 4.5; packages managed by rig (rproj.toml)
# ------------------------------------------------------------------------------

suppressPackageStartupMessages({
  library(tidyverse)
  library(mrggsave)
})

write_nca_figures <- \(nca) {
  out_fig <- fs::path("scripts", "nca", "figures")
  fs::dir_create(out_fig)
  old_options <- options(mrg.script = "g-nca-pk.R", mrggsave.dir = out_fig)
  on.exit(options(old_options))

  lz <- nca$params |>
    select(ID, lambda.z, clast.pred, lambda.z.time.first, lambda.z.time.last,
           half.life, span.ratio, adj.r.squared, lambda.z.n.points, FLAG)

  lz_obs <- nca$obs |>
    filter(DV > 0) |>
    left_join(lz, by = "ID") |>
    mutate(
      Phase = if_else(
        TIME >= lambda.z.time.first & TIME <= lambda.z.time.last,
        "Used in lambda-z fit", "Not used"
      )
    )

  # Straight line on the log scale, anchored at the predicted Clast
  lz_line <- lz |>
    reframe(
      TIME = c(lambda.z.time.first, lambda.z.time.last),
      PRED = clast.pred * exp(-lambda.z * (TIME - lambda.z.time.last)),
      .by = ID
    )

  lz_label <- lz |>
    mutate(
      label = str_glue(
        "t1/2 = {sprintf('%.1f', half.life)} h\n",
        "span ratio = {sprintf('%.2f', span.ratio)}\n",
        "adj R2 = {sprintf('%.3f', adj.r.squared)}\n",
        "n = {lambda.z.n.points}",
        "{if_else(FLAG == '', '', str_c('\nFlag: ', FLAG))}"
      )
    )

  lz_plot <- \(obs_df, line_df, label_df) {
    ggplot(obs_df, aes(TIME, DV)) +
      geom_line(colour = "grey60") +
      geom_point(aes(colour = Phase, shape = Phase), size = 2) +
      geom_line(data = line_df, aes(TIME, PRED), colour = "firebrick",
                linewidth = 0.8) +
      geom_text(data = label_df, aes(label = label), x = Inf, y = Inf,
                hjust = 1.05, vjust = 1.1, size = 3) +
      scale_y_log10() +
      scale_colour_manual(
        values = c("Used in lambda-z fit" = "firebrick", "Not used" = "black")
      ) +
      scale_shape_manual(
        values = c("Used in lambda-z fit" = 16, "Not used" = 1)
      ) +
      labs(x = "Time after dose (hour)", y = "Plasma concentration (mg/L)",
           colour = NULL, shape = NULL) +
      theme_bw() +
      theme(legend.position = "bottom")
  }

  p_overview <- lz_plot(lz_obs, lz_line, lz_label) +
    facet_wrap(~ID, labeller = label_both) +
    theme(strip.text = element_text(size = 8))

  p_individual <- lz |>
    pull(ID) |>
    map(\(id) {
      lz_plot(
        filter(lz_obs, ID == id),
        filter(lz_line, ID == id),
        filter(lz_label, ID == id)
      ) +
        ggtitle(str_glue("ID {id}"))
    })

  mrggsave(p_overview, stem = "lambda-z-overview", width = 10, height = 8,
           dev = "pdf,png")
  mrggsave(p_individual, stem = "lambda-z-individual", width = 6, height = 5,
           onefile = TRUE, dev = "pdf")
  cli::cli_alert_success(
    "Wrote lambda-z overview (.pdf, .png) and {length(p_individual)}-page \\
    individual PDF to {.path {out_fig}}."
  )
}

if (sys.nframe() == 0L) {
  if (!fs::file_exists("rproj.toml")) {
    cli::cli_abort("Run this script from the project root.")
  }
  source(fs::path("scripts", "nca", "nca-data.R"))
  write_nca_figures(run_nca())
}
