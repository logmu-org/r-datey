# Summarise a `datey` or `durationy`

Gives the minimum, quartiles, mean and maximum of a `datey` or
`durationy`, and the number of missing values.

The figures are calculated from the underlying clicks and then rounded
to the nearest click. All but the last ignore missing values, and are NA
if there are no other values.

These methods are also used by `summary()` of a data frame.

## Usage

``` r
# S3 method for class 'datey'
summary(object, ...)

# S3 method for class 'durationy'
summary(object, ...)

# S3 method for class 'summary_datey'
format(x, ...)

# S3 method for class 'summary_datey'
print(x, ...)
```

## Arguments

- object:

  The `datey` or `durationy` to summarise.

- ...:

  Not used by `summary()`. For
  [`format()`](https://rdrr.io/r/base/format.html) and
  [`print()`](https://rdrr.io/r/base/print.html), arguments to pass to
  the [`format()`](https://rdrr.io/r/base/format.html) method for
  `datey` or `durationy`, e.g. `day_fraction_digits`.

- x:

  The result of `summary()`.

## Value

`summary()` returns a list with class `summary_datey` and elements
`Min`, `Q1`, `Median`, `Mean`, `Q3` and `Max`, which have the same type
as `object`, and `Missing`, which is an `integer`.
[`format()`](https://rdrr.io/r/base/format.html) returns a named vector
of `character`. [`print()`](https://rdrr.io/r/base/print.html) invisibly
returns `x`.

## See also

[datey](https://r-datey.logmu.org/reference/datey.md),
[durationy](https://r-datey.logmu.org/reference/durationy.md),
[mean.datey](https://r-datey.logmu.org/reference/mean.md),
[max_min](https://r-datey.logmu.org/reference/max_min.md)

## Examples

``` r
    s <- summary(datey(c(2000, 2001.5, 1999, NA)))
    s
#>             Min              Q1          Median            Mean              Q3 
#>    1999-01-01.0  1999-07-02.375    2000-01-01.0  2000-03-02.625 2000-10-01.6875 
#>             Max         Missing 
#>  2001-07-02.375               1 
    s$Median
#> [1] 2000-01-01.0
    print(s, day_fraction_digits = 1)
#>          Min           Q1       Median         Mean           Q3          Max 
#> 1999-01-01.0 1999-07-02.4 2000-01-01.0 2000-03-02.6 2000-10-01.7 2001-07-02.4 
#>      Missing 
#>            1 

    summary(durationy(c(1, 2.5, 4)))
#>     Min      Q1  Median    Mean      Q3     Max Missing 
#>    1 yr 1.75 yr  2.5 yr  2.5 yr 3.25 yr    4 yr       0 
```
