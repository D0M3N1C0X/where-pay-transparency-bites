# Contributing

Corrections are welcome, above all from people who do this work: a wrong figure, a rule read wrongly, a step that
would not survive a real HR team. One person maintains this repository, so expect an answer within a week.

## The quickest ways to help

- **Something looks wrong:** [open an issue](https://github.com/D0M3N1C0X/where-pay-transparency-bites/issues/new/choose) with the
  page or file, what you expected and where that comes from.
- **You would do it differently:** open an issue too. A disagreement about method is worth more than a typo.
- **A security problem:** report it privately, as [SECURITY.md](SECURITY.md) explains.

## Set up

You need R 4.6, Quarto 1.10 and Node 20 or later.

```bash
git clone https://github.com/D0M3N1C0X/where-pay-transparency-bites.git
cd where-pay-transparency-bites
Rscript -e 'renv::restore()'       # the exact package versions in renv.lock
Rscript tests/testthat.R           # decomposition identities, reconciliation, quoted figures
Rscript scripts/build.R            # outputs/, figures/, dashboard/index.html
node tests/js/check_i18n.mjs       # the explorer has every text in English and Italian
node --test tests/js/check_alert.mjs  # the weekly alert opens, edits and closes its issue
quarto render                      # article, working paper and brief
```

These are the commands CI runs. If they pass and `git status` shows only the files you meant to change, CI will
pass too.

## What a change has to respect

- **The working paper is published with a DOI.** A change to its results needs a new version, so open an issue first.
- **Eurostat snapshots are dated.** Refresh them all together with `scripts/fetch.R`, never one by one: see
  [docs/updating.md](docs/updating.md).
- **Outputs are generated.** Change the code or the data, rebuild, and commit the result in the same pull request.
- **A figure quoted in prose must be the one the code gives.** When a published number moves, say so in
  [CHANGELOG.md](CHANGELOG.md).
- **No real personal data**, in files, issues or screenshots.

## Pull requests

Keep each one to a single change and say what you checked. For anything larger than a fix, open an issue first, so
you do not spend an evening on something that will not be merged.

By contributing you agree that your work is published under this repository's [licence](LICENSE).
