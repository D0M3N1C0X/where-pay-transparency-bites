# Security

**where-pay-transparency-bites** is a research project: a reproducible decomposition of Eurostat's published
gender pay gap for the 27 Member States, with an article, a working paper, a one-page brief and a dashboard. It uses
only public, aggregated statistics, holds no personal data and runs no service.

## Reporting a problem

Please report it privately, not as a public issue:
**[Report a vulnerability](https://github.com/D0M3N1C0X/where-pay-transparency-bites/security/advisories/new)** (the
*Security* tab). Say what you ran and what happened. It is maintained by one person: expect an answer within a week.

An error in a figure is not a security problem: open an
[issue](https://github.com/D0M3N1C0X/where-pay-transparency-bites/issues) with the country, the figure and where
you read it.

## What it is built to withstand

- **The dashboard is one static file.** Its data is written into the page when it is built; it sets no
  cookies, and in the browser it stores only the language chosen. It contacts no other site: its one request is for
  `data-status.json`, the result of the weekly check, next to it on the same site. It reads only the country codes
  after `#`, which it accepts only if they are among the 28 it knows.
- **The pipeline reads only its own files.** Every table comes from the Eurostat snapshots in `data/raw/`, each with
  its address and retrieval date. `scripts/fetch.R`, run only by hand, is the only step that replaces
  them. `scripts/check.R`, every week, downloads the same tables to a temporary folder to compare them, and changes
  nothing in the repository.
- **Dependencies are pinned** in `renv.lock`, and CI rebuilds every table and the dashboard and fails if a byte
  changes, so a changed package shows up as a changed file. The CI token is read-only; only the deploy job may
  write to Pages, and only the alert job may write issues. CodeQL scans the dashboard's JavaScript and the workflows on every change; Dependabot keeps the
  actions current.

## What it does not try to do

- It is not legal advice on Directive (EU) 2023/970 or on any national law that transposes it.
- It does not measure any employer's gap: it sets the expectation an employer's own figures are read against.
