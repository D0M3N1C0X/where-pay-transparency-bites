# The figures quoted in the article and the paper, computed once. Text never carries a number
# typed by hand.

fmt_pct <- function(x, digits = 1) paste0(formatC(x, format = "f", digits = digits), "%")
fmt_pp <- function(x, digits = 1) paste0(formatC(x, format = "f", digits = digits), " points")
fmt_share <- function(x, digits = 0) paste0(formatC(100 * x, format = "f", digits = digits), "%")

number_word <- function(n) {
  words <- c("one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve")
  if (n >= 1 && n <= length(words)) words[n] else as.character(n)
}

facts <- function(a) {
  nm <- function(geo) unname(a$names[geo])
  dec <- a$headline_decomposition
  national <- dec |> dplyr::filter(geo %in% EU27)
  eu <- dec |> dplyr::filter(geo == "EU27_2020")
  latest <- a$latest
  eu_latest <- latest |> dplyr::filter(geo == "EU27_2020")
  change <- latest |> dplyr::filter(geo %in% EU27, !is.na(gap_2010)) |> dplyr::mutate(change = latest_gap - gap_2010)
  hidden <- national |> dplyr::mutate(hidden = within - gap) |> dplyr::arrange(dplyr::desc(hidden))
  exposure <- a$exposure
  eu_exp <- exposure |> dplyr::filter(geo == "EU27_2020")
  nat_exp <- exposure |> dplyr::filter(geo %in% EU27) |> dplyr::arrange(share_250)
  size <- a$size_gap |> tidyr::pivot_wider(names_from = band, values_from = gap)
  ctl <- a$control |> dplyr::select(geo, control, gap) |>
    tidyr::pivot_wider(names_from = control, values_from = gap) |> dplyr::filter(!is.na(PUB), !is.na(PRV))
  quadrant <- national |>
    dplyr::left_join(exposure, by = "geo") |>
    dplyr::filter(within > eu$within, share_250 > eu_exp$share_250)
  high_within_small <- national |>
    dplyr::left_join(exposure, by = "geo") |>
    dplyr::filter(within > eu$within, share_250 <= eu_exp$share_250) |>
    dplyr::arrange(dplyr::desc(within))
  finer <- a$decomposition |> dplyr::filter(cells != "sector", usable, geo %in% EU27)
  # The symmetric split is the mean of the two one-sided ones, so one number bounds both.
  ref_dev <- max(abs(national$within_men_wages - national$within))
  it <- a$sector_contributions |> dplyr::filter(geo == "IT")
  age <- a$age |> dplyr::filter(geo %in% EU27) |> dplyr::group_by(age) |> dplyr::summarise(m = stats::median(gap))
  country <- function(code) {
    r <- national |> dplyr::filter(geo == code)
    # `gap` is quoted as the published figure, so it is Eurostat's, not the rebuilt one (they differ by
    # up to the reconciliation tolerance, e.g. Poland 7.8 published against 7.9 rebuilt).
    list(name = nm(code), gap = fmt_pct(r$official), within = fmt_pct(r$within), between = fmt_pp(r$between))
  }

  list(
    year = a$latest_year,
    eu_2010 = fmt_pct(eu_latest$gap_2010),
    eu_latest = fmt_pct(eu_latest$latest_gap),
    narrowed = sum(change$change < 0),
    widened = paste(nm(change$geo[change$change > 0]), collapse = " and "),
    compared = nrow(change),
    lowest = nm(latest$geo[latest$geo %in% EU27][which.min(latest$latest_gap[latest$geo %in% EU27])]),
    highest = nm(latest$geo[latest$geo %in% EU27][which.max(latest$latest_gap[latest$geo %in% EU27])]),
    lowest_gap = fmt_pct(min(latest$latest_gap[latest$geo %in% EU27])),
    highest_gap = fmt_pct(max(latest$latest_gap[latest$geo %in% EU27])),

    eu_2022 = fmt_pct(eu$gap),
    eu_within = fmt_pct(eu$within),
    eu_between = fmt_pp(eu$between),
    within_above = sum(national$within > national$gap),
    within_above_men = sum(national$within_men_wages > national$gap),
    within_above_women = sum(national$within_women_wages > national$gap),
    between_negative = sum(national$between < 0),
    countries = nrow(national),
    max_diff = formatC(max(abs(national$difference)), format = "f", digits = 2),
    pooled = fmt_pct(a$eu_check$value[3]),
    it = country("IT"), pl = country("PL"), ro = country("RO"), de = country("DE"), lu = country("LU"),
    hidden_top = paste(nm(hidden$geo[1:5]), collapse = ", "),
    # published gap below the EU figure, and at least 5 points more inside sectors
    low_but_hidden = {
      h <- hidden |> dplyr::filter(gap < eu$gap, hidden >= 5)
      paste0(paste(nm(h$geo[-nrow(h)]), collapse = ", "), " and ", nm(h$geo[nrow(h)]))
    },
    it_education = fmt_share(it$share_F[it$nace == "P"]),
    it_education_m = fmt_share(it$share_M[it$nace == "P"]),
    it_health = fmt_share(it$share_F[it$nace == "Q"]),
    it_health_m = fmt_share(it$share_M[it$nace == "Q"]),
    ref_dev = fmt_pp(ref_dev),

    finer_occ = nrow(finer |> dplyr::filter(cells == "occupation")),
    finer_so = nrow(finer |> dplyr::filter(cells == "sector x occupation")),
    finer_min = fmt_pct(min(finer$within)), finer_max = fmt_pct(max(finer$within)),

    eu_250 = fmt_share(eu_exp$share_250),
    eu_50 = fmt_share(eu_exp$share_50_249),
    min_250 = nm(nat_exp$geo[1]), min_250_share = fmt_share(nat_exp$share_250[1]),
    max_250 = nm(nat_exp$geo[nrow(nat_exp)]), max_250_share = fmt_share(nat_exp$share_250[nrow(nat_exp)]),
    size_countries = nrow(size),
    size_wider = sum(size$`250 or more` > size$`10 to 249`),
    size_names = paste(nm(size$geo), collapse = ", "),
    pl_small = fmt_pct(size$`10 to 249`[size$geo == "PL"]),
    pl_large = fmt_pct(size$`250 or more`[size$geo == "PL"]),
    de_small = fmt_pct(size$`10 to 249`[size$geo == "DE"]),
    de_large = fmt_pct(size$`250 or more`[size$geo == "DE"]),

    quadrant = paste(nm(quadrant$geo), collapse = " and "),
    quadrant_n = nrow(quadrant),
    high_within_small = paste(nm(high_within_small$geo), collapse = ", "),
    high_within_small_n = nrow(high_within_small),

    public_lower = sum(ctl$PUB < ctl$PRV),
    public_compared = nrow(ctl),
    public_exception = paste(nm(ctl$geo[ctl$PUB >= ctl$PRV]), collapse = ", "),
    age_young = fmt_pct(age$m[age$age == "Y_LT25"]),
    age_peak = fmt_pct(max(age$m)),
    age_peak_group = AGE_LABELS[[age$age[which.max(age$m)]]],
    retrieved = unique(vapply(a$sources, \(s) s$retrieved, ""))
  )
}

# What each quoted figure is, for the freshness report: a list of keys would mean nothing to a reader.
FACT_LABELS <- c(
  year = "Latest year of the published gap",
  eu_2010 = "EU gap, 2010", eu_latest = "EU gap, latest year",
  narrowed = "Countries where the gap narrowed since 2010", widened = "Countries where it widened",
  compared = "Countries compared with 2010",
  lowest = "Country with the lowest gap", highest = "Country with the highest gap",
  lowest_gap = "Lowest gap", highest_gap = "Highest gap",
  eu_2022 = "EU gap, 2022", eu_within = "EU gap inside sectors, 2022", eu_between = "EU gap between sectors, 2022",
  within_above = "Countries where the gap inside sectors is above the headline",
  within_above_men = "The same, at men's wages", within_above_women = "The same, at women's wages",
  between_negative = "Countries where composition lowers the gap",
  countries = "Countries in the decomposition", max_diff = "Largest reconciliation difference, points",
  pooled = "Gap of pooled EU earnings",
  hidden_top = "Countries where the headline hides most", low_but_hidden = "Low headline, wide inside sectors",
  it_education = "Italy: women in education", it_education_m = "Italy: men in education",
  it_health = "Italy: women in health", it_health_m = "Italy: men in health",
  ref_dev = "Largest effect of the reference wage",
  finer_occ = "Countries with complete occupation cells", finer_so = "Countries with complete sector by occupation cells",
  finer_min = "Lowest gap inside finer cells", finer_max = "Highest gap inside finer cells",
  eu_250 = "EU employees in enterprises of 250 or more", eu_50 = "EU employees in enterprises of 50 to 249",
  min_250 = "Country with the lowest share in 250 or more", min_250_share = "Lowest share in 250 or more",
  max_250 = "Country with the highest share in 250 or more", max_250_share = "Highest share in 250 or more",
  size_countries = "Countries with complete earnings by size", size_wider = "Of which wider in 250 or more",
  size_names = "Countries with earnings by size",
  pl_small = "Poland: gap in 10 to 249", pl_large = "Poland: gap in 250 or more",
  de_small = "Germany: gap in 10 to 249", de_large = "Germany: gap in 250 or more",
  quadrant = "Wide inside sectors, many annual reporters", quadrant_n = "How many of those",
  high_within_small = "Wide inside sectors, fewer annual reporters", high_within_small_n = "How many of those",
  public_lower = "Countries with a smaller gap under public control",
  public_compared = "Countries compared on public control", public_exception = "The exception on public control",
  age_young = "Median gap under 25", age_peak = "Median gap at its peak", age_peak_group = "Age group of the peak"
)
COUNTRY_PARTS <- c(name = "name", gap = "published gap, 2022", within = "gap inside sectors, 2022",
                   between = "gap between sectors, 2022")
COUNTRY_KEYS <- c(it = "Italy", pl = "Poland", ro = "Romania", de = "Germany", lu = "Luxembourg")

fact_label <- function(keys) {
  part <- strsplit(keys, ".", fixed = TRUE)
  unname(vapply(seq_along(keys), \(i) {
    p <- part[[i]]
    if (length(p) == 2 && p[1] %in% names(COUNTRY_KEYS)) paste0(COUNTRY_KEYS[[p[1]]], ": ", COUNTRY_PARTS[[p[2]]])
    else if (keys[i] %in% names(FACT_LABELS)) FACT_LABELS[[keys[i]]]
    else keys[i]
  }, ""))
}
