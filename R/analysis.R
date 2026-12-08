tickers <- c("VTI", "BND", "VEA", "VWO", "VIG")
price_months <- seq(as.Date("2020-04-01"), as.Date("2026-11-01"), by = "month")
rf_monthly <- 0.00333
target_monthly <- 0.005

monthly_returns <- function(data, months = price_months) {
  required <- c("month", "ticker", "adjusted_close")
  if (!all(required %in% names(data))) stop("CSV requires month, ticker, adjusted_close")
  data$month <- as.character(data$month)
  if (anyNA(data[, required]) || any(!data$ticker %in% tickers) ||
      any(!data$month %in% format(months, "%Y-%m"))) {
    stop("Unexpected ticker, month or missing value")
  }
  if (!is.numeric(data$adjusted_close) ||
      any(!is.finite(data$adjusted_close) | data$adjusted_close <= 0)) {
    stop("Adjusted closes must be positive finite numbers")
  }
  keys <- paste(data$month, data$ticker)
  expected <- as.vector(outer(format(months, "%Y-%m"), tickers, paste))
  if (anyDuplicated(keys) || !setequal(keys, expected)) {
    stop("Expected exactly one price per ticker for every study month")
  }
  prices <- matrix(data$adjusted_close[match(expected, keys)], nrow = length(months),
                   dimnames = list(format(months, "%Y-%m"), tickers))
  prices[-1L, , drop = FALSE] / prices[-nrow(prices), , drop = FALSE] - 1
}

minimum_variance <- function(mu, sigma, target = NULL, long_only = FALSE) {
  n <- length(mu)
  constraints <- matrix(1, n, 1)
  limits <- 1
  if (!is.null(target)) {
    if (long_only && (target < min(mu) || target > max(mu))) {
      stop("Long-only target is outside the range of sample means")
    }
    constraints <- cbind(constraints, mu)
    limits <- c(limits, target)
  }
  meq <- length(limits)
  if (long_only) {
    constraints <- cbind(constraints, diag(n))
    limits <- c(limits, rep(0, n))
  }
  weights <- quadprog::solve.QP(2 * sigma, numeric(n), constraints, limits, meq)$solution
  stopifnot(abs(sum(weights) - 1) < 1e-8,
            is.null(target) || abs(sum(weights * mu) - target) < 1e-8,
            !long_only || min(weights) >= -1e-8)
  setNames(weights, names(mu))
}

analyze <- function(returns, rf = rf_monthly, target = target_monthly) {
  n <- nrow(returns)
  stopifnot(n >= 24L, all(is.finite(returns)), identical(colnames(returns), tickers))
  mu <- colMeans(returns)
  sigma <- cov(returns)
  sd <- sqrt(diag(sigma))
  if (any(sd <= 0)) stop("At least one return series has no variation")
  margin <- qt(.975, n - 1) * sd / sqrt(n)
  stats <- data.frame(ticker = tickers, mean = mu, sd = sd,
                      mean_low = mu - margin, mean_high = mu + margin,
                      sd_low = sd * sqrt((n - 1) / qchisq(.975, n - 1)),
                      sd_high = sd * sqrt((n - 1) / qchisq(.025, n - 1)),
                      annual_sharpe = sqrt(12) * (mu - rf) / sd,
                      var_1 = -100000 * qnorm(.01, mu, sd),
                      var_5 = -100000 * qnorm(.05, mu, sd))
  weights <- cbind(Shorts = minimum_variance(mu, sigma, target),
                   Long_only = minimum_variance(mu, sigma, target, TRUE))
  equity <- sigma[tickers != "BND", tickers != "BND"]
  w <- rep(1 / nrow(equity), nrow(equity))
  ew_sd <- sqrt(drop(crossprod(w, equity %*% w)))
  marginal <- drop(equity %*% w) / ew_sd
  risk <- data.frame(ticker = rownames(equity), weight = w, marginal = marginal,
                     component = w * marginal, share = w * marginal / ew_sd)
  trailing <- do.call(rbind, lapply(seq.int(24L, n), function(i) {
    window <- returns[(i - 23L):i, , drop = FALSE]
    data.frame(month = rownames(returns)[i], ticker = tickers,
               mean = colMeans(window), sd = apply(window, 2, stats::sd),
               vti_bnd_correlation = cor(window[, "VTI"], window[, "BND"]))
  }))
  list(stats = stats, correlation = cor(returns), weights = weights, risk = risk,
       trailing = trailing, portfolio_sd = sqrt(diag(t(weights) %*% sigma %*% weights)),
       gross = colSums(abs(weights)), returns = returns)
}
