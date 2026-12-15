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

- **The dashboard is one static file.** Its data is written into the page when it is built; it makes no network
  requests, sets no cookies, stores nothing in the browser and reads only the country code after `#`, which it
  accepts only if it is one of the 28 it knows.
- **The pipeline reads only its own files.** Every table comes from the Eurostat snapshots in `data/raw/`, each with
  its address and retrieval date. `scripts/fetch.R` is the only step that goes online, and it runs only by hand.
- **Dependencies are pinned** in `renv.lock`, and CI rebuilds every table and the dashboard and fails if a byte
  changes, so a changed package shows up as a changed file. The CI token is read-only; only the deploy job may
  write to Pages. CodeQL scans the dashboard's JavaScript and the workflows on every change; Dependabot keeps the
  actions current.

## What it does not try to do

- It is not legal advice on Directive (EU) 2023/970 or on any national law that transposes it.
- It does not measure any employer's gap: it sets the expectation an employer's own figures are read against.
