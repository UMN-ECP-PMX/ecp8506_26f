# ------------------------------------------------------------------
# Project:  ECP-AI-workflow
# Path:     scripts/g-popPK-ind-plots.R
# Author:   Mutaz Jaber
# Created:  2026-12-04
# ------------------------------------------------------------------


library(tidyverse)
library(nlmixr2)
library(mrggsave)

options(mrg.script = "g-popPK-ind-plots.R")
options(mrggsave.path.type = "none")

fit <- readRDS("data/derived/popPK-fit-1cmt-oral.rds")
# xpose::ind_plots() fails to render with the installed ggplot2 (paginated facets),
# so individual plots are built directly from the fit data
d <- as_tibble(fit) %>%
  mutate(ID = factor(ID, levels = sort(unique(as.numeric(as.character(ID))))))

p <- ggplot(d, aes(TIME)) +
  geom_line(aes(y = PRED, linetype = "PRED"), colour = "blue") +
  geom_line(aes(y = IPRED, linetype = "IPRED"), colour = "red") +
  geom_point(aes(y = DV)) +
  scale_linetype_manual(values = c(PRED = "dashed", IPRED = "solid"), name = NULL) +
  facet_wrap(~ID, labeller = label_both) +
  labs(x = "Time (h)", y = "Concentration") +
  theme_bw() +
  theme(legend.position = "bottom")

mrggsave(p, stem = "popPK-ind-plots", dir = "deliv/figures", width = 9, height = 7)
