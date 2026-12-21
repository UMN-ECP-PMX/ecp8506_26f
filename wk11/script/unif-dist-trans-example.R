x <- rnorm(10000, mean = 70, sd = 15)

hist(x, breaks = 30)

u <- pnorm(x, mean = 70, sd = 15)

hist(u, breaks = 30)
