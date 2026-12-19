# Differences between successive elements

`diff()` gives the durations between successive elements of a `datey` or
the changes between successive elements of a `durationy`.

## Usage

``` r
# S3 method for class 'datey'
diff(x, lag = 1L, differences = 1L, ...)

# S3 method for class 'durationy'
diff(x, lag = 1L, differences = 1L, ...)
```

## Arguments

- x:

  A `datey` or `durationy`.

- lag:

  Which earlier element to subtract, e.g. 1 for the previous element.

- differences:

  How many times to take differences.

- ...:

  Not used.

## Value

A `durationy`.

## See also

[datey](https://r-datey.logmu.org/reference/datey.md),
[durationy](https://r-datey.logmu.org/reference/durationy.md),
[ops](https://r-datey.logmu.org/reference/ops.md)

## Examples

``` r
  diff(datey(c(2000, 2001.5, 1999)))
#> [1] 1.5 yr  −2.5 yr
  diff(datey(2000:2004), lag = 2)
#> [1] 2 yr 2 yr 2 yr
```
