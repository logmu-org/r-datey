# CRAN submission comments - datey 0.2.1

## Summary

This release follows soon after 0.2.0 because it fixes faults that could give
wrong results without an error or warning:

- Assigning a number to an element of a `durationy`, e.g. `x[1] <- 5`, stored
  a wrong value. Only a value of the same type or `NA` can now be assigned.
- `unique()`, `[[` and `as.list()` returned the underlying integers instead of
  dates or durations. This also affected `lapply()`, `factor()`, `split()` and
  other functions that use them.
- `summary()` of a `durationy` mixed different units, and sorting a
  `datey_interval` gave a meaningless order.

To prevent similar faults, `is.numeric()` is now `FALSE` for the package's
types, as it is for `Date`, and functions such as `round()` and `cumsum()` are
now errors for them.

No exported function has been removed. The new functions are S3 methods, and
some `format()` and `print()` methods have a new optional argument. Stored
values from 0.2.0 remain valid. The changes are described in `NEWS.md`.

## Test environments

- Windows 11, R 4.6.1 (local)
- Windows (R-devel), via win-builder
- Windows (R-release), via win-builder
- macOS-latest (R-release), Windows-latest (R-release),
  Ubuntu-latest (R-devel, R-release, R-oldrel-1),
  via GitHub Actions (`r-lib/actions/check-standard`)
- Linux (R-devel) with clang `UndefinedBehaviorSanitizer`, via the R-hub
  `clang-ubsan` container on GitHub Actions

## R CMD check results

TODO: confirm the environments above and enter the results for 0.2.1

## Reverse dependencies

This package has no reverse dependencies.
