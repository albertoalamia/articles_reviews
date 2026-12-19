#!/usr/bin/env python3
"""Check that the quotations of a paper in the committed files are verbatim, and give their page.

Usage (from the repo root; no network, standard library only):

    python3 tools/quote_check.py <article_dir> [--min-words 5] [--all] [--strict]

The companion of tools/quote_audit.py (protocol/copyright.md §3). The audit measures how much of
the paper is reproduced; this script answers the opposite question for each quotation: are these
the paper's words, and where are they?

Sources: those of the audit (quote_audit.source_texts): every *.txt under <article_dir>/paper/
and every *.pdf there read again in reading order, which a paper in two columns needs; local
files. pdftotext ends each page with a form feed, so the page of a passage is its position
among the form feeds: page numbers are those of the PDF file, not the journal's.

Targets: the .md and .qmd files of the article folder that git tracks (what the public
repository shows); --all adds untracked files too.

A quotation is the text between a pair of double quotation marks, straight or curly, on one
paragraph, with at least --min-words words (default 5; shorter ones are terms, not quotations).
An omission written "[...]", "[…]", "..." or "…" splits it into parts, each looked for on its
own. Comparison ignores case, punctuation, line breaks and a hyphen at a line end in the
source; words and numbers must be the same and in the same order.

Output: one line per quotation, with file and line, "p. N" when every part is found in the
sources, "NOT FOUND" otherwise, and the count of each. Not every quoted string comes from the
paper (a letter, a guideline, another article, our own wording in quotation marks): a
"NOT FOUND" line is to be read, not presumed an error. --strict exits 1 when any is not found.
"""
import argparse
import pathlib
import re
import subprocess
import sys
import unicodedata

from quote_audit import source_texts

WORD = re.compile(r"[A-Za-z0-9][A-Za-z0-9'’\-\.]*")
QUOTATION = re.compile(r"\"([^\"\n][^\"]*?)\"|“([^”]+?)”")
OMISSION = re.compile(r"\[\s*(?:\.\.\.|…)\s*\]|\.\.\.|…")


def words_of(text):
    """Lower-case words of a text, punctuation at their ends removed."""
    found = []
    for match in WORD.finditer(text):
        word = match.group(0).lower().strip(".'’-")
        if word:
            found.append(word)
    return found


def pages_of(source_text):
    """Word list of each page of a source text (pages end with a form feed)."""
    return [words_of(page) for page in source_text.split("\f")]


def position_of(part_words, page_words):
    """Is the word sequence of a part present in the word list of a page?"""
    length = len(part_words)
    first_word = part_words[0]
    for start in range(len(page_words) - length + 1):
        if page_words[start] == first_word and page_words[start:start + length] == part_words:
            return True
    return False


def page_of_part(part_words, sources):
    """Source name and page number (from 1) where a part is found, or None."""
    for source_name, pages in sources:
        for page_number, page_words in enumerate(pages, start=1):
            if position_of(part_words, page_words):
                return source_name, page_number
        # A passage that runs over a page break: look in two consecutive pages together.
        for page_number in range(1, len(pages)):
            both_pages = pages[page_number - 1] + pages[page_number]
            if position_of(part_words, both_pages):
                return source_name, page_number
    return None


def quotations_of(text):
    """Every quotation of a file: (line number, text between the marks)."""
    found = []
    paragraph_start = 0
    for paragraph in re.split(r"(\n\s*\n)", text):
        for match in QUOTATION.finditer(paragraph):
            quoted = match.group(1) or match.group(2)
            line_number = text.count("\n", 0, paragraph_start + match.start()) + 1
            found.append((line_number, quoted))
        paragraph_start += len(paragraph)
    return found


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("article")
    parser.add_argument("--min-words", type=int, default=5, help="shortest quotation checked (default 5 words)")
    parser.add_argument("--all", action="store_true", help="scan untracked files too")
    parser.add_argument("--strict", action="store_true", help="exit 1 when a quotation is not found")
    arguments = parser.parse_args()

    article = pathlib.Path(arguments.article)
    sources = [
        (pathlib.Path(name.split(" (")[0]).name + (" (reading order)" if "(reading order)" in name else ""),
         pages_of(text))
        for name, text in source_texts(article)
    ]

    if arguments.all:
        targets = [
            path for path in article.rglob("*")
            if path.suffix in (".md", ".qmd") and "paper" not in path.parts
        ]
    else:
        listed = subprocess.run(
            ["git", "ls-files", "-z", str(article)], capture_output=True, text=True, check=True
        ).stdout.split("\0")
        targets = [
            pathlib.Path(name) for name in listed
            if name.endswith((".md", ".qmd")) and "/paper/" not in name
        ]

    n_found = 0
    n_missing = 0
    for target in sorted(targets):
        text = unicodedata.normalize("NFKC", target.read_text(errors="ignore"))
        for line_number, quoted in quotations_of(text):
            if "`" in quoted or len(words_of(quoted)) < arguments.min_words:
                continue
            parts = [words_of(part) for part in OMISSION.split(quoted)]
            parts = [part for part in parts if len(part) >= 3]
            if not parts:
                continue
            places = [page_of_part(part, sources) for part in parts]
            excerpt = re.sub(r"\s+", " ", quoted).strip()
            if len(excerpt) > 80:
                excerpt = excerpt[:77] + "…"
            if all(place is not None for place in places):
                n_found += 1
                page_numbers = sorted({place[1] for place in places})
                where = "p. " + ", ".join(str(number) for number in page_numbers)
                print(f"  {where:9s} {target}:{line_number}: \"{excerpt}\"")
            else:
                n_missing += 1
                print(f"  NOT FOUND {target}:{line_number}: \"{excerpt}\"")

    print(f"\n{n_found} quotation(s) verbatim in the sources, {n_missing} not found "
          f"(of at least {arguments.min_words} words; sources: {', '.join(name for name, _ in sources)})")
    print("Page numbers are those of the PDF file. Read the NOT FOUND lines: a quotation of "
          "another source is expected there, a misquotation of the paper is not.")
    if arguments.strict and n_missing:
        sys.exit(1)


if __name__ == "__main__":
    main()
