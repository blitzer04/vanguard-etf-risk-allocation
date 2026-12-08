source("R/analysis.R")

fixture_prices <- function() {
  set.seed(424)
  x <- matrix(rnorm((length(price_months) - 1) * 5, sd = .025), ncol = 5)
  x <- sweep(x, 2, c(.012, -.001, .009, .006, .010) - colMeans(x), "+")
  x[, 2] <- x[, 2] + .6 * (x[, 1] - mean(x[, 1]))
  prices <- apply(rbind(rep(100, 5), 1 + x), 2, cumprod)
  data.frame(month = rep(format(price_months, "%Y-%m"), 5),
             ticker = rep(tickers, each = length(price_months)),
             adjusted_close = as.vector(prices))
}

fixture_rates <- function() {
  data.frame(observation_date = price_months[-1],
             TB3MS = seq(.25, 5.25, length.out = length(price_months) - 1))
}

if (sys.nframe() == 0L) {
  source("scripts/fetch.R")
  quotes <- xts::xts(cbind(VTI.Close = c(200, 220, 230, 240),
                          VTI.Adjusted = c(100, 110, 115, 120)),
                     as.Date(c("2020-04-01", "2020-04-30", "2026-11-30", "2026-12-01")))
  calls <- 0L
  waits <- integer()
  fetched <- fetch("VTI", function(symbol, src, from, to, periodicity, auto.assign) {
    stopifnot(symbol == "VTI", src == "yahoo", from == as.Date("2020-04-01"),
              to == as.Date("2026-12-01"), periodicity == "daily", !auto.assign)
    calls <<- calls + 1L
    if (calls == 1L) stop("Transient failure")
    quotes
  }, function(seconds) waits <<- c(waits, seconds))
  stopifnot(identical(fetched$month, c("2020-04", "2026-11")),
            identical(fetched$adjusted_close, c(110, 115)), identical(waits, 4))
  cat("Yahoo fetch fixture passed: retry, adjusted close, month-end selection and date bounds.\n")
  price <- fixture_prices()
  ret <- monthly_returns(price[nrow(price):1, ])
  rates <- fixture_rates()
  rf <- monthly_bill_proxy(rates[nrow(rates):1, ], rownames(ret))
  stopifnot(abs(rf[1] - (1 / (1 - .0025 * 91 / 360))^(31 / 91) + 1) < 1e-12,
            inherits(try(monthly_bill_proxy(rates[-1, ], rownames(ret)), silent = TRUE),
                     "try-error"))
  result <- analyze(ret, rf)
  a <- result$stats
  stopifnot(nrow(ret) == 79L, rownames(ret)[1] == "2020-05",
            tail(rownames(ret), 1) == "2026-11",
            abs(ret[1, 1] - (price$adjusted_close[2] / price$adjusted_close[1] - 1)) < 1e-12,
            inherits(try(monthly_returns(price[-1, ]), silent = TRUE), "try-error"),
            inherits(try(monthly_returns(rbind(price, price[1, ])), silent = TRUE), "try-error"),
            inherits(try(monthly_returns(transform(price, adjusted_close = 0)), silent = TRUE),
                     "try-error"))
  s <- cov(ret)
  mu <- colMeans(ret)
  k <- cbind(1, mu)
  inv <- solve(s, k)
  closed_form <- drop(inv %*% solve(crossprod(k, inv), c(1, target_monthly)))
  stopifnot(max(abs(closed_form - result$weights[, "Shorts"])) < 1e-12,
            all(result$weights[, "Long_only"] >= -1e-10),
            abs(sum(result$weights[, "Long_only"] * mu) - target_monthly) < 1e-12,
            abs(sum(result$risk$share) - 1) < 1e-12,
            isTRUE(all.equal(unname(a$annual_sharpe),
                             unname(apply(ret - rf, 2, function(x) sqrt(12) * mean(x) / sd(x))))),
            isTRUE(all.equal(unname((78 * a$sd^2) / a$sd_low^2), rep(qchisq(.975, 78), 5))),
            result$trailing$month[1] == "2022-04",
            tail(result$trailing$month, 1) == "2026-11",
            abs(result$trailing$vti_bnd_correlation[1] -
                cor(ret[1:24, "VTI"], ret[1:24, "BND"])) < 1e-12)
  binding <- analyze(ret, rf, target = .0118)$weights
  stopifnot(min(binding[, "Shorts"]) < 0,
            min(binding[, "Long_only"]) >= -1e-10,
            inherits(try(minimum_variance(mu, s, .02, TRUE), silent = TRUE), "try-error"))
  cat("Synthetic tests passed: coverage, returns, Sharpe, SD CI, weights, risk and trailing windows.\n")
}
