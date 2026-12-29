# The tables, column by column

Every result of the study as CSV, written by `scripts/build.R` and compared byte for byte in CI. Comma separated,
UTF-8, a dot for decimals, empty where there is no figure. Codes are Eurostat's: `geo` is the country (`EL` is
Greece, `EU27_2020` the EU), `nace` the section of NACE Rev. 2.

Gaps are the difference between men's and women's mean gross hourly earnings as a percentage of men's; a negative
gap means women earn more on average. Unless a table says otherwise, they cover enterprises with 10 or more
employees, NACE sections B to S excluding O.

`flag` is Eurostat's own note on a figure: `p` provisional, `e` estimated, `b` break in the series, `d` definition
differs, `u` low reliability; they combine (`bp`, `dp`).

## The published gap

| File | One row per | Columns |
|---|---|---|
| `gap_series.csv` | country and year | `geo`, `year`, `gap` (%), `flag` |
| `gap_latest.csv` | country | `geo`, `latest_year` with a published figure, `latest_gap` (%), `gap_2010` (%) |
| `gap_by_sector_latest.csv` | country and section, latest year | `geo`, `nace`, `year`, `gap` (%), `flag` |
| `gap_by_control_latest.csv` | country and type of control, latest year | `geo`, `control` (`PUB` public, `PRV` private), `year`, `gap` (%), `flag` |
| `gap_by_age_latest.csv` | country and age group, latest year | `geo`, `age` (`Y_LT25` under 25, `Y_GE65` 65 or over), `year`, `gap` (%), `flag` |

## The split of the 2022 gap

| File | One row per | Columns |
|---|---|---|
| `decomposition_sector_2022.csv` | country; **the table behind the headline finding** | `geo`, `gap` rebuilt from the cells (%), `official` published (%), `between` and `within` (points, they add up to `gap`), `usable` (passes both checks below), `countries` in the EU mean (EU row only) |
| `decomposition_2022.csv` | kind of cell and country | `cells` (`sector`, `occupation`, `sector x occupation`), `geo`, `gap`, `official`, `difference` between the two (points), `between`, `within`, `coverage` (share of employees in the cells, the lower of the two sexes, 0 to 1), `usable` |
| `sector_contributions_2022.csv` | country and section | `geo`, `nace`, `share_M` and `share_F` (share of all men and of all women employed there, 0 to 1), `wage_M` and `wage_F` (mean gross euro per hour), `gap` in the section (%), `between` and `within` (its contribution, points) |
| `eu_aggregate_check.csv` | way of computing the EU gap | `measure`, `value` (%) |

`usable` is true when the cells cover at least 95% of each sex's employees and rebuild the published gap within 0.5
points. Rows that are not usable are kept so the test can be repeated; the article quotes none of them.

## Enterprise size

| File | One row per | Columns |
|---|---|---|
| `size_exposure_2022.csv` | country | `geo`, `complete` (every size class published), `employees` in enterprises of 10 or more, `share_250`, `share_50_249`, `share_10_49` (0 to 1) |
| `gap_by_size_2022.csv` | country and size band, the countries with complete earnings only | `geo`, `band` (`10 to 249`, `250 or more`), `gap` (%) |

## Use them

```r
gap <- read.csv("https://raw.githubusercontent.com/D0M3N1C0X/where-pay-transparency-bites/main/outputs/decomposition_sector_2022.csv")
```

CC BY 4.0: cite the study ([`CITATION.cff`](../CITATION.cff)) and Eurostat.
