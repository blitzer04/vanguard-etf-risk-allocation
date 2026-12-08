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
reference = (tables / "headline.txt").read_text().splitlines()
assert rows == reference[1:6], "Headline means, SD or Sharpe disagree with CSV"
pdf = normalized(" ".join(page.extract_text() for page in PdfReader(out / "paper/report.pdf").pages))
readme = normalized((out / "README.md").read_text())
for line in reference:
    assert normalized(line) in pdf, f"Missing or mismatched in PDF: {line}"
    assert normalized(line) in readme, f"Missing or mismatched in README: {line}"
print(f"PDF/README headline cross-check: {len(reference)} lines in both; 0 mismatches.")
