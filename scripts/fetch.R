source("R/analysis.R")

month_end_prices <- function(quotes, ticker) {
  values <- quantmod::Ad(quotes)
  months <- format(zoo::index(values), "%Y-%m")
  keep <- !duplicated(months, fromLast = TRUE) &
    months %in% format(price_months, "%Y-%m")
  data.frame(month = months[keep], ticker = rep(ticker, sum(keep)),
             adjusted_close = as.numeric(values[keep]))
}

fetch <- function(ticker, request = quantmod::getSymbols, pause = Sys.sleep) {
  end <- seq(tail(price_months, 1), by = "month", length.out = 2)[2]
  for (attempt in 1:3) {
    if (attempt > 1) pause(2 ^ attempt)
    quotes <- tryCatch(
      request(ticker, src = "yahoo", from = price_months[1], to = end,
              periodicity = "daily", auto.assign = FALSE),
      error = identity
    )
    if (!inherits(quotes, "error")) return(month_end_prices(quotes, ticker))
  }
  stop("Yahoo Finance request failed for ", ticker, ": ", conditionMessage(quotes),
       ". See data/README.md for CSV import.", call. = FALSE)
}

if (sys.nframe() == 0L) {
  args <- commandArgs(TRUE)
  if (length(args) != 1L) stop("Usage: Rscript scripts/fetch.R data/local/adjusted.csv")
  output <- args[1]
  if (file.exists(output)) stop("Output already exists; choose a new path")
  options(timeout = 25, getSymbols.warning4.0 = FALSE)
  data <- do.call(rbind, lapply(tickers, fetch))
  invisible(monthly_returns(data))
  dir.create(dirname(output), recursive = TRUE, showWarnings = FALSE)
  write.csv(data, output, row.names = FALSE)
}
