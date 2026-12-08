# Executive summary

This study compares monthly return, volatility and portfolio allocation across five Vanguard ETFs: the total US stock market (VTI), US investment-grade bonds (BND), developed markets outside the US (VEA), emerging markets (VWO), and US dividend-growth stocks (VIG).

# Data and return measurement

The study uses month-end adjusted closing prices from April 2020 through November 2026, with April providing the baseline for the first monthly return. The import requires a contiguous, common calendar across all funds. Simple return is current adjusted close divided by preceding adjusted close, minus one.

# Return and volatility diagnostics

The analysis reports arithmetic means, sample standard deviations, and pointwise mean and volatility intervals using Student's t and chi-square reference distributions. These intervals rely on independent observations and, for exact coverage, normality.

For Sharpe ratios, each ETF return is matched to the same month's average three-month US Treasury bill secondary market rate (Federal Reserve Board H.15, FRED series TB3MS). This is an annualized bank-discount quote, not an investment return. For a decimal discount quote d, the price per unit of face value is approximated as 1 minus d times 91/360. The reciprocal price is compounded over the month's calendar days divided by 91, then one is subtracted to obtain the monthly proxy. This within-month average is an ex post benchmark, not the realized return of a bill purchased before the month. Annualized Sharpe is the mean of the monthly excess returns divided by their sample standard deviation, multiplied by the square root of 12.

# Covariance, tail loss and rolling statistics

The sample covariance uses common monthly observations; the heatmap reports pairwise Pearson correlations. Normal-model VaR reports one-month 1% and 5% loss quantiles for a USD 100,000 investment per fund. It is not expected shortfall or a guarantee. Trailing 24-month diagnostics describe time variation without demonstrating structural breaks. The rolling windows overlap and should not be treated as independent estimates.

# Risk budgeting and asset allocation

The four stock ETFs have equal weights in the component-volatility calculation. Multiplying each volatility derivative by its portfolio weight gives the weighted component. Components sum to total portfolio volatility. The same 0.5% monthly target and fully invested net constraint are used for both minimum-variance allocations. The long-only allocation also requires nonnegative weights. Both are fitted on the full sample; neither is a backtest. Trading costs, borrowing costs, taxes and estimation error are not modeled.
