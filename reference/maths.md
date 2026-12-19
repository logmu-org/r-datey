# Mathematical functions

[`abs()`](https://rdrr.io/r/base/MathFun.html) gives the magnitude of a
`durationy`.

All the other functions in the `Math` group, e.g.
[`round()`](https://rdrr.io/r/base/Round.html),
[`floor()`](https://rdrr.io/r/base/Round.html),
[`sqrt()`](https://rdrr.io/r/base/MathFun.html) and
[`cumsum()`](https://rdrr.io/r/base/cumsum.html), are errors for a
`durationy`, and all of them are errors for a `datey` or
`datey_interval`. Use
[`as.double()`](https://rdrr.io/r/base/double.html) first if you want to
apply them to years.

## Usage

``` r
# S3 method for class 'datey_type'
Math(x, ...)
```

## Arguments

- x:

  A `durationy`.

- ...:

  Not used.

## Value

A `durationy`.

## See also

[durationy](https://r-datey.logmu.org/reference/durationy.md),
[ops](https://r-datey.logmu.org/reference/ops.md),
[max_min](https://r-datey.logmu.org/reference/max_min.md)

## Examples

``` r
  d <- durationy(c(1, -2.5))
  abs(d)
#> [1] 1 yr   2.5 yr
  cumsum(as.double(d))
#> [1]  1.0 -1.5
  try(cumsum(d))
#> Error : Function `cumsum` is not defined for `durationy`.
```
