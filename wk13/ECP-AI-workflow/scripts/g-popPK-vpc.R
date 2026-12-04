# ------------------------------------------------------------------
# Project:  ECP-AI-workflow
# Path:     scripts/g-popPK-vpc.R
# Author:   Mutaz Jaber
# Created:  2026-12-04
# ------------------------------------------------------------------


library(tidyverse)
library(nlmixr2)
library(mrggsave)

options(mrg.script = "g-popPK-vpc.R")
options(mrggsave.path.type = "none")

fit <- readRDS("data/derived/popPK-fit-1cmt-oral.rds")

set.seed(1234)
p <- vpcPlot(fit, n = 500, show = list(obs_dv = TRUE),
             xlab = "Time (h)", ylab = "Concentration")

mrggsave(p, stem = "popPK-vpc", dir = "deliv/figures", width = 6, height = 5)
