# Minimum, maximum, range or sum of `datey` or `durationy`

Gets the minimum, maximum or range of one or more `datey` or `durationy`
vectors. All arguments must be of the same type.

Also gets the sum of one or more `durationy` vectors as a number of
years. This is not a `durationy` because a total can easily be more than
the `durationy` limit of 2000 years.

`min`, `max` and `range` return a typed NA (`NA_datey_` or
`NA_durationy_`) for empty input or when all values are NA and
`na.rm = TRUE`. `sum` returns 0 in these cases.

These are S3 methods for the `Summary` group generic.

## Usage

``` r
# S3 method for class 'datey_interval'
Summary(..., na.rm = FALSE)

# S3 method for class 'datey'
Summary(..., na.rm = FALSE)

# S3 method for class 'durationy'
Summary(..., na.rm = FALSE)
```

## Arguments

- ...:

  One or more `datey` or `durationy` vectors. All must be the same type.

- na.rm:

  A logical (`TRUE` or `FALSE`) indicating whether NA values should be
  removed before the computation.

## Value

`min` and `max` return a scalar. `range` returns a two element vector,
the first element being the minimum and the second the maximum. `sum`
returns a scalar `double`, and is an error for `datey`.

## See also

[datey](https://r-datey.logmu.org/reference/datey.md),
[durationy](https://r-datey.logmu.org/reference/durationy.md),
[mean.datey](https://r-datey.logmu.org/reference/mean.md)

## Examples

``` r
    t <- datey(2000:2003)
    t
#> [1] 2000-01-01.0 2001-01-01.0 2002-01-01.0 2003-01-01.0
    min(t)
#> [1] 2000-01-01.0
    max(t)
#> [1] 2003-01-01.0
    range(t)
#> [1] 2000-01-01.0 2003-01-01.0

    # Total exposure in years
    start <- datey(c(2000, 2001.5))
    end <- datey(c(2005, 2005))
    sum(end - start)
#> [1] 8.5
```
