# CRAN submission comments - datey 0.2.0

## Summary

This release changes the annual grid on which dates are represented.

Previously each day was 1/365 or 1/366 of its calendar year. Now every year
has the same layout: each day is the same length except 29 February, which is
a quarter of the length of the other days. This means that adding a whole
number of years to a date always gives the same month and day in another year,
which is what users of the package need for ages, anniversaries and
comparisons of periods between years.

This is a deliberate breaking change:

- Numerical results differ from 0.1.3, typically by a fraction of a day.
- Stored `datey` and `durationy` values from earlier versions are not
  compatible with this version.

No exported function has been added or removed and no function signature has
changed. The changes are described in `NEWS.md` and in the package vignettes.

An earlier submission numbered 0.2.0 was withdrawn before publication. This
submission replaces it and is unrelated to its contents.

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

0 errors | 0 warnings | 0 notes

## Reverse dependencies

This package has no reverse dependencies.
