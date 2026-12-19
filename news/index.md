# Changelog

## datey 0.2.1

The annual grid and stored values are unchanged.

Changes that may affect existing code:

- [`is.numeric()`](https://rdrr.io/r/base/numeric.html) is now `FALSE`
  for `datey`, `durationy` and `datey_interval`, as it is for `Date`.
  Use [`is_datey()`](https://r-datey.logmu.org/reference/is_type.md) and
  [`is_durationy()`](https://r-datey.logmu.org/reference/is_type.md) to
  test for them, and
  [`as.numeric()`](https://rdrr.io/r/base/numeric.html) to convert to
  years. [`cut()`](https://rdrr.io/r/base/cut.html) with a `datey` or
  `durationy` is now an error. Previously it was an error or gave NAs.
- Only a value of the same type, or `NA`, can now be assigned to
  elements of a `datey`, `durationy` or `datey_interval`, as in
  `x[1] <- value`. Previously a number or a value of a different type
  was stored as if it were clicks, so that `x[1] <- 2010` gave NA for a
  `datey` and `x[1] <- 5` gave 0.000014 years for a `durationy`.
- [`round()`](https://rdrr.io/r/base/Round.html),
  [`floor()`](https://rdrr.io/r/base/Round.html),
  [`sqrt()`](https://rdrr.io/r/base/MathFun.html),
  [`cumsum()`](https://rdrr.io/r/base/cumsum.html) and other functions
  in the `Math` group are now errors for all three types. Previously
  their results were clicks or could not be printed.
  [`abs()`](https://rdrr.io/r/base/MathFun.html) still works for a
  `durationy`, but is now an error for a `datey`.

Fixes:

- [`unique()`](https://r-datey.logmu.org/reference/unique.md), `[[`,
  [`as.list()`](https://rdrr.io/r/base/list.html) and
  `length(x) <- value` now keep the type instead of giving the
  underlying values. This also fixes
  [`lapply()`](https://rdrr.io/r/base/lapply.html),
  [`sapply()`](https://rdrr.io/r/base/lapply.html),
  [`vapply()`](https://rdrr.io/r/base/lapply.html),
  [`factor()`](https://rdrr.io/r/base/factor.html),
  [`table()`](https://rdrr.io/r/base/table.html),
  [`tapply()`](https://rdrr.io/r/base/tapply.html),
  [`split()`](https://rdrr.io/r/base/split.html) and
  [`aggregate()`](https://rdrr.io/r/stats/aggregate.html).
- [`diff()`](https://r-datey.logmu.org/reference/diff.md) of a `datey`
  now gives durations instead of NAs.
- [`sort()`](https://rdrr.io/r/base/sort.html) and
  [`order()`](https://rdrr.io/r/base/order.html) of a `datey_interval`
  are now by start and then end. Previously the order was meaningless.
- [`summary()`](https://r-datey.logmu.org/reference/summary.md) of a
  `datey` is no longer an error, and
  [`summary()`](https://r-datey.logmu.org/reference/summary.md) of a
  `durationy` no longer mixes years and clicks. Both give the minimum,
  quartiles, mean, maximum and number of missing values, and work for
  columns of a data frame.

New features:

- [`sum()`](https://rdrr.io/r/base/sum.html) of a `durationy` gives the
  total as a number of years.
- A `durationy` divided by a `durationy` gives a number.
- [`format()`](https://rdrr.io/r/base/format.html) and
  [`print()`](https://rdrr.io/r/base/print.html) for `datey` and
  `datey_interval` have a new argument `day_fraction_digits`, which
  rounds the day fraction to 1 to 4 decimal places.

## datey 0.2.0

CRAN release: 2026-12-15

This version changes the annual grid, so results differ from 0.1.3 and
stored `datey` and `durationy` values from earlier versions are not
compatible.

- The annual grid now has the same layout in every year. Each day is 960
  clicks except 29 February, which is 240 clicks, i.e. a quarter of the
  length of the other days. A year is 350,640 clicks, i.e. 365.25 days.
  Previously a year was 534,360 clicks and each day was 1/365 or 1/366
  of its calendar year.
- Adding a whole number of years to a `datey` now always gives the same
  month, day and day fraction in another year, so anniversaries, ages
  and comparisons of periods between years are exact.
  [`is_start_day()`](https://r-datey.logmu.org/reference/is_xxx_day.md)
  and
  [`is_mid_day()`](https://r-datey.logmu.org/reference/is_xxx_day.md)
  are preserved when whole years are added.
- 29 February is on the grid in every year. In a year that is not a leap
  year it can be reached by arithmetic,
  e.g. `start_day(2024, 2, 29) + durationy(1)`, and is shown as 29
  February, e.g. `2025-02-29.0`. It is still rejected as an input when a
  calendar date is expected, except for text with no `day_fraction`
  argument so that `datey(as.character(x))` always gives `x`. In such a
  year [`end_day()`](https://r-datey.logmu.org/reference/datey.md) of 28
  February is
  [`start_day()`](https://r-datey.logmu.org/reference/datey.md) of 1
  March.
- A year now divides exactly into 4, 12, 60, 180 and 360 parts, each of
  which has an exact midpoint.
- [`datey()`](https://r-datey.logmu.org/reference/datey.md) for
  `POSIXct` and `POSIXlt` now takes the day fraction from the time of
  day.
- [`durationy()`](https://r-datey.logmu.org/reference/durationy.md) for
  text now applies the limit of 2000 years before rounding, as it
  already did for numbers. For example, `"2000.000001 yr"` is invalid
  even though the fraction is less than half a click.
- Anniversary days are now the same as ordinary days and their functions
  are retained for compatibility.
  [`start_anniversary_day()`](https://r-datey.logmu.org/reference/anniversary_days.md)
  differs from
  [`start_day()`](https://r-datey.logmu.org/reference/datey.md) only in
  accepting 29 February in every year.

## datey 0.1.3

CRAN release: 2026-11-12

- Added anniversary days for circumstances where anniversaries are the
  main focus, such as defining datasets by policy anniversary. Under
  this interpretation, all years have 366 days but 29 February is
  treated as always being just under a quarter of the length of other
  days. This means that adding whole years always lands on the same
  calendar date, regardless of whether it is in a leap year or not. Use
  [`start_anniversary_day()`](https://r-datey.logmu.org/reference/anniversary_days.md)
  to create them,
  [`is_start_anniversary_day()`](https://r-datey.logmu.org/reference/anniversary_days.md)
  to test for them and
  [`start_anniversary_day_to_ymd()`](https://r-datey.logmu.org/reference/anniversary_days.md)
  to recover year, month and day using the same interpretation.

## datey 0.1.2

CRAN release: 2026-09-16

- Added [`rep()`](https://rdrr.io/r/base/rep.html) methods for `datey`,
  `durationy` and `datey_interval`. Previously
  [`rep()`](https://rdrr.io/r/base/rep.html) dropped the class and
  returned bare integer or double values. As
  [`rep_len()`](https://rdrr.io/r/base/rep.html) and
  [`rep.int()`](https://rdrr.io/r/base/rep.html) fall back to
  [`rep()`](https://rdrr.io/r/base/rep.html) dispatch, they are fixed
  too. This also fixes [`pmax()`](https://rdrr.io/r/base/Extremes.html)
  and [`pmin()`](https://rdrr.io/r/base/Extremes.html), which previously
  returned the wrong values for `datey` and `durationy` when arguments
  of different lengths were recycled.

## datey 0.1.1

CRAN release: 2026-07-14

- Fixed undefined behaviour (negation of `NA_INTEGER`) when parsing
  `durationy` from text in C++. Results are unaffected on conforming
  hardware.

## datey 0.1.0

CRAN release: 2026-07-07

Initial CRAN release.

- `datey` and `durationy` represent dates and durations on a discrete
  annual grid, with exact, associative arithmetic (`+`, `-`,
  comparisons, [`mean()`](https://r-datey.logmu.org/reference/mean.md),
  [`range()`](https://rdrr.io/r/base/range.html), etc.).
- [`start_day()`](https://r-datey.logmu.org/reference/datey.md),
  [`mid_day()`](https://r-datey.logmu.org/reference/datey.md),
  [`end_day()`](https://r-datey.logmu.org/reference/datey.md) and
  [`datey()`](https://r-datey.logmu.org/reference/datey.md) map calendar
  year/month/day (and day-fraction), fractional years and `Date`,
  `POSIXct`, `POSIXlt` to `datey`.
- [`to_ymdf()`](https://r-datey.logmu.org/reference/datey_components.md)
  and `$year`, `$month`, `$day` and `$day_fraction` provide the
  breakdown of a `datey` into year, month, day and day fraction
  components.
- [`is_start_day()`](https://r-datey.logmu.org/reference/is_xxx_day.md)
  and
  [`is_mid_day()`](https://r-datey.logmu.org/reference/is_xxx_day.md)
  provides checking of `datey` alignment.
- [`as.double()`](https://rdrr.io/r/base/double.html) and
  [`as.integer()`](https://rdrr.io/r/base/integer.html) provide
  convenient conversion to numeric types as years, with mixed number and
  `datey`/`durationy` arithmetic adhering to the same convention using
  implicit conversion.
- `NA_datey_`, `NA_durationy_` and `NA_datey_interval_` provide
  type-correct `NA`s, with full
  [`is.na()`](https://rdrr.io/r/base/NA.html)/[`anyNA()`](https://rdrr.io/r/base/NA.html)
  support.
- Text parsing and formatting for `datey`, `durationy` and
  `datey_interval`.
- `pillar_shaft()` methods for readable printing of `datey`/`durationy`/
  `datey_interval` columns in tibbles.
- [`is_leap_year()`](https://r-datey.logmu.org/reference/is_leap_year.md)
  for integer years and `datey`s.
- `datey_interval` (constructed with
  [`datey_interval()`](https://r-datey.logmu.org/reference/datey_interval.md)
  or `%to%`) represents a half-open `[start, end)` date interval.
  Operations include:
  - `==` and `!=` for equality comparison.
  - `%includes%` (or
    [`interval_includes()`](https://r-datey.logmu.org/reference/interval_includes.md))
    to test whether an interval contains a `datey` or numeric value.
  - `&` for intersection: returns an empty collapsed interval for
    adjacent intervals, `NA_datey_interval_` for non-intersecting
    non-adjacent intervals.
  - [`is_collapsed()`](https://r-datey.logmu.org/reference/interval_nature.md),
    [`is_proper()`](https://r-datey.logmu.org/reference/interval_nature.md)
    and related predicates.
  - Constants `all_of_time` and `NA_datey_interval_`.
- [`seq()`](https://r-datey.logmu.org/reference/seq.md) is supported for
  `datey` and `durationy` via a `by` argument (note: `length.out` is not
  supported).
