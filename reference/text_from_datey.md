# Format or print a `datey`

A `datey` is printed as either

- `YYYY-MM-DD`, i.e. ISO 8601 extended date format, or

- `YYYY-MM-DD.F...` where `.F...` is the day fraction part.

If `include_day_fraction` is `TRUE` then `[.F...]` is included even if
it is 0 (i.e. `.0`).

If `day_fraction_digits` is provided then the day fraction is rounded to
that number of decimal places, with trailing zeros kept and exact ties
going to the even digit. A fraction that rounds up to 1 is shown as the
start of the next day on the annual grid, which after 28 February is
29 February in every year. Rounded text does not in general convert back
to the same value.

Note that a `datey` created as the end of a day (or with day fraction 1)
will print as the start of the following day.

29 February is on the annual grid in every year and so a `datey` reached
by arithmetic can print as 29 February in a year that is not a leap
year. See [datey](https://r-datey.logmu.org/reference/datey.md) for
details.

## Usage

``` r
# S3 method for class 'datey'
as.character(x, ...)

# S3 method for class 'datey'
format(x, include_day_fraction = TRUE, day_fraction_digits = NULL, ...)

# S3 method for class 'datey'
print(
  x,
  include_day_fraction = TRUE,
  max = NULL,
  day_fraction_digits = NULL,
  ...
)
```

## Arguments

- x:

  The `datey` to print or format.

- ...:

  Other arguments.

- include_day_fraction:

  Whether to include the fractional day part. Defaults to `TRUE`.

- day_fraction_digits:

  The number of decimal places of the day fraction, from 1 to 4.
  Defaults to `NULL`, meaning up to 4 places as needed.

- max:

  Numeric or `NULL`, specifying the maximal number of entries to be
  printed. When `NULL`, `getOption("max.print")` used. Defaults to
  `NULL`.

## Value

`as.character` and `format` return a vector of `character`. `print`
invisibly returns `x`.

## See also

[datey](https://r-datey.logmu.org/reference/datey.md)

## Examples

``` r
start      <- start_day(2001, 2, 3)
fractional <- datey(    2001, 2, 3, day_fraction = 0.4444)
mid        <- mid_day(  2001, 2, 3)
end        <- end_day(  2001, 2, 3)

format(start)                               # "2001-02-03.0"
#> [1] "2001-02-03.0"
format(start, include_day_fraction = FALSE) # "2001-02-03"
#> [1] "2001-02-03"
format(fractional)                          # "2001-02-03.4448"
#> [1] "2001-02-03.4448"
format(fractional, day_fraction_digits = 1) # "2001-02-03.4"
#> [1] "2001-02-03.4"
format(mid)                                 # "2001-02-03.5"
#> [1] "2001-02-03.5"
format(end)                                 # "2001-02-04.0"
#> [1] "2001-02-04.0"
```
