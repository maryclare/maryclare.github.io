rm(list = ls())
# Read in the data
data <- read.csv("~/Downloads/prism.csv",
                 skip = 10)
rf <- data[, 2]

# Define normal and gamma negative log likelihoods
# for optim
normalnll <- function(par, y) {
  -sum(dnorm(y, par[1], sd = sqrt(exp(par[2])),
             log = TRUE))
}

gammanll <- function(par, y) {
  -sum(dgamma(y, shape = exp(par[1]), rate = exp(par[2]),
              log = TRUE))
}

# Compute the normal MLE's
opt <- optim(c(mean(rf), log(var(rf))), 
             normalnll, y = rf,
             method = "L-BFGS-B", hessian = TRUE)
muhat <- opt$par[1] # Estimated mean
vmuhat <- solve(opt$hessian)[1, 1] # Estimated sampling variance of mean estimate
sdhat <- sqrt(exp(opt$par[2])) # Estimated standard deviation

# Simulate from the fitted normal model to get an alternative
# measure of the sampling variance for the mean
sim <- 10000
ests <- matrix(NA, nrow = sim, ncol = 2)
for (i in 1:sim) {
  yrep <- rnorm(length(rf), mean = muhat, sd = sdhat)
  opt <- optim(rnorm(2), 
               normalnll, y = yrep,
               method = "L-BFGS-B")
  ests[i, ] <- c(opt$par[1], exp(opt$par[2]) )
}
var(ests[, 1]) # Simulation based estimated sampling variance of the mean
vmuhat # Asymptotic sampling variance of the mean

# Compute gamma MLEs
optg <- optim(rnorm(2), 
              gammanll, y = rf,
              method = "L-BFGS-B")
ahat <- exp(optg$par[1])
bhat <- exp(optg$par[2])
ahat/bhat # Estimated mean based on gamma parameter estimates

# We're not even going to try to compute the asymptotic 
# approximate estimates of the sampling variability of the 
# mean because it's a nonlinear function of the parameters we
# optimized over...instead we'll simulate
estsg <- matrix(NA, nrow = sim, ncol = 2)
mus <- rep(NA, sim)
for (i in 1:sim) {
  yrep <- rgamma(length(rf), shape = ahat, rate = bhat)
  opt <- optim(rnorm(2), 
               gammanll, y = yrep,
               method = "L-BFGS-B")
  estsg[i, ] <- exp(opt$par)
  mus[i] <- exp(opt$par)[1]/exp(opt$par[2])
}

# Compare observed data distribution to estimated 
# normal and gamma densities
hist(rf, freq = FALSE, breaks = 20)
curve(dnorm(x, mean = muhat, sd = sdhat),
      add = TRUE, col = "blue")
curve(dgamma(x, shape = ahat, rate = bhat),
      add = TRUE, col = "red")
# Compare normal and gamma based mean estimates and
# simulation based sampling variances
muhat
var(ests[, 1])
ahat/bhat
var(mus)
# The results don't change much!

# Now let's try MCMC to simulate from the posterior
# of the mean and variances in the normal model - 
# Assume a normal distribution for the data and 
# uniform priors on the mean and log variance
mcmcsim <- 100000
mu0 <- muhat
lsigsq0 <- log(sdhat^2)
mumcmc <- rep(NA, mcmcsim)
lsigsqmcmc <- rep(NA, mcmcsim)
mumcmc[1]<- mu0 
lsigsqmcmc[1] <- lsigsq0
for (i in 2:mcmcsim) {
  prop <- rnorm(2, c(mumcmc[i - 1], lsigsqmcmc[i - 1]), sd = 0.5)
  alpha <- min(1, 
               exp(sum(dnorm(rf, mean = prop[1], 
                             sd = sqrt(exp(prop[2])),  log = TRUE)) - 
                     sum(dnorm(rf, mean = mumcmc[i - 1],
                               sd = sqrt(exp(lsigsqmcmc[i - 1])), log = TRUE))))
  if (runif(1) < alpha)  {
    mumcmc[i] <- prop[1]
    lsigsqmcmc[i] <- prop[2]
  } else {
    mumcmc[i] <- mumcmc[i- 1]
    lsigsqmcmc[i] <- lsigsqmcmc[i - 1]
  }
}
mean(mumcmc[-1] != mumcmc[-length(mumcmc)])
# We get similar results as from the likelihood based
# method here!
mean(mumcmc)
var(mumcmc)
