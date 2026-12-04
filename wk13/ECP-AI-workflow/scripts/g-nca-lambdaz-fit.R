# ------------------------------------------------------------------
# Project:  ECP-AI-workflow
# Path:     scripts/g-nca-lambdaz-fit.R
# Author:   Mutaz Jaber
# Created:  2026-12-04
# ------------------------------------------------------------------


library(tidyverse)
library(mrggsave)

options(mrg.script = "g-nca-lambdaz-fit.R")
options(mrggsave.path.type = "none")

conc <- read_csv("data/derived/nca-conc.csv", show_col_types = FALSE)
fit <- read_csv("data/derived/nca-lambdaz-fit.csv", show_col_types = FALSE)

# Terminal points used by PKNCA: observations from the first lambda_z time onward
d <- conc %>%
  left_join(fit, by = "ID") %>%
  filter(DV > 0) %>%
  mutate(
    terminal = TIME >= lambda.z.time.first,
    panel = factor(sprintf("ID %d (adj R2 = %.3f, %s)", ID, ADJ_R2,
                           ifelse(ACCEPTED, "accepted", "rejected")))
  )

# Log-linear regression of the terminal phase for each ID
lines <- d %>%
  filter(terminal) %>%
  group_by(ID, panel) %>%
  group_modify(~ {
    m <- lm(log(DV) ~ TIME, data = .x)
    tibble(TIME = seq(min(.x$TIME), max(conc$TIME), length.out = 50)) %>%
      mutate(DV = exp(predict(m, newdata = .)))
  }) %>%
  ungroup()

p <- ggplot(d, aes(TIME, DV)) +
  geom_line(data = lines, colour = "firebrick") +
  geom_point(aes(colour = terminal)) +
  scale_colour_manual(values = c(`TRUE` = "firebrick", `FALSE` = "grey50"),
                      labels = c(`TRUE` = "Used in fit", `FALSE` = "Not used"),
                      name = NULL) +
  scale_y_log10() +
  facet_wrap(~panel) +
  labs(x = "Time (h)", y = "Concentration (log scale)") +
  theme_bw() +
  theme(legend.position = "bottom", strip.text = element_text(size = 7))

mrggsave(p, stem = "nca-lambdaz-fit", dir = "deliv/figures", width = 9, height = 7)
