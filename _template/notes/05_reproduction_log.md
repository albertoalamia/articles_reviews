# Reproduction log — stage 2 (<FirstAuthor> et al. <Year>, P0xx)

**Status of the numbers.** <Who ran which scripts, when, in which environment; whether the
outputs of Alberto's run are identical to those the text was written from.>

**Verdict.** <What reproduces and what does not, in three or four sentences, before any detail.>

## What was run

| script | does | writes |
|---|---|---|
| `R/01_prepare_data.R` | | `data/derived/...` |
| `R/04_reproduce_authors.R` | | `output/tables/reproduction_*.csv` |

How the data were obtained or rebuilt, and their limits: `data/derived/DERIVATION_LOG.md`
(the authors' data: `data/raw/authors/RECEIVED_LOG.md`).

## The authors' analyses, one by one

| analysis | where in the paper | what it needs | status |
|---|---|---|---|
| | | | reproduced / reproduced within rounding / not reproduced / cannot be run without the data |

## Differences found

<One entry per number that does not reproduce: the printed value, the recomputed one, the file
of `output/tables/` that holds it, and what could explain the difference. Methods and numbers,
never intent.>

## What this changes

<Concerns of `notes/03_concerns.md` confirmed, weakened or added; evidence tags changed, each
with its reason; what stages 3 and 4 inherit.>
