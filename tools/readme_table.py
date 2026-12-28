#!/usr/bin/env python3
"""Write the Reviews table of the root README.md from registry/papers.csv.

The table sits between two marker comments in README.md and is never edited by hand:

    <!-- reviews-table:start -->
    ...
    <!-- reviews-table:end -->

Columns read from the registry: id, first_author, year, journal, short_title, track, source
(for the batch), status, date_review_published, first_contact, date_in_force.

Usage, from the repo root:
    python3 tools/readme_table.py            # rewrite the table
    python3 tools/readme_table.py --check    # exit 1 if README.md is not up to date (session-end)
"""

import argparse
import csv
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REGISTRY = ROOT / "registry" / "papers.csv"
README = ROOT / "README.md"
START = "<!-- reviews-table:start -->"
END = "<!-- reviews-table:end -->"

STATUS_WORDS = {
    "reading": "reading",
    "inventory": "inventory (stage 1)",
    "reanalysis": "re-analysis",
    "draft": "draft",
    "authors-contacted": "authors contacted",
    "published": "published",
    "excluded": "left out (not feasible)",
}


def track_cell(paper):
    """'systematic (batch B01)' or 'selected'."""
    batch = re.search(r"batch (B\d+)", paper["source"])
    if paper["track"] == "systematic" and batch:
        return f"systematic (batch {batch.group(1)})"
    return paper["track"]


def status_cell(paper):
    """The registry status in words, with the dates the registry holds."""
    status = paper["status"]
    words = STATUS_WORDS.get(status, status)
    if status == "published":
        return f"{words} {paper['date_review_published']}".strip()
    dates = []
    if paper["first_contact"]:
        dates.append(f"first contact {paper['first_contact']}")
    if paper["date_in_force"]:
        dates.append(f"date in force {paper['date_in_force']}")
    if dates:
        return f"{words} ({'; '.join(dates)})"
    return words


def table_lines(papers):
    lines = [
        "| id | paper | track | status |",
        "|----|-------|-------|--------|",
    ]
    for paper in papers:
        title = f"{paper['first_author']} et al. {paper['year']}, {paper['journal']}"
        if paper["short_title"]:
            title = f"{title} — {paper['short_title']}"
        cells = [paper["id"], title, track_cell(paper), status_cell(paper)]
        lines.append("| " + " | ".join(cell.replace("|", "\\|") for cell in cells) + " |")
    return lines


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--check", action="store_true", help="do not write; exit 1 if README.md differs")
    args = parser.parse_args()

    with open(REGISTRY, newline="", encoding="utf-8") as handle:
        papers = list(csv.DictReader(handle))

    readme = README.read_text(encoding="utf-8")
    if START not in readme or END not in readme:
        sys.exit(f"README.md: markers not found ({START} ... {END})")
    before, rest = readme.split(START, 1)
    _, after = rest.split(END, 1)
    updated = before + START + "\n" + "\n".join(table_lines(papers)) + "\n" + END + after

    if updated == readme:
        print(f"README.md: Reviews table up to date ({len(papers)} papers)")
        return
    if args.check:
        print("README.md: Reviews table differs from registry/papers.csv; run python3 tools/readme_table.py")
        sys.exit(1)
    README.write_text(updated, encoding="utf-8")
    print(f"README.md: Reviews table rewritten ({len(papers)} papers)")


if __name__ == "__main__":
    main()
