# ------------------------------------------------------------------
# Project:  ECP-AI-workflow
# Path:     scripts/g-popPK-cwres-pred.R
# Author:   Mutaz Jaber
# Created:  2026-12-04
# ------------------------------------------------------------------


library(tidyverse)
library(nlmixr2)
library(xpose)
library(xpose.nlmixr2)
library(mrggsave)

options(mrg.script = "g-popPK-cwres-pred.R")
options(mrggsave.path.type = "none")

fit <- readRDS("data/derived/popPK-fit-1cmt-oral.rds")
xpdb <- xpose_data_nlmixr2(fit)

p <- res_vs_pred(xpdb, res = "CWRES", title = NULL, subtitle = NULL, caption = NULL)

mrggsave(p, stem = "popPK-cwres-pred", dir = "deliv/figures", width = 5, height = 5)
