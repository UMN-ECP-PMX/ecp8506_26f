# ------------------------------------------------------------------
# Project:  ECP-AI-workflow
# Path:     scripts/popPK-model-1cmt-oral-lag.R
# Author:   Mutaz Jaber
# Created:  2026-12-04
# ------------------------------------------------------------------


library(tidyverse)
library(nlmixr2)

popdata <- read_csv("data/derived/popPK-data.csv", show_col_types = FALSE)

# One-compartment model, first-order oral absorption with lag time, proportional residual error
one_cmt_oral_lag <- function() {
  ini({
    lka <- log(1.5)    # absorption rate constant (1/h)
    lcl <- log(3)      # apparent clearance CL/F
    lvc <- log(35)     # apparent volume V/F
    ltlag <- log(0.2)  # absorption lag time (h)
    etalka ~ 0.3
    etalcl ~ 0.1
    etalvc ~ 0.1
    prop.err <- 0.2
  })
  model({
    ka <- exp(lka + etalka)
    cl <- exp(lcl + etalcl)
    vc <- exp(lvc + etalvc)
    tlag <- exp(ltlag)
    kel <- cl / vc

    d/dt(depot)   <- -ka * depot
    alag(depot)   <- tlag
    d/dt(central) <- ka * depot - kel * central

    cp <- central / vc
    cp ~ prop(prop.err)
  })
}

fit <- nlmixr2(one_cmt_oral_lag, popdata, est = "focei",
               control = foceiControl(print = 0))

print(fit)

dir.create("deliv/tables", showWarnings = FALSE, recursive = TRUE)
saveRDS(fit, "data/derived/popPK-fit-1cmt-oral-lag.rds")
write_csv(as_tibble(fit$parFixedDf, rownames = "parameter"),
          "deliv/tables/popPK-parameters-lag.csv")
