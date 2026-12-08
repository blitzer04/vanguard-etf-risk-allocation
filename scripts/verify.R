verify <- function(res, prices, rates, rf) {
  equal <- function(a, b, tolerance = 1e-9) {
    stopifnot(isTRUE(all.equal(unname(a), unname(b), tolerance = tolerance)))
  }
  r <- vapply(tickers, function(ticker) {
    series <- prices[prices$ticker == ticker, ]
    p <- series$adjusted_close[order(series$month)]
    diff(p) / head(p, -1)
  }, numeric(length(price_months) - 1))
  equal(r, res$returns)
  n <- nrow(r)
  m <- colSums(r) / n
  centered <- sweep(r, 2, m)
  s <- crossprod(centered) / (n - 1)
  sd <- sqrt(diag(s))
  equal(m, res$stats$mean)
  equal(sd, res$stats$sd)
  calendar <- seq(price_months[2], by = "month", length.out = n + 1L)
  discounts <- setNames(rates$TB3MS, rates$observation_date)[as.character(head(calendar, -1))]
  settlement <- 100 - discounts * 91 / 360
  implied <- (100 / settlement)^(as.numeric(diff(calendar)) / 91) - 1
  equal(implied, rf)
  excess <- r - matrix(implied, n, length(tickers))
  average <- colSums(excess) / n
  excess_sd <- sqrt(diag(crossprod(sweep(excess, 2, average))) / (n - 1))
  equal(12 * average / sqrt(12 * excess_sd^2), res$stats$annual_sharpe)
  equal(pchisq((n - 1) * sd^2 / res$stats$sd_low^2, n - 1), rep(.975, 5))
  equal(pchisq((n - 1) * sd^2 / res$stats$sd_high^2, n - 1), rep(.025, 5))
  equal(cov2cor(s), res$correlation)
  equal(pnorm((-res$stats$var_1 / 100000 - m) / sd), rep(.01, 5))
  equal(pnorm((-res$stats$var_5 / 100000 - m) / sd), rep(.05, 5))
  varying <- function(i) {
    k <- cbind(1, m[i])
    inv <- solve(s[i, i], k)
    w <- numeric(length(m))
    w[i] <- drop(inv %*% solve(crossprod(k, inv), c(1, target_monthly)))
    w
  }
  equal(varying(seq_along(m)), res$weights[, "Shorts"])
  possible <- unlist(lapply(2:length(m), function(k) {
    combn(seq_along(m), k, function(i) tryCatch(varying(i), error = function(e) NULL),
          simplify = FALSE)
  }), recursive = FALSE)
  single <- lapply(which(abs(m - target_monthly) < 1e-10), function(i) as.numeric(seq_along(m) == i))
  possible <- Filter(function(w) length(w) && min(w) >= -1e-10, c(possible, single))
  variance <- function(w) drop(crossprod(w, s %*% w))
  equal(possible[[which.min(vapply(possible, variance, 0))]], res$weights[, "Long_only"])
  equal(sqrt(apply(res$weights, 2, variance)), res$portfolio_sd)
  equal(apply(abs(res$weights), 2, sum), res$gross)
  equal(sum(res$risk$share), 1)
  rolling <- res$trailing[res$trailing$ticker == "VTI", ]
  equal(rolling$vti_bnd_correlation, vapply(24:n, function(i) {
    x <- r[(i - 23):i, 1:2]
    cov2cor(crossprod(sweep(x, 2, colMeans(x))))[1, 2]
  }, 0))
  cat("Independent recomputation: returns, moments, intervals, Sharpe, VaR, correlations and weights agree.\n")
}
