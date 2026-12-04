# ------------------------------------------------------------------
# Project:  ECP-AI-workflow
# Path:     scripts/g-popPK-dv-pred.R
# Author:   Mutaz Jaber
# Created:  2026-12-04
# ------------------------------------------------------------------


library(tidyverse)
library(nlmixr2)
library(xpose)
library(xpose.nlmixr2)
library(mrggsave)

options(mrg.script = "g-popPK-dv-pred.R")
options(mrggsave.path.type = "none")

fit <- readRDS("data/derived/popPK-fit-1cmt-oral.rds")
xpdb <- xpose_data_nlmixr2(fit)

p <- dv_vs_pred(xpdb, title = NULL, subtitle = NULL, caption = NULL)

mrggsave(p, stem = "popPK-dv-pred", dir = "deliv/figures", width = 5, height = 5)
