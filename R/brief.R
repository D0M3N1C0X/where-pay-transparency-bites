# The one-page brief (brief/brief.qmd): its figures and its Typst source, built here so the tests can read the page
# without rendering it. Like the article and the paper, it carries no number typed by hand; the Directive's dates and
# thresholds are the only figures written as text.
# Typst escapes (\u{00B7}) stand in for non-ASCII characters, so the page is the same whatever the R locale.

BRIEF_EDITION <- "December 2026"
DOI <- "10.5281/zenodo.23645870"
SITE <- "https://d0m3n1c0x.github.io/where-pay-transparency-bites/"

brief_facts <- function(a) {
  eu <- a$headline_decomposition |> dplyr::filter(geo == "EU27_2020")
  rows <- a$headline_decomposition |>
    dplyr::filter(geo %in% EU27) |>
    dplyr::left_join(a$exposure |> dplyr::select(geo, share_250), by = "geo") |>
    dplyr::mutate(hidden = within - gap) |>
    # the rule behind facts()$low_but_hidden: a published gap below the EU's that widens by 5 points or more
    dplyr::filter(gap < eu$gap, hidden >= 5) |>
    dplyr::arrange(dplyr::desc(hidden)) |>
    dplyr::mutate(name = unname(a$names[geo])) |>
    dplyr::select(geo, name, official, within, hidden, share_250)
  eu_row <- tibble::tibble(
    geo = "EU27_2020", name = "EU-27", official = eu$gap, within = eu$within, hidden = eu$within - eu$gap,
    share_250 = a$exposure$share_250[a$exposure$geo == "EU27_2020"]
  )
  list(rows = rows, eu = eu_row, sectors = length(SECTIONS))
}

# A true minus sign for negative figures, as a Typst escape.
pct <- function(x) sub("^-", "\\\\u{2212}", x)

# Typst markup treats these characters as syntax.
typst_escape <- function(x) gsub("([#*_$@<>`\\\\\\[\\]])", "\\\\\\1", x)

brief_bar_rows <- function(b) {
  all <- dplyr::bind_rows(b$rows, b$eu)
  scale <- ceiling(max(all$within) / 5) * 5
  row <- function(r, eu = FALSE) {
    w_pub <- max(r$official, 0) / scale
    w_in <- max(r$within, 0) / scale
    weight <- if (eu) "\"semibold\"" else "\"regular\""
    sprintf(paste0(
      "  text(weight: %s)[%s], ",
      "bars(%.4f, %.4f), ",
      "num(\"%s\"), num(\"%s\", strong: true), num(\"+%s\"), num(\"%s\"),"
    ),
    weight, typst_escape(r$name), w_pub, w_in,
    pct(fmt_pct(r$official)), pct(fmt_pct(r$within)), formatC(r$hidden, format = "f", digits = 1), fmt_share(r$share_250))
  }
  body <- vapply(seq_len(nrow(b$rows)), \(i) row(b$rows[i, ]), "")
  c(body, "  table.hline(stroke: 0.5pt + rule),", row(b$eu, eu = TRUE))
}

brief_typst <- function(f, b) {
  e <- typst_escape
  n_rows <- nrow(b$rows)
  lines <- c(
    '```{=typst}',
    '#let ink = rgb("#1d1d1f")',
    '#let ink2 = rgb("#424245")',
    '#let muted = rgb("#6e6e73")',
    '#let rule = rgb("#d2d2d7")',
    '#let wash = rgb("#f5f5f7")',
    '#let blue = rgb("#0071e3")',
    '#let grey = rgb("#aeaeb2")',
    '#set text(font: "Inter", size: 9pt, fill: ink2, number-type: "lining")',
    '#set par(leading: 0.55em, spacing: 0.8em, justify: false)',
    '#show link: set text(fill: blue)',
    '#let kicker(body) = text(size: 7pt, weight: "semibold", fill: muted, tracking: 0.06em, upper(body))',
    '#let hd(body) = block(above: 1.1em, below: 0.5em, text(size: 10.5pt, weight: "bold", fill: ink, body))',
    '#let num(body, strong: false) = align(right, text(number-width: "tabular", weight: if strong { "semibold" } else { "regular" }, fill: if strong { ink } else { ink2 }, body))',
    '#let bars(p, w) = box(width: 100%, height: 0.95em, {',
    '  place(dy: 0.08em, box(width: 100% * w, height: 0.34em, fill: blue, radius: 1pt))',
    '  place(dy: 0.52em, box(width: 100% * p, height: 0.34em, fill: grey, radius: 1pt))',
    '})',
    '#let stat(big, body) = box(width: 100%, inset: (x: 9pt, y: 8pt), fill: wash, radius: 5pt, {',
    '  text(size: 19pt, weight: "bold", fill: ink, number-width: "tabular", big)',
    '  v(-3pt)',
    '  text(size: 8pt, fill: ink2, body)',
    '})',
    '',
    sprintf('#grid(columns: (1fr, auto), kicker[One-page brief \\u{00B7} for heads of reward and HR \\u{00B7} %s], text(size: 7pt, fill: muted)[Where pay transparency bites])', BRIEF_EDITION),
    '#v(5pt)',
    '#text(size: 19pt, weight: "bold", fill: ink, tracking: -0.01em)[Your first pay gap report will look worse than the national figure]',
    '#v(1pt)',
    '#block(width: 96%, text(size: 10pt, fill: ink2)[',
    paste0(
      'From 7 June 2027, employers in the EU with 250 or more workers report their gender pay gap every year ',
      '(150 to 249, every three years), and any gap of 5% or more in a category of workers must be justified, ',
      'fixed or jointly assessed. The benchmark at hand is the national gap Eurostat publishes. It averages over ',
      'where women and men work; the Directive does not. *Inside the same sector the gap is wider in ',
      f$within_above, ' of the ', f$countries, ' Member States.*'
    ),
    '])',
    '#v(4pt)',
    '#grid(columns: (1fr, 1fr, 1fr), column-gutter: 7pt,',
    sprintf('  stat[%s][the EU gap inside the same sector in 2022, against %s published],', f$eu_within, f$eu_2022),
    sprintf('  stat[%s #text(size: 12pt, fill: muted)[to] %s][%s: the gap published, and the gap between women and men in the same sector],',
            pct(f$it$gap), pct(f$it$within), e(f$it$name)),
    sprintf('  stat[%s][of employees in enterprises of 10 or more work for one of 250 or more: the annual reporters],', f$eu_250),
    ')',
    '#v(8pt)',
    '#grid(columns: (1.4fr, 1fr), column-gutter: 18pt,',
    '[',
    '#hd[Where the surprise is largest]',
    sprintf(paste0(
      '#text(size: 8pt, fill: muted)[Countries whose published gap is below the EU level but at least 5 points ',
      'wider inside sectors, 2022. Bars: #box(width: 7pt, height: 5pt, fill: blue, radius: 1pt) inside the same ',
      'sector, #box(width: 7pt, height: 5pt, fill: grey, radius: 1pt) published. Hidden: the difference, in points.]'
    )),
    '#v(2pt)',
    '#set text(size: 8.2pt)',
    '#table(columns: (auto, 1fr, auto, auto, auto, auto), stroke: none, inset: (x: 3pt, y: 2.6pt), align: horizon,',
    '  table.header(text(fill: muted, size: 7pt)[Country], [], num(text(fill: muted, size: 7pt)[Published]), num(text(fill: muted, size: 7pt)[Inside]), num(text(fill: muted, size: 7pt)[Hidden]), num(text(fill: muted, size: 7pt)[In 250+])),',
    '  table.hline(stroke: 0.5pt + rule),',
    brief_bar_rows(b),
    ')',
    '#set text(size: 9pt)',
    '#v(2pt)',
    paste0(
      '#text(size: 8pt, fill: ink2)[*Also watch:* ', e(f$quadrant), ' combine a gap inside sectors above the EU ',
      'level with an above-average share of employees in annual reporters. In ', e(f$high_within_small),
      ' the gap inside sectors is also above the EU level, with more workers in mid-sized firms.]'
    ),
    '#hd[Wider where reporting is annual]',
    paste0(
      'In all ', f$size_countries, ' countries with complete earnings by enterprise size, the gap is wider in ',
      'enterprises of 250 or more: ', f$pl_large, ' against ', f$pl_small, ' in Poland, ', f$de_large,
      ' against ', f$de_small, ' in Germany. Those employers report first, and every year.'
    ),
   '],',
    '[',
    '#hd[Why the headline flatters]',
    paste0(
      'Women are over-represented in sectors that pay above average, such as education and health. In ',
      e(f$it$name), ', ', f$it_education, ' of women employees work in education against ', f$it_education_m,
      ' of men, and ', f$it_health, ' in health against ', f$it_health_m, '. The national figure mixes those ',
      'sectors with the rest and comes out lower: ', f$it$gap, ' published, ', f$it$within,
      ' between women and men in the same sector. An employer\'s report compares women and men in one ',
      'organisation and, for the joint pay assessment, in one category of workers. That is the inside view.'
    ),
    '#hd[What this does not tell you]',
    paste0(
      'It measures no employer. It is built from public tables, not microdata, and splits the gap over ',
      b$sectors, ' sectors. Where Eurostat publishes finer cells, by occupation, the gap inside them is still ',
      f$finer_min, ' to ', f$finer_max, '. The gap is unadjusted: mean gross hourly earnings, enterprises of 10 ',
      'or more, the scope Eurostat publishes.'
    ),
   '],',
    ')',
    '#v(8pt)',
    '#block(width: 100%, inset: (x: 10pt, y: 9pt), fill: wash, radius: 5pt, [',
    '#hd[Before June 2027]',
    '#set enum(numbering: n => text(weight: "bold", fill: blue, str(n)), indent: 0pt, body-indent: 6pt, spacing: 0.7em)',
    '#grid(columns: (1fr, 1fr), column-gutter: 16pt,',
    '[',
    '+ *Stop benchmarking against the national gap.* Read your figures against the gap inside your sector, and expect them to be wider.',
    '+ *Measure inside your own categories of workers,* with a gender-neutral job evaluation, and look at progression, bonuses and allowances as well as base pay.',
    '],',
    '[',
    '#set enum(start: 3)',
    '+ *Run a dry run on 2026 payroll.* A gap of 5% or more in a category needs an objective, gender-neutral reason or a fix within six months.',
    paste0(
      '+ *Be most careful where the headline looks reassuring:* ', e(f$low_but_hidden),
      ' publish gaps below the EU level that widen by 5 points or more inside sectors.'
    ),
    ']',
    ')',
    '])',
    '#v(1fr)',
    '#line(length: 100%, stroke: 0.5pt + rule)',
    '#v(1pt)',
    '#set text(size: 7pt, fill: muted)',
    paste0(
      '*Method.* Each national gap for 2022 is split over ', b$sectors, ' sectors into where women and men ',
      'work and how they are paid there, with averaged weights, so the two parts sum to the gap. Sector cells ',
      'rebuild every published gap within ', f$max_diff, ' points. *Data:* Eurostat, Structure of Earnings ',
      'Survey 2022 and the gender pay gap series, retrieved ', f$retrieved, '. Every figure on this page is ',
      'generated by the code, and the tests check it.'
    ),
    '#v(1pt)',
    sprintf(paste0(
      '*Next:* measure your own gap against these figures in the ',
      '#link("https://d0m3n1c0x.github.io/pay-transparency-readiness-kit/tool/")[Pay Transparency Readiness Kit]. ',
      '#link("%s")[Article] \\u{00B7} #link("%sdashboard/")[every country] \\u{00B7} ',
      '#link("https://doi.org/%s")[working paper, doi:%s] \\u{00B7} ',
      '#link("https://github.com/D0M3N1C0X/where-pay-transparency-bites")[code]. ',
      'Domenico Perroni \\u{00B7} CC BY 4.0'
    ), SITE, SITE, DOI, DOI),
    '```'
  )
  paste(lines, collapse = "\n")
}
