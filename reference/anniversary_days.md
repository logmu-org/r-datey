# Anniversary days

The annual grid has the same layout in every year, with 29 February
always taking a quarter of the length of the other days. This means that
the start of every day is an anniversary day: adding a whole number of
years always gives the start of the same month and day in another year.

These functions date from when that was not the case and are retained
for compatibility:

- `start_anniversary_day()` is the same as
  [`start_day()`](https://r-datey.logmu.org/reference/datey.md) except
  that 29 February is valid for all years.

- `is_start_anniversary_day()` is the same as
  [`is_start_day()`](https://r-datey.logmu.org/reference/is_xxx_day.md).

- `start_anniversary_day_to_ymd()` is the same as
  [`to_ymdf()`](https://r-datey.logmu.org/reference/datey_components.md)
  except that it has no `day_fraction` and all components are `NA` if
  the `datey` is not the start of a day.

## Usage

``` r
start_anniversary_day_to_ymd(x)

start_anniversary_day(year, month, day, strict = TRUE)

is_start_anniversary_day(x)
```

## Arguments

- x:

  The `datey` to test or deconstruct.

- year, month, day:

  The year (1000 to 3000), month (1 to 12) and day (1 to 31).

  Note that 29 February is valid for all years.

- strict:

  How non-compliant *non-NA* inputs should be handled. If `strict` is
  `TRUE` – the default – then execution is stopped. If `strict` is
  `FALSE` then `NA` is returned.

## Value

`start_anniversary_day()` returns a `datey` the same length as its
arguments.

`is_start_anniversary_day()` returns a `logical` the same length as its
argument.

`start_anniversary_day_to_ymd()` returns a list of integer vector
`year`, integer vector `month`, and integer vector `day`, all with the
same length.

If the `datey` is not the start of an anniversary day then all
components are `NA`.

## See also

[datey](https://r-datey.logmu.org/reference/datey.md),
[datey_components](https://r-datey.logmu.org/reference/datey_components.md),
[is_xxx_day](https://r-datey.logmu.org/reference/is_xxx_day.md)

## Examples

``` r
# Adding whole years to the start of a day stays on the same day:
anniversary <- start_anniversary_day(2020, 4, 1) + durationy(0:4)
anniversary
#> [1] 2020-04-01.0 2021-04-01.0 2022-04-01.0 2023-04-01.0 2024-04-01.0
identical(anniversary, start_day(2020, 4, 1) + durationy(0:4))
#> [1] TRUE
is_start_anniversary_day(anniversary)
#> [1] TRUE TRUE TRUE TRUE TRUE
as.data.frame(start_anniversary_day_to_ymd(anniversary))
#>   year month day
#> 1 2020     4   1
#> 2 2021     4   1
#> 3 2022     4   1
#> 4 2023     4   1
#> 5 2024     4   1

# 29 February is an anniversary day in every year:
leap_day <- start_anniversary_day(2020, 2, 29) + durationy(0:4)
as.data.frame(start_anniversary_day_to_ymd(leap_day))
#>   year month day
#> 1 2020     2  29
#> 2 2021     2  29
#> 3 2022     2  29
#> 4 2023     2  29
#> 5 2024     2  29

# Anniversary day deconstruction is NA other than at the start of a day:
as.data.frame(start_anniversary_day_to_ymd(mid_day(2020, 4, 1)))
#>   year month day
#> 1   NA    NA  NA
```
