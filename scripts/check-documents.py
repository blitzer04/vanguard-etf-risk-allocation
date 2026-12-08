"""Compare rendered headline numbers against the independently checked aggregates."""

import csv
import re
import sys
from pathlib import Path

from pypdf import PdfReader


def normalized(text):
    return re.sub(r"\s+", "", text.replace("−", "-").replace("–", "-"))


out = Path(sys.argv[1])
tables = out / "results"
with (tables / "stats.csv").open(newline="") as f:
    stats = list(csv.DictReader(f))
rows = [
    f'{r["ticker"]}: mean {float(r["mean"]) * 100:.2f}%; '
    f'SD {float(r["sd"]) * 100:.2f}%; annual Sharpe {float(r["annual_sharpe"]):.2f}.'
    for r in stats
]
with (tables / "summary.csv").open(newline="") as f:
    s, = csv.DictReader(f)
reference = [
    f'{s["n"]} monthly returns: {s["first_month"]} through {s["last_month"]}.',
    f'Mean monthly Treasury bill proxy: {float(s["mean_monthly_rf"]) * 100:.3f}%.',
    *rows,
    f'Gross exposure: {float(s["gross_shorts"]) * 100:.2f}% shorts allowed; '
    f'{float(s["gross_long"]) * 100:.2f}% long only.',
    f'Monthly portfolio SD: {float(s["sd_shorts"]) * 100:.2f}% shorts allowed; '
    f'{float(s["sd_long"]) * 100:.2f}% long only.',
]
assert reference == (tables / "headline.txt").read_text().splitlines()
pdf = normalized(" ".join(page.extract_text() for page in PdfReader(out / "paper/report.pdf").pages))
readme = normalized((out / "README.md").read_text())
for line in reference:
    assert normalized(line) in pdf, f"Missing or mismatched in PDF: {line}"
    assert normalized(line) in readme, f"Missing or mismatched in README: {line}"
print(f"PDF/README headline cross-check: {len(reference)} lines in both; 0 mismatches.")
