# Date and duration arithmetic on an annual grid for R
#
# This file is licensed to you under the MIT License.
#
# Copyright (c) Tim Gordon

#' Combine multiple `datey`, `durationy` or `datey_interval` vectors
#'
#' @description
#' Combines (flattens) `datey`, `durationy` or `datey_interval` into a single
#' vector.
#'
#' All arguments must have the same class, i.e. all `datey`s, all `durationy`s
#' or all `datey_interval`s.
#'
#' If the first element in `c(...)` is not a `datey`, `durationy` or
#' `datey_interval` then this method will not be called. For instance,
#' `c(NA, datey("2000-01-01.0"))` results in `c(NA_integer_, 701280000L)`.
#'
#' @param ... The items to combine.
#' @param recursive Unused.
#'
#' @returns
#'   [c()] returns a `datey`, `durationy` or `datey_interval` depending on the
#'   first argument.
#'
#' @keywords combine
#' @examples
#'   c(datey(2000:2019), datey("2020-01-01.0"))
#' @seealso [datey], [durationy], [datey_interval], [subset]
#' @name combine
NULL

#' @rdname combine
#' @export
c.datey <- function(..., recursive = FALSE) {
  args <- list(...)
  if (!all(vapply(args, is_datey, TRUE)))
    stop("All arguments must be `datey`.", call. = FALSE)

  # Concatenate the underlying numeric (integer) values
  result <- NextMethod("c")
  datey_from_clicks(result)
}
#' @rdname combine
#' @export
c.durationy <- function(..., recursive = FALSE) {
  args <- list(...)
  if (!all(vapply(args, is_durationy, TRUE)))
    stop("All arguments must be `durationy`.", call. = FALSE)

  # Concatenate the underlying numeric (integer) values
  result <- NextMethod("c")
  durationy_from_clicks(result)
}
#' @rdname combine
#' @export
c.datey_interval <- function(..., recursive = FALSE) {
  args <- list(...)
  if (!all(vapply(args, is_datey_interval, TRUE)))
    stop("All arguments must be `datey_interval`.", call. = FALSE)

  # Concatenate the underlying numeric (integer) values
  result <- NextMethod("c")
  datey_interval_from_punned_double(result)
}

#' Subset `datey`, `durationy` or `datey_interval` vectors
#'
#' @description
#' Subsets `datey`, `durationy` or `datey_interval` vectors.
#'
#' Only a value of the same type as `x` can be assigned to elements of `x`, so
#' use `x[1] <- datey(2000)` and not `x[1] <- 2000`. The exception is a plain
#' `NA` (or `NA_real_` or `NA_integer_`), which is stored as an NA of the same
#' type as `x`.
#'
#' `as.list()` gives a list of single values of the same type as `x`, and hence
#' `lapply()`, `sapply()` and `vapply()` pass such values to their function.
#'
#' As for `Date`, the functions `ifelse()`, `unlist()` and `as.vector()`, and
#' `for` loops over `x`, drop the type and give the underlying values, which are
#' not years. To loop over `x`, use `for (i in seq_along(x))` with `x[i]` or use
#' `for (element in as.list(x))`.
#'
#' @param x A `datey`, `durationy` or `datey_interval`.
#' @param i Indices to extract.
#' @param value Value to assign, or the new length for `length(x) <- value`.
#' @param ... Other arguments.
#' @returns
#'   `as.list()` returns a list. Otherwise a vector of the same type as `x`.
#' @keywords subset
#' @examples
#'   x <- datey(2001:2004)
#'   x
#'   x[2:3]
#'   x[2:3] <- datey(1999)
#'   x
#'   x[[1]]
#'   lapply(x, format)
#' @seealso [datey], [durationy], [datey_interval], [combine]
#' @name subset
NULL

#' @rdname subset
#' @export
`[.datey` <- function(x, i, ...) {
  result <- NextMethod("[")
  datey_from_clicks(result)
}
#' @rdname subset
#' @export
`[.durationy` <- function(x, i, ...) {
  result <- NextMethod("[")
  durationy_from_clicks(result)
}
#' @rdname subset
#' @export
`[.datey_interval` <- function(x, i, ...) {
  result <- NextMethod("[")
  datey_interval_from_punned_double(result)
}

#' @rdname subset
#' @export
`[<-.datey` <- function(x, i, value) {
  ensure_is_assignable(value, is_datey, "datey")
  result <- NextMethod("[<-")
  datey_from_clicks(result)
}
#' @rdname subset
#' @export
`[<-.durationy` <- function(x, i, value) {
  ensure_is_assignable(value, is_durationy, "durationy")
  result <- NextMethod("[<-")
  durationy_from_clicks(result)
}
#' @rdname subset
#' @export
`[<-.datey_interval` <- function(x, i, value) {
  ensure_is_assignable(value, is_datey_interval, "datey_interval")
  result <- NextMethod("[<-")
  datey_interval_from_punned_double(result)
}

#' @rdname subset
#' @export
`[[.datey` <- function(x, i, ...) datey_from_clicks(NextMethod("[["))
#' @rdname subset
#' @export
`[[.durationy` <- function(x, i, ...) durationy_from_clicks(NextMethod("[["))
#' @rdname subset
#' @export
`[[.datey_interval` <- function(x, i, ...) datey_interval_from_punned_double(NextMethod("[["))

#' @rdname subset
#' @export
`[[<-.datey` <- function(x, i, value) {
  ensure_is_assignable(value, is_datey, "datey")
  result <- NextMethod("[[<-")
  datey_from_clicks(result)
}
#' @rdname subset
#' @export
`[[<-.durationy` <- function(x, i, value) {
  ensure_is_assignable(value, is_durationy, "durationy")
  result <- NextMethod("[[<-")
  durationy_from_clicks(result)
}
#' @rdname subset
#' @export
`[[<-.datey_interval` <- function(x, i, value) {
  ensure_is_assignable(value, is_datey_interval, "datey_interval")
  result <- NextMethod("[[<-")
  datey_interval_from_punned_double(result)
}

#' @rdname subset
#' @export
`length<-.datey` <- function(x, value) datey_from_clicks(NextMethod())
#' @rdname subset
#' @export
`length<-.durationy` <- function(x, value) durationy_from_clicks(NextMethod())
#' @rdname subset
#' @export
`length<-.datey_interval` <- function(x, value) datey_interval_from_punned_double(NextMethod())

#' @rdname subset
#' @export
as.list.datey <- function(x, ...) lapply(unclass(x), datey_from_clicks)
#' @rdname subset
#' @export
as.list.durationy <- function(x, ...) lapply(unclass(x), durationy_from_clicks)
#' @rdname subset
#' @export
as.list.datey_interval <- function(x, ...) lapply(unclass(x), datey_interval_from_punned_double)

#' Unique values and sort order
#'
#' @description
#' `unique()` removes repeated values from a `datey`, `durationy` or
#' `datey_interval`.
#'
#' `xtfrm()` gives numbers that sort in the same order as `x`. It is what makes
#' `sort()` and `order()` work, and is not normally called directly.
#' A `datey_interval` is sorted by its start and then by its end.
#'
#' @param x A `datey`, `durationy` or `datey_interval`.
#' @param incomparables,... Passed to the default method of [unique()].
#' @returns
#'   `unique()` returns a vector of the same type as `x`.
#'   `xtfrm()` returns a numeric vector of the same length as `x`.
#' @examples
#'   x <- datey(c(2001, 2000, 2001))
#'   unique(x)
#'   sort(x)
#'   table(x)
#'
#'   sort(c(2001 %to% 2002, 2000 %to% 2003, 2000 %to% 2001))
#' @seealso [datey], [durationy], [datey_interval], [max_min]
#' @name unique
NULL

#' @rdname unique
#' @export
unique.datey <- function(x, incomparables = FALSE, ...) datey_from_clicks(NextMethod())
#' @rdname unique
#' @export
unique.durationy <- function(x, incomparables = FALSE, ...) durationy_from_clicks(NextMethod())
#' @rdname unique
#' @export
unique.datey_interval <- function(x, incomparables = FALSE, ...) datey_interval_from_punned_double(NextMethod())

# Without these methods `order()` would compare elements pair by pair in R,
# because `is.numeric()` is `FALSE`, which is very slow.
#' @rdname unique
#' @export
xtfrm.datey <- function(x) convert_datey_to_valid_clicks(x)
#' @rdname unique
#' @export
xtfrm.durationy <- function(x) convert_durationy_to_valid_clicks(x)
#' @rdname unique
#' @export
xtfrm.datey_interval <- function(x) {
  result <- rep(NA_integer_, length(x))
  valid <- which(!is.na(x))
  n <- length(valid)
  if (n == 0L) return(result)

  start <- unclass(x$start)[valid]
  end <- unclass(x$end)[valid]
  by_start_then_end <- order(start, end)
  start <- start[by_start_then_end]
  end <- end[by_start_then_end]

  # Equal intervals must have equal ranks
  is_new <- c(TRUE, start[-1L] != start[-n] | end[-1L] != end[-n])
  result[valid[by_start_then_end]] <- cumsum(is_new)
  result
}

#' Differences between successive elements
#'
#' @description
#' `diff()` gives the durations between successive elements of a `datey` or the
#' changes between successive elements of a `durationy`.
#'
#' @param x A `datey` or `durationy`.
#' @param lag Which earlier element to subtract, e.g. 1 for the previous element.
#' @param differences How many times to take differences.
#' @param ... Not used.
#' @returns A `durationy`.
#' @examples
#'   diff(datey(c(2000, 2001.5, 1999)))
#'   diff(datey(2000:2004), lag = 2)
#' @seealso [datey], [durationy], [ops]
#' @name diff
NULL

#' @rdname diff
#' @export
diff.datey <- function(x, lag = 1L, differences = 1L, ...) {
  clicks <- convert_datey_to_valid_clicks(x)
  durationy_from_clicks(diff(clicks, lag = lag, differences = differences))
}
#' @rdname diff
#' @export
diff.durationy <- function(x, lag = 1L, differences = 1L, ...) {
  clicks <- convert_durationy_to_valid_clicks(x)
  durationy_from_clicks(diff(clicks, lag = lag, differences = differences))
}

#' Create `datey` or `durationy` sequence vector
#'
#' @description
#' Creates a `datey` or `durationy` vector by defining a sequence.
#'
#' @param from
#'     The first value in the sequence.
#'     A scalar `datey` or `durationy`.
#' @param to
#'     The sequence stops before values exceed `to`.
#'     A scalar `datey` or `durationy`.
#' @param by The increment of the sequence.
#'     A scalar `durationy`.
#' @param ... Not used.
#' @returns The sequence as a vector of `datey` (for `seq.datey`) or
#'     `durationy` (for `seq.durationy`).
#' @keywords sequence
#' @examples
#'   seq(from = datey(2000), to = datey(2005), by = durationy(2))
#'   seq(from = datey(2000), to = datey(1999), by = durationy(-0.25))
#' @seealso [datey], [durationy]
#' @name seq
NULL

#' @rdname seq
#' @export
seq.datey <- function(from, to, by, ...) {
  if ("length.out" %in% names(list(...)))
    stop("`seq` for `datey` does not support `length.out`; use `by` instead.", call. = FALSE)
  ensure_is_datey_scalar(from)
  ensure_is_datey_scalar(to)
  ensure_is_durationy_scalar(by)

  from <- unclass(from)
  to <- unclass(to)
  by <- unclass(by)

  clicks <- seq(from = from, to = to, by = by)

  datey_from_clicks(clicks)
}
#' @rdname seq
#' @export
seq.durationy <- function(from, to, by, ...) {
  if ("length.out" %in% names(list(...)))
    stop("`seq` for `durationy` does not support `length.out`; use `by` instead.", call. = FALSE)
  ensure_is_durationy_scalar(from)
  ensure_is_durationy_scalar(to)
  ensure_is_durationy_scalar(by)

  from <- unclass(from)
  to <- unclass(to)
  by <- unclass(by)

  clicks <- seq(from = from, to = to, by = by)

  durationy_from_clicks(clicks)
}

#' Replicate `datey`, `durationy` or `datey_interval` vectors
#'
#' @description
#' Replicates `datey`, `durationy` or `datey_interval` vectors.
#'
#' @param x A `datey`, `durationy` or `datey_interval`.
#' @param ... Other arguments.
#' @returns
#'   The replicated vector.
#' @keywords replicate
#' @examples
#'   x <- datey(2001:2004)
#'   rep(x, 2)
#'   rep(x, each = 2)
#'   pmax(x, datey(2002))
#' @seealso [datey], [durationy], [datey_interval]
#' @name replicate
NULL

#' @rdname replicate
#' @export
rep.datey <- function(x, ...) datey_from_clicks(NextMethod())
#' @rdname replicate
#' @export
rep.durationy <- function(x, ...) durationy_from_clicks(NextMethod())
#' @rdname replicate
#' @export
rep.datey_interval <- function(x, ...) datey_interval_from_punned_double(NextMethod())
