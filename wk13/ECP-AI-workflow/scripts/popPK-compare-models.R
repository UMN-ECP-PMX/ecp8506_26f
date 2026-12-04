# ------------------------------------------------------------------
# Project:  ECP-AI-workflow
# Path:     scripts/popPK-compare-models.R
# Author:   Mutaz Jaber
# Created:  2026-12-04
# ------------------------------------------------------------------


library(tidyverse)
library(nlmixr2)

fits <- list(
  `1-cmt oral` = readRDS("data/derived/popPK-fit-1cmt-oral.rds"),
  `1-cmt oral + lag` = readRDS("data/derived/popPK-fit-1cmt-oral-lag.rds")
)

fit_stats <- imap_dfr(fits, ~ tibble(
  model = .y,
  n_par = length(.x$theta) + length(diag(.x$omega)),
  OFV = .x$objDf$OBJF,
  AIC = .x$objDf$AIC,
  BIC = .x$objDf$BIC,
  RMSE_IPRED = sqrt(mean((.x$DV - .x$IPRED)^2)),
  RMSE_PRED = sqrt(mean((.x$DV - .x$PRED)^2))
)) %>%
  mutate(dOFV = OFV - OFV[1], dAIC = AIC - AIC[1], dBIC = BIC - BIC[1])

# Likelihood ratio test (nested models, 1 extra parameter)
lrt_p <- pchisq(-fit_stats$dOFV[2], df = 1, lower.tail = FALSE)
fit_stats$LRT_p <- c(NA, lrt_p)

params <- imap_dfr(fits, ~ as_tibble(.x$parFixedDf, rownames = "parameter") %>%
  transmute(model = .y, parameter,
            estimate = `Back-transformed`, `%RSE`, `BSV(CV%)`))

dir.create("deliv/tables", showWarnings = FALSE, recursive = TRUE)
write_csv(fit_stats, "deliv/tables/popPK-model-comparison.csv")
write_csv(params, "deliv/tables/popPK-parameter-comparison.csv")

print(fit_stats)
print(params, n = Inf)
