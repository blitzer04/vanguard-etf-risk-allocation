# Vanguard ETF Risk and Allocation

How did five Vanguard ETFs differ in monthly return, volatility and diversification, and how does prohibiting short positions change a minimum-variance allocation at a fixed return target?

The analysis uses VTI, BND, VEA, VWO and VIG. April 2020 is the first adjusted-close observation because the study window starts at the April month-end. The first measured return is May 2020, and the last is November 2026, the latest complete month. The data contract therefore requires 80 prices and 79 returns per fund.

The analysis uses simple monthly total-return proxies, an arithmetic annualized Sharpe with a constant 0.333% monthly risk-free rate, and trailing 24-month windows. The minimum-variance comparison fixes the target at 0.5% monthly for both portfolios; the results are descriptive and do not predict performance.

## Reproduce locally

Install R with quadprog, ggplot2 and quantmod, plus Pandoc and a LaTeX installation with pdflatex and PSNFSS. To verify document numbers, install Python's pypdf.

    Rscript tests/test-analysis.R
    Rscript scripts/fetch.R data/local/adjusted.csv
    Rscript scripts/build.R data/local/adjusted.csv build/study
    python scripts/check-documents.py build/study

The fetch script uses Yahoo Finance through quantmod; use it only as the provider terms permit. No Alpha Vantage key is required. Alternatively supply [your own adjusted-price CSV](data/README.md). Build output goes in a new directory and contains the rendered report, README figures and aggregate tables. No historical results are bundled pending a complete, permitted price source.
