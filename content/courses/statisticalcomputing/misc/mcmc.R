set.seed(321)
y <- c(-2.15,  1.93,  2.09,  0.23,  1.57,
       1.55,  2.28, -0.97,  0.48,  0.87,  
       0.82, 1.09,  2.24,  0.14,  3.86, 
       -0.19,  1.09, -1.47, 0.82, -0.14)
J <- 100000
thetas <- matrix(NA, nrow = J + 1, ncol = 2)
thetas[1, ] <- -1
for (j in 2:(J + 1)) {
  prop <- rnorm(2, thetas[j - 1, ], sd = 0.1)
  alpha <- min(1, 
               exp(sum(dnorm(y, mean = prop[1], 
                             sd = sqrt(exp(prop[2])),  log = TRUE)) - 
                        sum(dnorm(y, mean = thetas[j - 1, 1], 
                                  sd = sqrt(exp(thetas[j - 1, 2])), log = TRUE))))
  if (alpha > runif(1)) {
    thetas[j, ] <- prop 
  } else {
    thetas[j, ] <- thetas[j - 1, ]
  }
}
mean(thetas[-1, 1] != thetas[-nrow(thetas), 1]) # Acceptance rate of 84%

library(coda)
effectiveSize(thetas[201:J, ])

mean(thetas[201:J, 1])
var(thetas[201:J, 1])

mean(exp(thetas[201:J, 2]))
var(exp(thetas[201:J, 2]))

quantile(thetas[201:J, 1], c(0.025, 0.975))
quantile(exp(thetas[201:J, 2]), c(0.025, 0.975))
plot(density(thetas[201:J, 1]))
plot(density(exp(thetas[201:J, 2])))
