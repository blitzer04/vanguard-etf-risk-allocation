# Monthly price data

Supply a CSV with columns \`month,ticker,adjusted_close\` (month as YYYY-MM, ticker uppercase, and a positive numeric adjusted close). Include exactly one row per month and fund for April 2020 through November 2026, inclusive, using the last trading day's USD close adjusted consistently for splits and distributions. Do not substitute unadjusted close. Store the file under ignored \`data/local/\`; keep source, terms and snapshot date separately. The import validates completeness, uniqueness and values, but cannot verify a CSV's provenance or vendor adjustment semantics.

The project archive has no ETF price CSV. \`scripts/fetch.R\` uses \`quantmod::getSymbols(src = "yahoo")\`, then selects the last trading day's adjusted close in each calendar month. It rejects incomplete data and does not require an Alpha Vantage key. Use Yahoo Finance only as its [terms](https://legal.yahoo.com/us/en/yahoo/terms/otos/index.html) permit; if unavailable, use the CSV import above. Set a non-sensitive \`DATA_SOURCE_LABEL\` (for example, "Yahoo Finance via quantmod") for generated output. Independently confirm permission before releasing derived results. Do not publish raw prices or private snapshots.

For the risk-free proxy, download [FRED TB3MS](https://fred.stlouisfed.org/series/TB3MS), the Federal Reserve Board's monthly three-month Treasury bill secondary market rate on a discount basis. Keep the CSV with columns `observation_date,TB3MS` in `data/local/`; each return month from May 2020 to November 2026 needs a nonmissing rate. The analysis converts the annual discount quote to a monthly investment-return equivalent using a 91-day bill, a 360-day discount convention, and actual calendar days per month. The monthly average is used for ex post comparison, not presented as a return earned or a rate available at the beginning of the month.

The published outputs contain only analysis summaries and figures, not the price or FRED inputs. Run the fetch script yourself only under Yahoo's terms or use a properly licensed CSV.

## Source checks from this VM

| Source | Result | Access and terms |
|---|---|---|
| Stooq monthly CSV | HTTP 200 returned a JavaScript browser challenge instead of CSV on the .com and .pl endpoints | No usable CSV or redistribution permission verified. |
| Tiingo daily API | HTTP 403: Please supply a token | A Tiingo account API token is required; pricing reachable, plan coverage and permission for the intended outputs unverified. |
| Alpha Vantage monthly adjusted | HTTP 200; demo works for IBM but returns a demo-key restriction for VTI | Not used by this project. |
| Yahoo Finance | HTTP 429 on the chart endpoint; quantmod could not establish a session despite backoff. A separate yfinance test obtained the complete period. | Yahoo's terms require express prior permission for automated collection. Use the fetch script only with such permission, or import a properly licensed CSV. |
| Nasdaq Data Link | Prices API returned HTTP 403 requiring a valid key | Account key required; database entitlement may also be required. Free coverage and rights for this dataset were not verified. |
