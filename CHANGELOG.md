# Changelog

What changed and why, newest first. Figures quoted are the ones the pipeline produced at the time. The working
paper is unchanged since version 1.0 ([doi:10.5281/zenodo.23645870](https://doi.org/10.5281/zenodo.23645870)).

## 29 December 2026: the study checks itself against Eurostat

- **A weekly check**: every Monday the nine Eurostat tables are downloaded again and compared cell by cell with the
  snapshots. If figures are revised, a new year appears or the next Structure of Earnings Survey comes out, an issue
  opens with the figures the study quotes, before and after. The article and the explorer say when they were last
  checked; "Eurostat did not answer" is shown as such, never as "nothing new".
- **First result: every figure is still the published one.** Eurostat re-released the three pay gap tables on 26 and
  27 November 2026, but only 270 notes changed. The snapshots stay those of 17 September.
- **Explorer**: any two countries side by side (`#IT/PL` is a link to Italy against Poland), and a button that
  downloads the figures on the page as CSV.
- **For analysts**: [every column of every table explained](outputs/README.md), checked by a test.
- **For whoever updates it**: [docs/updating.md](docs/updating.md). `scripts/fetch.R` now writes all the snapshots or
  none, and the tests also read the figure on the cover and in the link preview.

## 21 December 2026: open to contributions

- **On a phone**: a long address made the article wider than the screen; it now wraps.
- **For contributors and first-time readers**: a status line in the README that says how far the project has been
  tested, [CONTRIBUTING.md](CONTRIBUTING.md), issue forms and a pull request template.

## December 2026: the explorer in Italian

- **The explorer speaks English and Italian**, with the same language switch as the portfolio's other tools (the
  choice is shared with them, and `?lang=it` opens it in Italian): every label, tooltip, country and NACE section,
  numbers written the Italian way. The data and every figure are unchanged.
- `tests/js/check_i18n.mjs`, run in CI, fails if a text, a country or a section lacks its translation.

## December 2026: the brief and the repository

- **One-page brief** ([`brief.pdf`](https://d0m3n1c0x.github.io/where-pay-transparency-bites/brief.pdf)): for a
  head of reward or HR director, in English. The EU gap is 14.6% inside the same sector against 12.2% published;
  Italy 3.8% published and 14.4% inside sectors; 51% of employees work for an annual reporter. It lists the eight
  countries whose published gap is below the EU level but at least 5 points wider inside sectors, and four things
  to do before June 2027. Built with Quarto and Typst from `R/brief.R`, so it carries no number typed by hand; the
  tests check every percentage on the page against the analysis, and CI fails if it runs past one page.
- **Dashboard**: a link with a malformed code after `#` (such as `#%E0`) or a name an object already has (such as
  `#constructor`) left the explorer blank. Both now open the EU view.
- **Repository**: a security policy, CodeQL on the dashboard's JavaScript and on the workflows (CodeQL has no R
  extractor; R is covered by the tests and the byte-for-byte rebuild), Dependabot for the actions, this changelog.
  The citation in the README now gives the DOI, which was minted with release 1.0.0 in October.

## 9 and 10 December 2026

- Step 1 of the pay transparency path: the shared step bar on the article and the explorer, and a link to measure
  your own gap in the readiness kit, which uses this project's national figures as its benchmark.
- README: part of one system, the block generated from the portfolio map.
- CI: installs the font headers that systemfonts and textshaping build against once the renv cache expires.

## October 2026: version 1.0.0

- Zenodo DOI for the working paper (10.5281/zenodo.23645870) and release 1.0.0.
- Accessibility: WCAG 2.2 AA fixes found by axe on the article and the dashboard.
- Editorial pass: cover, a README that leads with why it matters, the article, the charts and the dashboard in
  the portfolio identity; the dashboard in motion in the README.
- Wording: employers report their pay gap to the monitoring body, and publishing it is optional (Article 9).

## September 2026: first edition

- Eurostat snapshots of the pay gap series and the Structure of Earnings Survey 2022, retrieved 17 September 2026.
- The two-fold split of each national gap into where women and men work and how they are paid there, reconciled
  with the published gap for all 27 Member States (largest difference 0.42 points).
- Tables, charts and the single-file dashboard; the article and the working paper; sources, citation and a full
  rebuild in CI; a link preview for the published page; links to the workforce cost model and the equal-value pay
  ranges.
