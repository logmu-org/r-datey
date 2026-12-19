# Unique values and sort order

`unique()` removes repeated values from a `datey`, `durationy` or
`datey_interval`.

[`xtfrm()`](https://rdrr.io/r/base/xtfrm.html) gives numbers that sort
in the same order as `x`. It is what makes
[`sort()`](https://rdrr.io/r/base/sort.html) and
[`order()`](https://rdrr.io/r/base/order.html) work, and is not normally
called directly. A `datey_interval` is sorted by its start and then by
its end.

## Usage

``` r
# S3 method for class 'datey'
unique(x, incomparables = FALSE, ...)

# S3 method for class 'durationy'
unique(x, incomparables = FALSE, ...)

# S3 method for class 'datey_interval'
unique(x, incomparables = FALSE, ...)

# S3 method for class 'datey'
xtfrm(x)

# S3 method for class 'durationy'
xtfrm(x)

# S3 method for class 'datey_interval'
xtfrm(x)
```

## Arguments

- x:

  A `datey`, `durationy` or `datey_interval`.

- incomparables, ...:

  Passed to the default method of `unique()`.

## Value

`unique()` returns a vector of the same type as `x`.
[`xtfrm()`](https://rdrr.io/r/base/xtfrm.html) returns a numeric vector
of the same length as `x`.

## See also

[datey](https://r-datey.logmu.org/reference/datey.md),
[durationy](https://r-datey.logmu.org/reference/durationy.md),
[datey_interval](https://r-datey.logmu.org/reference/datey_interval.md),
[max_min](https://r-datey.logmu.org/reference/max_min.md)

## Examples

``` r
  x <- datey(c(2001, 2000, 2001))
  unique(x)
#> [1] 2001-01-01.0 2000-01-01.0
  sort(x)
#> [1] 2000-01-01.0 2001-01-01.0 2001-01-01.0
  table(x)
#> x
#> 2000-01-01.0 2001-01-01.0 
#>            1            2 

  sort(c(2001 %to% 2002, 2000 %to% 2003, 2000 %to% 2001))
#> [1] [2000-01-01.0, 2001-01-01.0) [2000-01-01.0, 2003-01-01.0)
#> [3] [2001-01-01.0, 2002-01-01.0)
```
