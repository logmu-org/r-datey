
<!--
**Make sure you're editing README.Rmd, *not* README.md!!**
(README.md is generated from README.Rmd.)
&#10;After changing this file, run devtools::build_readme()
-->

# datey <img src="man/figures/logo.png" align="right" alt="datey logo" />

<!-- badges: start -->

[![R-CMD-check](https://github.com/logmu-org/r-datey/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/logmu-org/r-datey/actions/workflows/R-CMD-check.yaml)
[![CRAN
status](https://www.r-pkg.org/badges/version/datey)](https://CRAN.R-project.org/package=datey)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

Documentation: <https://r-datey.logmu.org/>

The **datey** package provides a standardised mapping of dates,
including fractions of a day, onto a discrete annual grid, together with
exact date and duration arithmetic.

If you work primarily with mortality rates and time intervals defined by
year but your input data uses dates, *and* precision is important, then
it is worth considering using **datey**.

Classic examples are mortality experience analysis and the valuation of
life assurance and annuities. Mortality rates are defined *per annum*
but experience and valuation data is usually defined using dates
(i.e. days).

The benefits of using **datey** are:

1.  **Standardised mapping of dates to a uniform annual timescale.**
    There is no unique way to map dates to an annual timescale. Without
    standardisation, sooner or later errors will arise.[^1]

2.  **Fixed precision arithmetic.** Using fixed precision excludes
    common bugs arising from the imprecision of floating point
    arithmetic.[^2]

3.  Handling **whether a date means the start, during or end of a day**.
    This issue is usually ignored[^3], but systematic errors can
    accumulate and end up being material.

For more detail on the motivation for **datey**, see [Why
**datey**?](https://r-datey.logmu.org/articles/why-datey.html).

## Installation

Install from CRAN:

``` r
install.packages("datey")
```

Or install the latest development version from GitHub:

``` r
# install.packages("pak")
pak::pak("logmu-org/r-datey")
```

## Example

``` r
library(datey)

# Create datey from a base R date ...
start <- start_day(as.Date("2018-09-12")) # Exposure includes the whole day
# ... or direct from year/month/day
exit <- mid_day(2024, 3, 7) # Death is mid-day on average
# ... or as a fractional calendar year (which will be rounded to grid precision)
t <- datey(2021.234) # A date in the middle of the exposure period

c(start, t, exit) # 2018-09-12.0 2021-03-27.2188 2024-03-07.5
#> [1] 2018-09-12.0    2021-03-27.2188 2024-03-07.5

interval <- start %to% exit # Exposure period
interval # [2018-09-12.0, 2024-03-07.5)
#> [1] [2018-09-12.0, 2024-03-07.5)

interval %includes% t # Test if a point in time is in an interval
#> [1] TRUE

exit - start      # Duration of exposure period
#> [1] 5.483915 yr
interval$duration # Same thing
#> [1] 5.483915 yr

interval$duration * 0.01 # Converted to years when mixed with plain numbers
#> [1] 0.05483915
```

A hands-on guide is provided in [Get
started](https://r-datey.logmu.org/articles/datey.html).

## Trade marks

The MIT License covering this repository does not grant permission to
use the **datey** name, logos or icons. The **datey** logo and icon
files in `man/figures/logo.png`, `man/figures/logo.svg` and
`pkgdown/favicon/` are Copyright 2026 Tim Gordon, all rights reserved.

These are always fine and need no permission:

- Saying that your software implements, supports or is compatible with
  **datey**.
- Descriptive package names such as `rust-datey`.
- Re-using the **datey** logo in connection with the above.

Please do not:

- Name a package or product plainly `datey`.
- Imply that your work is the official one.
- Alter the **datey** logo files.

If you want to do something not covered by these guidelines then please
open an issue in this GitHub repo.

[^1]: Even the highly-regarded
    [CMI](https://www.actuaries.org.uk/learn-and-develop/continuous-mortality-investigation)
    has had issues with inconsistencies on this point within the same
    model.

[^2]: This is sufficiently common that it has a [CRAN
    FAQ](https://CRAN.R-project.org/doc/FAQ/R-FAQ.html#Why-doesn_0027t-R-think-these-numbers-are-equal_003f).
    Also see [this
    note](https://therneau.r-universe.dev/survival/doc/tiedtimes.pdf) on
    problems caused by floating point imprecision for the `survival`
    package. Interestingly, that author’s preferred approach is to use
    integer day counts, which is also fixed precision.

[^3]: Possibly on grounds of triviality, but also sometimes simply
    because handling it is messy in date systems that do not handle
    fractions of a day.
