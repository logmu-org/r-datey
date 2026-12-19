# Date and duration arithmetic on an annual grid for R
#
# This file is licensed to you under the MIT License.
#
# Copyright (c) Tim Gordon

#' Mean value of `datey` or `durationy`
#' @description
#' Gets the mean value of a vector of `datey` or `durationy` as a scalar.
#'
#' This will entail rounding if the mean of
#' the underlying click counts is not an integer.
#'
#' These are S3 methods for the `mean` generic.
#' @param x The `datey` or `durationy`.
#' @param na.rm	A logical (`TRUE` or `FALSE`) indicating whether NA values should be removed before the computation.
#' @param ... Not used.
#' @returns A scalar of `datey` or `durationy` as appropriate.
#' @examples
#'     t <- datey(2000:2003)
#'     t
#'     mean(t)
#' @seealso [datey], [durationy], [max_min]
#' @name mean

#' @rdname mean
#' @export
mean.datey_interval <- function(x, ..., na.rm = FALSE) {
  stop("`mean` is not defined for `datey_interval`; use `$start`, `$end` or `$duration`.", call. = FALSE)
}
#' @rdname mean
#' @export
mean.datey <- function (x, ..., na.rm = FALSE) {
  clicks <- convert_datey_to_valid_clicks(x)
  datey_from_clicks(mean(clicks, na.rm = na.rm))
}
#' @rdname mean
#' @export
mean.durationy <- function (x, ..., na.rm = FALSE) {
  clicks <- convert_durationy_to_valid_clicks(x)
  durationy_from_clicks(mean(clicks, na.rm = na.rm))
}

#' Minimum, maximum, range or sum of `datey` or `durationy`
#' @description
#' Gets the minimum, maximum or range of one or more `datey` or `durationy`
#' vectors. All arguments must be of the same type.
#'
#' Also gets the sum of one or more `durationy` vectors as a number of years.
#' This is not a `durationy` because a total can easily be more than the
#' `durationy` limit of 2000 years.
#'
#' `min`, `max` and `range` return a typed NA (`NA_datey_` or `NA_durationy_`)
#' for empty input or when all values are NA and `na.rm = TRUE`.
#' `sum` returns 0 in these cases.
#'
#' These are S3 methods for the `Summary` group generic.
#' @param ... One or more `datey` or `durationy` vectors. All must be the same type.
#' @param na.rm	A logical (`TRUE` or `FALSE`) indicating whether NA values should be removed before the computation.
#' @returns
#' `min` and `max` return a scalar.
#' `range` returns a two element vector,
#' the first element being the minimum and the second the maximum.
#' `sum` returns a scalar `double`, and is an error for `datey`.
#' @examples
#'     t <- datey(2000:2003)
#'     t
#'     min(t)
#'     max(t)
#'     range(t)
#'
#'     # Total exposure in years
#'     start <- datey(c(2000, 2001.5))
#'     end <- datey(c(2005, 2005))
#'     sum(end - start)
#' @seealso [datey], [durationy], [mean.datey]
#' @name max_min

#' @rdname max_min
#' @export
Summary.datey_interval <- function(..., na.rm = FALSE) {
  stop("Summary methods (`min`, `max`, `range`) are not defined for `datey_interval`; use `$start`, `$end` or `$duration`.", call. = FALSE)
}
#' @rdname max_min
#' @export
Summary.datey <- function (..., na.rm = FALSE) {

  if (!(.Generic %in% c("min", "max", "range")))
    stop("Summary method `", .Generic, "` is not implemented for `datey`.", call. = FALSE)

  args <- list(...)

  if (length(args) == 0) return(NA_datey_)

  classes <- lapply(args, class)

  # Check all classes are identical
  all_same <- all(vapply(classes, identical, logical(1), classes[[1]]))

  if (!all_same)
    stop("All arguments in '...' must be `datey`.", call. = FALSE)

  args_as_clicks <- lapply(args, convert_datey_to_valid_clicks)

  combined <- unlist(args_as_clicks, use.names = FALSE)
  if (length(combined) == 0L || (na.rm && all(is.na(combined))))
    return(if (.Generic == "range") c(NA_datey_, NA_datey_) else NA_datey_)

  args_as_clicks$na.rm <- na.rm

  result_as_clicks <- do.call(get(.Generic), args_as_clicks)

  datey_from_clicks(result_as_clicks)
}
#' @rdname max_min
#' @export
Summary.durationy <- function (..., na.rm = FALSE) {

  if (!(.Generic %in% c("min", "max", "range", "sum")))
    stop("Summary method `", .Generic, "` is not implemented for `durationy`.", call. = FALSE)

  args <- list(...)

  if (length(args) == 0) return(NA_durationy_)

  classes <- lapply(args, class)

  # Check all classes are identical
  all_same <- all(vapply(classes, identical, logical(1), classes[[1]]))

  if (!all_same) {
    stop("All arguments in '...' must be `durationy`.", call. = FALSE)
  }

  args_as_clicks <- lapply(args, convert_durationy_to_valid_clicks)

  combined <- unlist(args_as_clicks, use.names = FALSE)

  # `as.double` because the total can be more than the maximum integer
  if (.Generic == "sum") return(sum(as.double(combined), na.rm = na.rm) / 350640)

  if (length(combined) == 0L || (na.rm && all(is.na(combined))))
    return(if (.Generic == "range") c(NA_durationy_, NA_durationy_) else NA_durationy_)

  args_as_clicks$na.rm <- na.rm

  result_as_clicks <- do.call(get(.Generic), args_as_clicks)

  durationy_from_clicks(result_as_clicks)
}

#' Summarise a `datey` or `durationy`
#'
#' @description
#' Gives the minimum, quartiles, mean and maximum of a `datey` or `durationy`,
#' and the number of missing values.
#'
#' The figures are calculated from the underlying clicks and then rounded to the
#' nearest click. All but the last ignore missing values, and are NA if
#' there are no other values.
#'
#' These methods are also used by `summary()` of a data frame.
#'
#' @param object The `datey` or `durationy` to summarise.
#' @param x The result of `summary()`.
#' @param ... Not used by `summary()`. For `format()` and `print()`, arguments
#' to pass to the `format()` method for `datey` or `durationy`, e.g.
#' `day_fraction_digits`.
#' @returns
#' `summary()` returns a list with class `summary_datey` and elements `Min`,
#' `Q1`, `Median`, `Mean`, `Q3` and `Max`, which have the same type as `object`,
#' and `Missing`, which is an `integer`.
#' `format()` returns a named vector of `character`.
#' `print()` invisibly returns `x`.
#' @examples
#'     s <- summary(datey(c(2000, 2001.5, 1999, NA)))
#'     s
#'     s$Median
#'     print(s, day_fraction_digits = 1)
#'
#'     summary(durationy(c(1, 2.5, 4)))
#' @seealso [datey], [durationy], [mean.datey], [max_min]
#' @name summary
NULL

#' @rdname summary
#' @export
summary.datey <- function(object, ...) {
  summarise_clicks(convert_datey_to_valid_clicks(object), datey_from_clicks)
}
#' @rdname summary
#' @export
summary.durationy <- function(object, ...) {
  summarise_clicks(convert_durationy_to_valid_clicks(object), durationy_from_clicks)
}

summarise_clicks <- function(clicks, from_clicks) {
  is_missing <- is.na(clicks)
  valid <- as.double(clicks[!is_missing])

  figures <- if (length(valid) == 0L) {
    rep(NA_real_, 6L)
  } else {
    quartiles <- stats::quantile(valid, c(0.25, 0.5, 0.75), names = FALSE)
    c(min(valid), quartiles[1:2], mean(valid), quartiles[3L], max(valid))
  }

  result <- lapply(figures, from_clicks)
  names(result) <- c("Min", "Q1", "Median", "Mean", "Q3", "Max")
  structure(c(result, list(Missing = sum(is_missing))), class = "summary_datey")
}

#' @rdname summary
#' @export
format.summary_datey <- function(x, ...) {
  vapply(unclass(x), function(figure) format(figure, ...), "")
}
#' @rdname summary
#' @export
print.summary_datey <- function(x, ...) {
  print(noquote(format(x, ...)))
  invisible(x)
}
