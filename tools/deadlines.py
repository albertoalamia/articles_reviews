#!/usr/bin/env python3
"""Print the dates that bind, paper by paper, from registry/papers.csv.

For every paper that is not published or excluded:
  - `date_in_force` when it is filled: the latest date promised in writing (skill
    `correspondence` §2). What it binds (a reply window, information due, a publication date)
    is in the paper's STATUS under "Dates in force"; the first STATUS line that names the date
    is printed with it.
  - otherwise `first_contact` plus 21 days: the three-week window of the data request.
  - otherwise: no contact yet, no date.

A date already passed, or within `--days` days (default 14), is marked. Read-only.

Usage, from the repo root:
    python3 tools/deadlines.py                  # today from the system clock
    python3 tools/deadlines.py --today 2026-12-19 --days 14
    python3 tools/deadlines.py --strict         # exit 1 if a date has passed
"""

import argparse
import csv
import datetime
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REGISTRY = ROOT / "registry" / "papers.csv"
WINDOW_DAYS = 21


def parse_date(text, paper_id, column):
    try:
        return datetime.date.fromisoformat(text)
    except ValueError:
        sys.exit(f"registry/papers.csv: {paper_id}, {column}: '{text}' is not a date (YYYY-MM-DD)")


def status_line(paper, date):
    """First line of the article CLAUDE.md that says 'Dates in force' and names the date."""
    status_file = ROOT / paper["dir"] / "CLAUDE.md"
    if not status_file.exists():
        return ""
    for line in status_file.read_text(encoding="utf-8").splitlines():
        if "Dates in force" in line and date.isoformat() in line:
            return line.strip().lstrip("- ").replace("**", "")
    return ""


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--today", help="YYYY-MM-DD (default: the system date)")
    parser.add_argument("--days", type=int, default=14, help="mark the dates within this many days")
    parser.add_argument("--strict", action="store_true", help="exit 1 if a date has passed")
    args = parser.parse_args()
    today = datetime.date.fromisoformat(args.today) if args.today else datetime.date.today()

    with open(REGISTRY, newline="", encoding="utf-8") as handle:
        papers = list(csv.DictReader(handle))

    print(f"Dates that bind, as of {today.isoformat()} (marked: passed, or within {args.days} days)")
    passed = 0
    for paper in papers:
        label = f"{paper['id']} {paper['first_author']} {paper['year']} [{paper['status']}]"
        if paper["status"] in ("published", "excluded"):
            continue
        if paper["date_in_force"]:
            date = parse_date(paper["date_in_force"], paper["id"], "date_in_force")
            kind = "date in force"
        elif paper["first_contact"]:
            first = parse_date(paper["first_contact"], paper["id"], "first_contact")
            date = first + datetime.timedelta(days=WINDOW_DAYS)
            kind = f"first contact {first.isoformat()} + {WINDOW_DAYS} days"
        else:
            print(f"      {label}: authors not contacted, no date")
            continue
        days_left = (date - today).days
        if days_left < 0:
            mark = "PAST "
            when = f"{-days_left} days ago"
            passed += 1
        elif days_left <= args.days:
            mark = "SOON "
            when = "today" if days_left == 0 else f"in {days_left} days"
        else:
            mark = "     "
            when = f"in {days_left} days"
        print(f"{mark} {label}: {date.isoformat()} ({when}; {kind})")
        context = status_line(paper, date)
        if context:
            print(f"        STATUS: {context[:200]}")
    if args.strict and passed:
        sys.exit(1)


if __name__ == "__main__":
    main()
