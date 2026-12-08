# Executive summary

This study compares monthly return, volatility and portfolio allocation across five Vanguard ETFs: the total US stock market (VTI), US investment-grade bonds (BND), developed markets outside the US (VEA), emerging markets (VWO), and US dividend-growth stocks (VIG).

# Data and return measurement

The study uses month-end adjusted closing prices from April 2020 through November 2026, with April providing the baseline for the first monthly return. The import requires a contiguous, common calendar across all funds. Simple return is current adjusted close divided by preceding adjusted close, minus one.

# Return and volatility diagnostics

The analysis reports arithmetic means, sample standard deviations, and pointwise mean and volatility intervals using Student's t and chi-square reference distributions. These intervals rely on independent observations and, for exact coverage, normality. Annualized Sharpe uses the monthly excess mean over a fixed 0.333% monthly reference rate and square-root-of-time scaling. This rate is a modeling assumption, not a time series of realized cash yields.

# Covariance, tail loss and rolling statistics

The sample covariance uses common monthly observations; the heatmap reports pairwise Pearson correlations. Normal-model VaR reports one-month 1% and 5% loss quantiles for a USD 100,000 investment per fund. It is not expected shortfall or a guarantee. Trailing 24-month diagnostics describe time variation without demonstrating structural breaks. The rolling windows overlap and should not be treated as independent estimates.

# Risk budgeting and asset allocation

The four stock ETFs have equal weights in the component-volatility calculation. Multiplying each volatility derivative by its portfolio weight gives the weighted component. Components sum to total portfolio volatility. The same 0.5% monthly target and fully invested net constraint are used for both minimum-variance allocations. The long-only allocation also requires nonnegative weights. Both are fitted on the full sample; neither is a backtest. Trading costs, borrowing costs, taxes and estimation error are not modeled.
