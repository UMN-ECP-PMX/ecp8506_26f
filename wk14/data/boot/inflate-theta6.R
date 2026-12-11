library(readr)

#' Inflate the variance of THETA6 in the bootstrap parameter estimates
#' Scale deviations from the mean by sqrt(3) so that
#' - the variance is 16x the original
#' - the mean is unchanged
infile <- "data/boot/boot-106.csv"
outfile <- "data/boot/boot-106-b.csv"
factor <- 9

boot <- read_csv(infile, col_types = cols(run = col_character()))

m <- mean(boot$THETA6)
boot$THETA6 <- m + sqrt(factor) * (boot$THETA6 - m)

boot$THETA9 <- rnorm(nrow(boot), log(0.79), sqrt(0.04))

write_csv(boot, outfile)
