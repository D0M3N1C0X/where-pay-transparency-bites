# Keeping the study up to date

## How a new release is noticed

Every Monday, and on every change to the repository, `scripts/check.R` downloads the nine Eurostat tables again and
compares them **cell by cell** with the snapshots the study is built on.

| What it finds | What happens |
|---|---|
| The same figures, even under a new release date or with different notes | The site says it was checked, and nothing else |
| Revised, added or withdrawn figures | An issue lists the tables, the countries and every quoted figure that moves, before and after |
| A new year, in all three pay gap tables | The same issue, with the study rebuilt on the new year |
| A new year, but one table still missing | The issue says to wait: the three tables come out on different days |
| The next Structure of Earnings Survey | An issue: it means a new edition, not a refresh |
| No answer from Eurostat | The site says the check failed and the weekly run turns red. It is never read as "nothing new" |

The date Eurostat puts on a table is not used to decide. On 26 and 27 November 2026 it re-released all three pay gap
tables: 270 notes had changed, and not one figure.

There is at most one open issue, labelled `eurostat-data`. It is edited when the findings change and closes by
itself once the study matches Eurostat again. The result is also public at
[`data-status.json`](https://d0m3n1c0x.github.io/where-pay-transparency-bites/data-status.json).

## Checking by hand

```bash
Rscript scripts/check.R        # prints the report; writes _check/, changes nothing else
```

## Updating

1. `Rscript scripts/fetch.R` refreshes all nine snapshots together, or none if a download fails.
2. `Rscript scripts/build.R` rebuilds the tables, the charts and the explorer.
3. `Rscript tests/testthat.R`. The article, the paper's body and the brief take their figures from the code. The
   tests name each sentence typed by hand that is now wrong: the README, the paper's abstract, the cover and the link
   preview. `site-assets/og.png` is a picture, so no test reads it: look at it if the cover changed.
4. Read the article again. The code updates the numbers, not the argument: a sentence such as "it narrowed in most
   countries" can stop being true without a test failing.
5. **The paper.** Version 1.0 is on Zenodo with its DOI and does not change. If any figure in the paper moves, raise
   the version in `paper/paper.qmd` and `CITATION.cff` and publish a release, which gives the new version its own DOI.
6. Say which figures moved in `CHANGELOG.md`, with the old and the new value, and change `BRIEF_EDITION` in
   `R/brief.R`.
7. The [readiness kit](https://github.com/D0M3N1C0X/pay-transparency-readiness-kit/blob/main/data/benchmark/SOURCES.md)
   holds a copy of four of these tables as its benchmark, pinned by checksum: copy the new ones there too.
