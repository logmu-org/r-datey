# Subset `datey`, `durationy` or `datey_interval` vectors

Subsets `datey`, `durationy` or `datey_interval` vectors.

Only a value of the same type as `x` can be assigned to elements of `x`,
so use `x[1] <- datey(2000)` and not `x[1] <- 2000`. The exception is a
plain `NA` (or `NA_real_` or `NA_integer_`), which is stored as an NA of
the same type as `x`.

[`as.list()`](https://rdrr.io/r/base/list.html) gives a list of single
values of the same type as `x`, and hence
[`lapply()`](https://rdrr.io/r/base/lapply.html),
[`sapply()`](https://rdrr.io/r/base/lapply.html) and
[`vapply()`](https://rdrr.io/r/base/lapply.html) pass such values to
their function.

As for `Date`, the functions
[`ifelse()`](https://rdrr.io/r/base/ifelse.html),
[`unlist()`](https://rdrr.io/r/base/unlist.html) and
[`as.vector()`](https://rdrr.io/r/base/vector.html), and `for` loops
over `x`, drop the type and give the underlying values, which are not
years. To loop over `x`, use `for (i in seq_along(x))` with `x[i]` or
use `for (element in as.list(x))`.

## Usage

``` r
# S3 method for class 'datey'
x[i, ...]

# S3 method for class 'durationy'
x[i, ...]

# S3 method for class 'datey_interval'
x[i, ...]

# S3 method for class 'datey'
x[i] <- value

# S3 method for class 'durationy'
x[i] <- value

# S3 method for class 'datey_interval'
x[i] <- value

# S3 method for class 'datey'
x[[i, ...]]

# S3 method for class 'durationy'
x[[i, ...]]

# S3 method for class 'datey_interval'
x[[i, ...]]

# S3 method for class 'datey'
x[[i]] <- value

# S3 method for class 'durationy'
x[[i]] <- value

# S3 method for class 'datey_interval'
x[[i]] <- value

# S3 method for class 'datey'
length(x) <- value

# S3 method for class 'durationy'
length(x) <- value

# S3 method for class 'datey_interval'
length(x) <- value

# S3 method for class 'datey'
as.list(x, ...)

# S3 method for class 'durationy'
as.list(x, ...)

# S3 method for class 'datey_interval'
as.list(x, ...)
```

## Arguments

- x:

  A `datey`, `durationy` or `datey_interval`.

- i:

  Indices to extract.

- ...:

  Other arguments.

- value:

  Value to assign, or the new length for `length(x) <- value`.

## Value

[`as.list()`](https://rdrr.io/r/base/list.html) returns a list.
Otherwise a vector of the same type as `x`.

## See also

[datey](https://r-datey.logmu.org/reference/datey.md),
[durationy](https://r-datey.logmu.org/reference/durationy.md),
[datey_interval](https://r-datey.logmu.org/reference/datey_interval.md),
[combine](https://r-datey.logmu.org/reference/combine.md)

## Examples

``` r
  x <- datey(2001:2004)
  x
#> [1] 2001-01-01.0 2002-01-01.0 2003-01-01.0 2004-01-01.0
  x[2:3]
#> [1] 2002-01-01.0 2003-01-01.0
  x[2:3] <- datey(1999)
  x
#> [1] 2001-01-01.0 1999-01-01.0 1999-01-01.0 2004-01-01.0
  x[[1]]
#> [1] 2001-01-01.0
  lapply(x, format)
#> [[1]]
#> [1] "2001-01-01.0"
#> 
#> [[2]]
#> [1] "1999-01-01.0"
#> 
#> [[3]]
#> [1] "1999-01-01.0"
#> 
#> [[4]]
#> [1] "2004-01-01.0"
#> 
```
