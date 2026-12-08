# Reproducibility audit

## Data gate

The private December 8, 2026 run used month-end adjusted closes from Yahoo Finance via yfinance. Quantmod could not establish a session from this VM. Daily-to-month-end and direct monthly Yahoo observations both produced 80 prices and 79 returns per ticker, with at most 0.0001% relative price difference at the reported precision. These are two sampling methods on the same provider, not independent vendor observations.

As a separate sanity check, all five funds' yearly returns for 2022–2024 calculated from successive December adjusted closes were compared with the public Total Real Returns figures; differences were at most 0.027 percentage points. That comparison checks 15 return ratios, not individual adjusted-price levels, and the site's upstream data independence was not established.

The historical preview is not bundled. Yahoo's terms say automated collection requires express prior permission. Availability through a client does not establish that permission or clearance for publishing outputs from the retrieved data. Verify permission, or build from a properly licensed CSV, before releasing historical results. See [provider checks](data/README.md). Never publish raw prices or keys.

## Design and code

- **Calendar and returns:** April 2020 prices establish the baseline. May 2020 is the first return ending month. The import requires each fund and every month through November 2026 exactly once. An explicit calendar prevents interpreting a multi-month price change as one month. No December 2026 partial month enters.
- **Inferences and scaling:** sample SD uses the n−1 denominator. Pointwise Student's t mean and chi-square SD intervals use classical iid assumptions; they are not robust to dependence or nonnormality. No Sharpe confidence interval, bootstrap or ES is claimed. Arithmetic annualized Sharpe subtracts the monthly risk-free rate once and scales by the square root of 12; this scaling does not correct serial dependence.
- **Risk and optimization:** model-based normal VaR at fixed investment is conditional on the fitted model. The two optimizations impose the same exact monthly return and budget constraints; only the long-only case adds sign restrictions. An infeasible long-only target fails explicitly. Weights, volatility and gross exposure are calculated before rounding. These are in-sample estimates without leverage limits in the short-enabled case, not an investment recommendation or walk-forward performance test.
- **Trailing diagnostics:** each window uses only the return ending in the labeled month and its preceding 23 months. Full-sample optimization is not presented as implementable with contemporaneously available data. Risk share uses weighted marginal volatility divided by portfolio volatility.
- **Independent check:** the build computes returns using price differences, covariance using centered cross-products, and short-enabled weights using a closed form. It enumerates feasible supports to independently recover the long-only optimum. It also compares volatility intervals, tails, Sharpe, correlation and rolling stock–bond correlation. The PDF/README checker matched eight headline lines with zero mismatches in both the synthetic and private empirical builds.
