# Vanguard ETF Risk and Allocation

**[Read the report (PDF)](paper/report.pdf)**

How did five Vanguard ETFs differ in monthly return, volatility and diversification, and how does prohibiting short positions change a minimum-variance allocation at a fixed return target?

The analysis uses VTI, BND, VEA, VWO and VIG. April 2020 is the first adjusted-close observation because the study window starts at the April month-end. The first measured return is May 2020, and the last is November 2026. The data contract therefore requires 80 prices and 79 returns per fund.

The analysis uses simple monthly total-return proxies, annualized Sharpe ratios based on month-matched Treasury bill excess returns, and trailing 24-month windows. The minimum-variance comparison fixes the target at 0.5% monthly for both portfolios; the results are descriptive and do not predict performance.

## Reproduce locally

Install R with quadprog, ggplot2 and quantmod, plus Pandoc and a LaTeX installation with pdflatex and PSNFSS. To verify document numbers, install Python's pypdf.

    Rscript tests/test-analysis.R
    Rscript scripts/fetch.R data/local/adjusted.csv
    curl -fL 'https://fred.stlouisfed.org/graph/fredgraph.csv?id=TB3MS&cosd=2020-05-01&coed=2026-11-01' -o data/local/tb3ms.csv
    Rscript scripts/build.R data/local/adjusted.csv data/local/tb3ms.csv build/study
    python scripts/check-documents.py build/study

The fetch script uses Yahoo Finance through quantmod; use it only as the provider terms permit. No Alpha Vantage key is required. Alternatively supply [your own adjusted-price CSV](data/README.md). Use FRED's monthly TB3MS export for the risk-free proxy. The build writes the report, figures and aggregate tables to a new directory. Raw prices and rate inputs are not included.

## Results at a glance

- 79 monthly returns: 2020-05 through 2026-11.
- Mean monthly Treasury bill proxy: 0.255%.
- VTI: mean 1.37%; SD 4.48%; annual Sharpe 0.86.
- BND: mean 0.01%; SD 1.70%; annual Sharpe -0.50.
- VEA: mean 1.15%; SD 4.57%; annual Sharpe 0.67.
- VWO: mean 0.85%; SD 4.23%; annual Sharpe 0.49.
- VIG: mean 1.20%; SD 3.89%; annual Sharpe 0.84.
- Gross exposure: 171.16% shorts allowed; 100.00% long only.
- Monthly portfolio SD: 2.23% shorts allowed; 2.33% long only.

![Monthly sample means and standard deviations.](docs/figures/risk-return.png)

Monthly sample means and standard deviations.

![Pairwise Pearson correlations on a common monthly sample.](docs/figures/correlation.png)

Pairwise Pearson correlations on a common monthly sample.

![Shorts-allowed and long-only weights under the same equality target.](docs/figures/allocation.png)

Shorts-allowed and long-only weights under the same equality target. This is an in-sample comparison, not a backtest.
