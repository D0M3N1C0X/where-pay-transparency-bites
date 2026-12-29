<a href="https://d0m3n1c0x.github.io/where-pay-transparency-bites/"><img src="site-assets/cover.svg" alt="Pay gaps are wider than they look. In 22 of 27 countries the gap inside sectors is wider than the headline." width="100%"></a>

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.23645870.svg)](https://doi.org/10.5281/zenodo.23645870)

<p align="center">
  <a href="https://d0m3n1c0x.github.io/where-pay-transparency-bites/"><b>Read the article</b></a> ·
  <a href="https://d0m3n1c0x.github.io/where-pay-transparency-bites/dashboard/">Explore every country</a> ·
  <a href="https://d0m3n1c0x.github.io/where-pay-transparency-bites/paper.pdf">Working paper (PDF)</a> ·
  <a href="https://d0m3n1c0x.github.io/where-pay-transparency-bites/brief.pdf">One-page brief (PDF)</a>
</p>

<p align="center">
  <a href="https://github.com/D0M3N1C0X/where-pay-transparency-bites/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/D0M3N1C0X/where-pay-transparency-bites/actions/workflows/ci.yml/badge.svg"></a>
  <a href="docs/updating.md"><img alt="Eurostat data: compared every week with what Eurostat publishes" src="https://img.shields.io/endpoint?url=https%3A%2F%2Fd0m3n1c0x.github.io%2Fwhere-pay-transparency-bites%2Fbadge.json"></a>
  <img alt="R 4.6" src="https://img.shields.io/badge/R-4.6-0071e3">
  <img alt="Quarto 1.10" src="https://img.shields.io/badge/Quarto-1.10-5e5ce6">
  <img alt="Licence: MIT and CC BY 4.0" src="https://img.shields.io/badge/licence-MIT%20%2F%20CC%20BY%204.0-6e6e73">
</p>

<p align="center"><sub><b>Step 1 of 4</b> in <a href="https://d0m3n1c0x.github.io/pay-transparency-readiness-kit/path/">pay transparency, from the data to the report</a>: <b>what to expect</b> → <a href="https://d0m3n1c0x.github.io/pay-transparency-readiness-kit/tool/">measure your gap</a> (it sets an employer's figure against this project's) → <a href="https://d0m3n1c0x.github.io/equal-value-pay-ranges/tool/">set fair ranges</a> → <a href="https://d0m3n1c0x.github.io/pay-transparency-readiness-kit/path/#report">report and explain</a>.</sub></p>

<!-- portfolio-status:start · generated from d0m3n1c0x.github.io/map/portfolio.json by tools/map.py; edit there, not here -->
> **Status: public-data study.** Real Eurostat data; the sector cells rebuild the published gap within 0.5 points in all 27 countries. The method has had no outside review. Last checked: 21 December 2026.
<!-- portfolio-status:end -->

## Why this matters

From June 2027, every EU employer with 250 or more workers must report its gender pay gap every year (employers with
150 to 249 every three years), and any category of workers with a gap of 5% or more has to be justified or fixed. The
benchmark everyone reaches for is the national gap Eurostat publishes. **This project shows why that benchmark
flatters**: split across sectors, the 2022 gap is wider inside sectors than in the headline in 22 of the 27 Member
States, most of all where the headline is small, and it is wider still in the large employers that report every year.
For an HR or reward team, it means the first report will look worse than the national number suggests.

## What it finds

| | |
|---|---|
| **The published EU gap was 12.2% in 2022; inside the same sector it was 14.6%.** Women are over-represented in sectors that pay above average, such as education and health, which lowers the national figure. Where few women work, those who do also tend to be the better paid (Olivetti and Petrongolo, 2008, cited in the [working paper](https://d0m3n1c0x.github.io/where-pay-transparency-bites/paper.pdf)); the split cannot tell the two apart, and both mean the national figure understates what employers will find. | **The lowest headlines hide the most.** Italy publishes 3.8% and has 14.4% within sectors; Poland 7.8% against 14.5%; Romania 1.5% against 8.7%. |
| **Half of the workforce is in the first wave.** 51% of employees in enterprises with 10+ staff work for one with 250 or more, which report every year from 7 June 2027. | **The gap is wider where reporting is annual.** In all 6 countries with complete earnings by enterprise size, the gap is larger in enterprises of 250+: 14.0% against 0.8% in Poland. |

<img alt="The published gap understates the gap inside sectors" src="figures/01_hidden_gap.svg" width="100%">

## Every country, one click away

The explorer is one HTML file: pick a country and see its gap over time, its sector by sector decomposition, its
exposure to annual reporting, and its public and private, and age, breakdowns. Set it against any other country, share
the comparison as a link ([Italy against Poland](https://d0m3n1c0x.github.io/where-pay-transparency-bites/dashboard/#IT/PL)),
or download the figures behind it.

<p align="center"><a href="https://d0m3n1c0x.github.io/where-pay-transparency-bites/dashboard/"><img alt="The Eurostat explorer: the EU, then Italy and Poland, with the published gap against the gap inside sectors." src="site-assets/tool.webp" width="100%"></a></p>

<img alt="Where pay transparency bites" src="figures/02_where_it_bites.svg" width="100%">

## It knows when it is out of date

Eurostat revises these tables and adds a year to them, so a study like this one quietly goes stale. Every Monday this
one downloads its nine tables again, compares them cell by cell with the figures it was built on, and rebuilds itself
on the new ones if anything moved. The result is on the site and in the badge above; when an update is due, an issue
opens with **every quoted figure that changes, before and after**.

It looks at the figures, not at the release date: in November 2026 Eurostat re-released three of the tables and only
the notes had changed. [How the check works, and how to update the study](docs/updating.md).

## What you get

| Output | For | What is in it |
|---|---|---|
| [Article](https://d0m3n1c0x.github.io/where-pay-transparency-bites/) | HR, reward and legal teams | The findings in eight sections, answer first, with what employers should do before June 2027. |
| [Dashboard](https://d0m3n1c0x.github.io/where-pay-transparency-bites/dashboard/) | anyone | One HTML file, in English and Italian: pick a country and see its gap over time, its sector by sector decomposition, its exposure to annual reporting, and its public/private and age breakdowns. |
| [One-page brief](https://d0m3n1c0x.github.io/where-pay-transparency-bites/brief.pdf) | heads of reward and HR | One A4 page: what the first report will show against the national figure, the eight countries where the headline hides most, and what to do before June 2027. |
| [Working paper](https://d0m3n1c0x.github.io/where-pay-transparency-bites/paper.pdf) | researchers and reviewers | Data, method, results, robustness checks, limitations and a full country table. |
| [`outputs/`](outputs/) | analysts | Every result as a tidy CSV, with [every column explained](outputs/README.md). |
| [`docs/sources.md`](docs/sources.md) | reviewers | The source and status of every statement that does not come from the code. |

## The judgement calls

- **Scope as published.** Enterprises with 10+ employees, NACE sections B to S excluding O, mean
  gross hourly earnings: the definition behind Eurostat's gap.
- **A split that adds up.** The 2022 gap is divided over 17 sectors into "where women and men
  work" and "how they are paid there", with averaged weights, so the two parts sum exactly to the
  gap and do not depend on whose pay is the yardstick. The one-sided Oaxaca-Blinder splits are
  reported as robustness checks.
- **Nothing is used unless it reconciles.** A country enters only if its cells cover 95% of each
  sex's employees and rebuild the published gap within 0.5 points. Sector cells pass for all 27
  countries (largest difference 0.42 points); finer cells, where Eurostat suppresses data, only for
  some.
- **EU figures the way Eurostat makes them.** The EU gap is the employee-weighted mean of national
  gaps (12.2%); pooling EU earnings would give 13.2%.
- **No number typed by hand.** The article, the paper and the brief take every figure from the code;
  the test suite checks the paper's abstract, this README's headline claims and every percentage in the
  brief against it.

<details>
<summary><b>For engineers: how it works, how to run it, what is inside</b></summary>

```mermaid
flowchart LR
    A[Eurostat API] -->|scripts/fetch.R| B[data/raw/*.json<br/>dated snapshots]
    B --> C[R/prepare.R<br/>cells in the published scope]
    C --> D[R/decompose.R<br/>symmetric two-fold split]
    D --> E{reconciles with the<br/>published gap?}
    E -->|27 of 27 countries| F[R/analysis.R]
    F --> G[outputs/*.csv]
    F --> H[figures + dashboard]
    F --> I[article + paper<br/>Quarto]
    A -->|every Monday, scripts/check.R| J{same figures as<br/>the snapshots?}
    B --> J
    J -->|yes| K[status on the site]
    J -->|no| L[issue: the figures that move]
```

Requires R 4.6 and Quarto 1.10.

```r
renv::restore()                 # the exact package versions in renv.lock
```

```bash
Rscript tests/testthat.R        # decomposition identities and reconciliation
Rscript scripts/build.R         # outputs/, figures/, dashboard/index.html
quarto render                   # article, working paper and one-page brief into _site/
Rscript scripts/check.R         # optional: has Eurostat published anything new? Changes nothing
Rscript scripts/fetch.R         # optional: refresh the Eurostat snapshots
```

On macOS 13, Quarto's bundled Sass compiler does not start; point `QUARTO_DART_SASS` at the npm
`sass` package in a git-ignored `_environment.local`.

```
├── data/raw/            Eurostat snapshots, with address and retrieval date
├── R/
│   ├── eurostat.R       API access and JSON-stat parsing
│   ├── prepare.R        cells, totals and size classes in the published scope
│   ├── decompose.R      the two-fold decomposition and the EU aggregate
│   ├── analysis.R       run_analysis(): every result in one place
│   ├── numbers.R        the figures quoted in the text
│   ├── freshness.R      the study against what Eurostat publishes today
│   ├── figures.R        every chart
│   ├── brief.R          the one-page brief: its figures and its Typst page
│   └── theme.R          the portfolio's palette and chart style
├── scripts/             fetch.R, build.R, check.R; alert.mjs opens and closes the issue
├── article/             the article (Quarto, HTML)
├── paper/               the working paper (Quarto, Typst PDF) and its bibliography
├── brief/               the one-page brief (Quarto, Typst PDF) and its font (Inter, OFL)
├── dashboard/           template.html and the built single-file dashboard
├── outputs/             results as CSV
├── figures/             README charts (SVG)
├── docs/                sources.md, the verification register; updating.md, how the study stays current
└── tests/testthat/      unit, reconciliation and text tests
```

</details>

## Cite

Perroni, D. (2026). *Where pay transparency bites: sectoral composition, enterprise size and the EU gender pay gap
before Directive (EU) 2023/970*. Working paper, Zenodo. [doi:10.5281/zenodo.23645870](https://doi.org/10.5281/zenodo.23645870)

See [`CITATION.cff`](CITATION.cff). What changed and when: [`CHANGELOG.md`](CHANGELOG.md). Security:
[`SECURITY.md`](SECURITY.md).

<!-- portfolio-map:start · generated from d0m3n1c0x.github.io/map/portfolio.json by tools/map.py; edit there, not here -->
## Part of one system

<a href="https://d0m3n1c0x.github.io/map/#map-where-pay-transparency-bites"><picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://d0m3n1c0x.github.io/map/img/where-pay-transparency-bites-dark.svg">
  <img alt="Map of the portfolio with where-pay-transparency-bites highlighted: takes from nothing, it is a starting point; gives to pay-transparency-readiness-kit." src="https://d0m3n1c0x.github.io/map/img/where-pay-transparency-bites-light.svg" width="100%">
</picture></a>

**On its own:** A reproducible decomposition of Eurostat data for all 27 Member States, in R and Quarto, with an article, a working paper and a dashboard.
**In the system:** It sets the expectation the employer is measured against: its national figures become the benchmark in the pay transparency kit.

| | |
|---|---|
| **Takes from** | nothing: it is a starting point |
| **Gives to** | [pay-transparency-readiness-kit](https://github.com/D0M3N1C0X/pay-transparency-readiness-kit) (national benchmarks) |

[See the whole map →](https://d0m3n1c0x.github.io/map/) · every arrow checked against the code
<!-- portfolio-map:end -->

## About

Built by **Domenico Perroni**: HR advisory for the Italian market, people analytics and reward, based in Kraków.
[GitHub profile](https://github.com/D0M3N1C0X) · [LinkedIn](https://www.linkedin.com/in/domenico-perroni) · [ORCID](https://orcid.org/0009-0001-8806-5188)

Code under the MIT licence; article, paper, figures and tables under CC BY 4.0
([LICENSE-CONTENT.md](LICENSE-CONTENT.md)). Data: Eurostat.
