source("R/analysis.R")

args <- commandArgs(TRUE)
synthetic <- identical(args[1], "--synthetic")
expected_args <- if (synthetic) 2L else 3L
if (length(args) != expected_args) {
  stop("Usage: Rscript scripts/build.R <prices.csv> <TB3MS.csv> <output> or --synthetic <output>")
}
out <- normalizePath(tail(args, 1), mustWork = FALSE)
if (file.exists(out)) stop("Choose a new output directory")
if (synthetic) {
  source("tests/test-analysis.R")
  prices <- fixture_prices()
  rates <- fixture_rates()
} else {
  prices <- read.csv(args[1], colClasses = c(month = "character", ticker = "character"))
  rates <- read.csv(args[2], na.strings = c("", "NA", "."))
}
returns <- monthly_returns(prices)
rf <- monthly_bill_proxy(rates, rownames(returns))
res <- analyze(returns, rf)
source("scripts/verify.R")
verify(res, prices, rates, rf)

figdir <- file.path(out, "docs", "figures")
paperdir <- file.path(out, "paper")
tables <- file.path(out, "results")
for (d in c(figdir, paperdir, tables)) dir.create(d, recursive = TRUE, showWarnings = FALSE)

for (name in c("stats", "correlation", "weights", "risk", "trailing")) {
  write.csv(res[[name]], file.path(tables, paste0(name, ".csv")),
            row.names = name %in% c("weights", "correlation"))
}
write.csv(data.frame(n = nrow(returns), first_month = rownames(returns)[1],
                     last_month = tail(rownames(returns), 1),
                     mean_monthly_rf = mean(rf),
                     gross_shorts = res$gross[1], gross_long = res$gross[2],
                     sd_shorts = res$portfolio_sd[1], sd_long = res$portfolio_sd[2]),
          file.path(tables, "summary.csv"), row.names = FALSE)

library(ggplot2)
theme_set(theme_minimal(base_size = 13) +
            theme(plot.title = element_text(face = "bold", color = "#182b42"),
                  panel.grid.minor = element_blank(), panel.grid.major = element_line(color = "#e2e9ef"),
                  plot.caption = element_text(hjust = 0, color = "#4b5d72"),
                  plot.background = element_rect(fill = "white", color = NA)))
caption <- if (synthetic) {
  "Synthetic demonstration; not ETF market results."
} else {
  Sys.getenv("DATA_SOURCE_LABEL", unset = "Source: user-supplied monthly adjusted prices.")
}
save_plot <- function(plot, name) {
  ggsave(file.path(figdir, paste0(name, ".png")), plot + labs(caption = caption),
         width = 9, height = 4.6, dpi = 240, bg = "white")
}
save_plot(ggplot(res$stats, aes(sd * 100, mean * 100, label = ticker)) +
            geom_point(color = "#007c74", size = 3) +
            geom_text(nudge_y = .07, check_overlap = TRUE) +
            scale_y_continuous(expand = expansion(mult = c(.08, .2))) +
            labs(title = "Average return versus volatility", x = "Monthly SD (%)",
                 y = "Average monthly return (%)"), "risk-return")
heat <- as.data.frame(as.table(res$correlation))
save_plot(ggplot(heat, aes(Var1, Var2, fill = Freq)) + geom_tile(color = "white") +
            geom_label(aes(label = sprintf("%.2f", Freq)), fill = "white", size = 3, label.size = 0) +
            scale_fill_gradient2(low = "#ad4c2d", mid = "white", high = "#007c74", limits = c(-1, 1)) +
            coord_equal() + labs(title = "Monthly return correlations", x = NULL, y = NULL,
                                 fill = "Pearson r"), "correlation")
allocation <- as.data.frame(as.table(res$weights))
allocation$Var2 <- factor(allocation$Var2, labels = c("Shorts allowed", "Long-only"))
save_plot(ggplot(allocation, aes(Var1, 100 * Freq, fill = Var2)) +
            geom_hline(yintercept = 0, color = "#4b5d72") +
            geom_col(position = "dodge") +
            scale_fill_manual(values = c("#007c74", "#ad4c2d")) +
            labs(title = "Allocation at the same monthly return target", x = NULL,
                 y = "Portfolio weight (%)", fill = NULL), "allocation")

fmt <- function(x) formatC(x, digits = 2, format = "f")
plain <- vapply(seq_along(tickers), function(i) {
  a <- res$stats[i, ]
  paste0(a$ticker, ": mean ", fmt(100 * a$mean), "%; SD ", fmt(100 * a$sd),
         "%; annual Sharpe ", fmt(a$annual_sharpe), ".")
}, "")
plain <- c(paste0(nrow(res$returns), " monthly returns: ",
                  rownames(res$returns)[1], " through ", tail(rownames(res$returns), 1), "."),
           paste0("Mean monthly Treasury bill proxy: ", formatC(100 * mean(rf), digits = 3,
                                                               format = "f"), "%."),
           plain,
           paste0("Gross exposure: ", fmt(100 * res$gross[1]), "% shorts allowed; ",
                  fmt(100 * res$gross[2]), "% long only."),
           paste0("Monthly portfolio SD: ", fmt(100 * res$portfolio_sd[1]),
                  "% shorts allowed; ", fmt(100 * res$portfolio_sd[2]), "% long only."))
writeLines(plain, file.path(tables, "headline.txt"))
figs <- c("risk-return", "correlation", "allocation")
labels <- c("Monthly sample means and standard deviations.",
            "Pairwise Pearson correlations on a common monthly sample.",
            "Shorts-allowed and long-only weights under the same equality target.")
images <- paste0("![", labels, "](docs/figures/", figs, ".png)")
intro <- readLines("README.md")
start <- match("## Results at a glance", intro, nomatch = length(intro) + 1L)
intro <- intro[seq_len(start - 1L)]
while (length(intro) && !nzchar(tail(intro, 1))) intro <- head(intro, -1L)
readme <- c(intro, "", "## Results at a glance", "",
            if (synthetic) c("**Synthetic demonstration. These are not historical ETF results.**", ""),
            paste0("- ", plain), "", head(as.vector(rbind(images, "", labels, "")), -1L))
writeLines(readme, file.path(out, "README.md"))

body <- c("---", "title: Vanguard ETF Risk and Allocation", "author: Alex Lin", "---", "",
          sub("^---$", "", readLines("paper/report.md")), "", "# Results", "",
          if (synthetic) "**Synthetic demonstration. These are not historical ETF results.**", "",
          paste("Price source:", caption), "",
          as.vector(rbind(plain, "")), "",
          as.vector(rbind(paste0(images, "{ width=80% }"), "", labels, "")),
          "# Conclusion", "",
          "These estimates describe the supplied sample, not future investment performance.",
          "Shorts-allowed allocations can borrow gross exposure; the long-only comparison makes that trade-off explicit.",
          "The accompanying aggregate tables provide interval estimates, model-based VaR, risk contributions and rolling diagnostics.")
writeLines(body, file.path(paperdir, "rendered.md"))
setwd(out)
status <- system2("pandoc", c("paper/rendered.md", "--from=markdown-implicit_figures",
                             "--pdf-engine=pdflatex",
                             "-V", "geometry:margin=1in", "-V", "fontfamily=mathptmx",
                             "-o", "paper/report.pdf"))
if (status != 0L) stop("Report build failed")
