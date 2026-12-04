# ------------------------------------------------------------------
# Project:  ECP-AI-workflow
# Path:     scripts/nca-analysis.R
# Author:   Mutaz Jaber
# Created:  2026-12-04
# ------------------------------------------------------------------


library(tidyverse)
library(PKNCA)

conc <- read_csv("data/derived/nca-conc.csv", show_col_types = FALSE)
dose <- read_csv("data/derived/nca-dose.csv", show_col_types = FALSE)

conc_obj <- PKNCAconc(conc, DV ~ TIME | ID)
dose_obj <- PKNCAdose(dose, AMT ~ TIME | ID, route = "extravascular")

intervals <- data.frame(
  start = 0,
  end = Inf,
  cmax = TRUE,
  tmax = TRUE,
  half.life = TRUE,
  aucinf.obs = TRUE,
  adj.r.squared = TRUE,
  span.ratio = TRUE,
  aucpext.obs = TRUE,
  lambda.z = TRUE,
  lambda.z.time.first = TRUE,
  lambda.z.n.points = TRUE,
  clast.obs = TRUE
)

# Acceptance criteria for the terminal-phase fit
min_adj_r2 <- 0.9
min_span_ratio <- 2
max_aucpext <- 20

res <- pk.nca(PKNCAdata(conc_obj, dose_obj, intervals = intervals))

raw <- as.data.frame(res) %>%
  filter(PPTESTCD %in% c("cmax", "tmax", "half.life", "aucinf.obs",
                         "adj.r.squared", "span.ratio", "aucpext.obs")) %>%
  select(ID, PPTESTCD, PPORRES) %>%
  pivot_wider(names_from = PPTESTCD, values_from = PPORRES)

nca <- raw %>%
  transmute(
    ID,
    AUCINF = aucinf.obs, CMAX = cmax, TMAX = tmax, HALFLIFE = half.life,
    ADJ_R2 = adj.r.squared, SPAN_RATIO = span.ratio, AUC_EXTRAP_PCT = aucpext.obs,
    PASS_ADJ_R2 = !is.na(ADJ_R2) & ADJ_R2 > min_adj_r2,
    PASS_SPAN = !is.na(SPAN_RATIO) & SPAN_RATIO >= min_span_ratio,
    PASS_EXTRAP = !is.na(AUC_EXTRAP_PCT) & AUC_EXTRAP_PCT < max_aucpext,
    ACCEPTED = PASS_ADJ_R2 & PASS_SPAN & PASS_EXTRAP
  )

# Exclude lambda_z-dependent parameters of subjects failing any criterion from the summary
rejected <- nca$ID[!nca$ACCEPTED]
dependent <- c("half.life", "aucinf.obs", "adj.r.squared", "span.ratio", "aucpext.obs")
res$result$exclude <- ifelse(
  res$result$ID %in% rejected & res$result$PPTESTCD %in% dependent,
  "Terminal phase fit failed acceptance criteria",
  NA_character_
)
summ <- summary(res)

# Terminal-phase regression (log-linear) used for lambda_z, for the fit figure
fit <- as.data.frame(res) %>%
  filter(PPTESTCD %in% c("lambda.z", "lambda.z.time.first", "lambda.z.n.points")) %>%
  select(ID, PPTESTCD, PPORRES) %>%
  pivot_wider(names_from = PPTESTCD, values_from = PPORRES) %>%
  left_join(select(nca, ID, ADJ_R2, ACCEPTED), by = "ID")
write_csv(fit, "data/derived/nca-lambdaz-fit.csv")

dir.create("deliv/tables", showWarnings = FALSE, recursive = TRUE)
write_csv(nca, "deliv/tables/nca-individual.csv")
write_csv(as.data.frame(summ), "deliv/tables/nca-summary.csv")

print(nca)
print(summ)
