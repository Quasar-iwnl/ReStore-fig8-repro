#!/usr/bin/env python3
"""Update evidence/table_stock_spotcheck.md from results/stock_spotcheck/stock_spotcheck.csv."""
from __future__ import annotations

import csv
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CSV = ROOT / "results" / "stock_spotcheck" / "stock_spotcheck.csv"
OUT = ROOT / "evidence" / "table_stock_spotcheck.md"

PAPER = {
    ("C", "LRFU"): 246.1,
    ("C", "TEMP"): 78.6,
    ("C", "RL"): 70.2,
    ("D", "LRFU"): 551.1,
    ("D", "TEMP"): 140.0,
    ("D", "RL"): 128.9,
    ("A", "LRFU"): 196.3,
    ("A", "TEMP"): 74.3,
    ("A", "RL"): 69.8,
    ("B", "LRFU"): 434.6,
    ("B", "TEMP"): 548.1,
    ("B", "RL"): 433.2,
}
LABEL = {"RL": "**ReStore**", "LRFU": "LRFU", "TEMP": "TEMP"}


def main() -> None:
    rows = list(csv.DictReader(CSV.open())) if CSV.exists() else []
    by = {(r["letter"], r["policy"]): r for r in rows if r.get("total_s")}

    lines = [
        "# Stock upstream spot-check (soft-hole closer)",
        "",
        "**Tree:** unmodified [BU-DiSC/ReStore](https://github.com/BU-DiSC/ReStore) @ `594368d`",
        "**Binary:** stock `build/restore` (no cs632 patches, no virtual clock).",
        "**Args:** same as `scripts/reproduce.sh` fig8 (`rl_args` / `temp_args`).",
        "",
        "Script: `scripts/stock_fig8_spotcheck.sh`  ",
        "Raw CSV: `results/stock_spotcheck/stock_spotcheck.csv`",
        "",
        "| Workload | Policy | Paper (s) | Stock upstream (s) | Stock / paper | Promotions T2→T1 |",
        "|---|---|---:|---:|---:|---:|",
    ]
    order = [
        ("C", "LRFU"),
        ("C", "TEMP"),
        ("C", "RL"),
        ("D", "LRFU"),
        ("D", "TEMP"),
        ("D", "RL"),
        ("A", "LRFU"),
        ("A", "TEMP"),
        ("A", "RL"),
        ("B", "LRFU"),
        ("B", "TEMP"),
        ("B", "RL"),
    ]
    for key in order:
        letter, pol = key
        if key not in PAPER:
            continue
        if key not in by and letter not in {r["letter"] for r in rows}:
            # skip letters not attempted
            if not any(r["letter"] == letter for r in rows) and letter in "AB":
                continue
        paper = PAPER[key]
        lab = LABEL[pol]
        if key in by:
            raw = float(by[key]["total_s"])
            s = raw / 1e6 if raw > 1e5 else raw  # raw logs are microseconds until rewrite
            ratio = s / paper
            prom = by[key].get("promotions_t2t1", "")
            bold_s = f"**{s:.1f}**" if pol == "RL" else f"{s:.1f}"
            bold_r = f"**{ratio:.2f}×**" if pol == "RL" else f"{ratio:.2f}×"
            lines.append(
                f"| {letter} @ 300/800 | {lab} | {paper:.1f} | {bold_s} | {bold_r} | {prom} |"
            )
        else:
            lines.append(f"| {letter} @ 300/800 | {lab} | {paper:.1f} | *pending* | | |")

    lines += [
        "",
        "Pass criterion: baselines near the paper; released ReStore still ~2–4× slower",
        "than the paper bar on C/D.",
        "",
    ]
    OUT.write_text("\n".join(lines))
    print(f"wrote {OUT} ({len(by)} completed cells)")


if __name__ == "__main__":
    main()
