# Date and duration arithmetic on an annual grid for R
#
# This file is licensed to you under the MIT License.
#
# Copyright (c) Tim Gordon

is_pure_logical <- function(x) is.logical(x) && !is.object(x)
is_pure_numeric <- function(x) is.numeric(x) && !is.object(x)
is_pure_character <- function(x) is.character(x) && !is.object(x)


as_integer_for_cpp <- function(x) {
  # Exclude anything other than base numerics
  if (is.object(x) || !is.numeric(x)) {
    arg_name <- deparse(substitute(x))
    stop("The argument `", arg_name, "` must be numeric.", call. = FALSE)
  }
  if (is.double(x)) {
    x <- cpp_asSafeIntegers(x)
  }
  x
}

as_double_for_cpp <- function(x) {
  # Exclude anything other than base numerics
  if (is.object(x) || !is.numeric(x)) {
    arg_name <- deparse(substitute(x))
    stop("The argument `", arg_name, "` must be numeric.", call. = FALSE)
  }
  as.double(x)
}

convert_datey_to_valid_clicks <- function(x) {
  clicks <- unclass(x)
  clicks <- ifelse(clicks >= 350640000L & clicks <= 1051920000L, clicks, NA_integer_)
}

convert_durationy_to_valid_clicks <- function(x) {
  clicks <- unclass(x)
  clicks <- ifelse(clicks >= -701280000L & clicks <= 701280000L, clicks, NA_integer_)
}

ensure_is_scalar <- function(x) {
  if (is.null(x) || length(x) != 1L) {
    arg_name <- deparse(substitute(x))
    stop("The argument `", arg_name, "` must be a scalar.", call. = FALSE)
  }
}

ensure_is_switch <- function(x) {
  if (length(x) != 1L || is.na(x) || !is.logical(x)) {
    arg_name <- deparse(substitute(x))
    stop("The argument `", arg_name, "` must be a logical scalar.", call. = FALSE)
  }
}

ensure_is_text_scalar <- function(x) {
  if (length(x) != 1L || is.na(x) || !is.character(x)) {
    arg_name <- deparse(substitute(x))
    stop("The argument `", arg_name, "` must be a (single) string.", call. = FALSE)
  }
}

ensure_is_datey <- function(x) {
  if (!is_datey(x)) {
    arg_name <- deparse(substitute(x))
    stop("The argument `", arg_name, "` must be a `datey`.", call. = FALSE)
  }
}

ensure_is_datey_scalar <- function(x) {
  if (!is_datey(x) || length(x) != 1L) {
    arg_name <- deparse(substitute(x))
    stop("The argument `", arg_name, "` must be a scalar `datey`.", call. = FALSE)
  }
}

ensure_is_durationy <- function(x) {
  if (!is_durationy(x)) {
    arg_name <- deparse(substitute(x))
    stop("The argument `", arg_name, "` must be a `durationy`.", call. = FALSE)
  }
}

ensure_is_durationy_scalar <- function(x) {
  if (!is_durationy(x) || length(x) != 1L) {
    arg_name <- deparse(substitute(x))
    stop("The argument `", arg_name, "` must be a scalar `durationy`.", call. = FALSE)
  }
}

ensure_is_datey_interval <- function(x) {
  if (!is_datey_interval(x)) {
    arg_name <- deparse(substitute(x))
    stop("The argument `", arg_name, "` must be a `datey_interval`.", call. = FALSE)
  }
}

# Returns 0L for `NULL`, which the C++ takes as 'up to 4 places as needed'.
day_fraction_digits_for_cpp <- function(day_fraction_digits, include_day_fraction) {
  if (is.null(day_fraction_digits)) return(0L)
  if (!is_pure_numeric(day_fraction_digits) || length(day_fraction_digits) != 1L
      || !(day_fraction_digits %in% 1:4)) {
    stop("The argument `day_fraction_digits` must be `NULL` or 1, 2, 3 or 4.", call. = FALSE)
  }
  if (!include_day_fraction) {
    stop("`day_fraction_digits` cannot be used when `include_day_fraction` is `FALSE`.", call. = FALSE)
  }
  as.integer(day_fraction_digits)
}

# Assigning anything else would reuse its underlying value as clicks.
# An NA is allowed because other code assigns it: `is.na<-` uses `NA` and ggplot2
# uses `NA_real_`. So is an empty vector, as assigned by `quantile()`.
ensure_is_assignable <- function(value, is_same_type, type_name) {
  if (is_same_type(value)) return(invisible())
  if ((is_pure_logical(value) || is_pure_numeric(value)) && all(is.na(value))) return(invisible())
  stop("Only a `", type_name, "` or `NA` can be assigned to elements of a `", type_name, "`.", call. = FALSE)
}
