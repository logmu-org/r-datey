# Date and duration arithmetic on an annual grid for R
#
# This file is licensed to you under the MIT License.
#
# Copyright (c) Tim Gordon

# +Δ
# -Δ
test_that("durationy unary operators", {

  D_pos <- durationy(+1)
  D_neg <- durationy(-1)

  expect_identical(+D_pos, D_pos)
  expect_identical(-D_pos, D_neg)
  expect_identical(+D_neg, D_neg)
  expect_identical(-D_neg, D_pos)
})

test_that("datey relational operators", {

  T_1999 <- datey(1999)
  T_2000 <- datey(2000)

  # T R T => logical

  expect_identical(T_1999 == T_1999, TRUE)
  expect_identical(T_1999 != T_1999, FALSE)
  expect_identical(T_1999 > T_1999, FALSE)
  expect_identical(T_1999 >= T_1999, TRUE)
  expect_identical(T_1999 < T_1999, FALSE)
  expect_identical(T_1999 <= T_1999, TRUE)

  expect_identical(T_1999 == T_2000, FALSE)
  expect_identical(T_1999 != T_2000, TRUE)
  expect_identical(T_1999 > T_2000, FALSE)
  expect_identical(T_1999 >= T_2000, FALSE)
  expect_identical(T_1999 < T_2000, TRUE)
  expect_identical(T_1999 <= T_2000, TRUE)

  expect_identical(T_2000 == T_1999, FALSE)
  expect_identical(T_2000 != T_1999, TRUE)
  expect_identical(T_2000 > T_1999, TRUE)
  expect_identical(T_2000 >= T_1999, TRUE)
  expect_identical(T_2000 < T_1999, FALSE)
  expect_identical(T_2000 <= T_1999, FALSE)
})

test_that("durationy relational operators", {

  D_1 <- durationy(1)
  D_2 <- durationy(2)

  # Δ R Δ => logical

  expect_identical(D_1 == D_1, TRUE)
  expect_identical(D_1 != D_1, FALSE)
  expect_identical(D_1 > D_1, FALSE)
  expect_identical(D_1 >= D_1, TRUE)
  expect_identical(D_1 < D_1, FALSE)
  expect_identical(D_1 <= D_1, TRUE)

  expect_identical(D_1 == D_2, FALSE)
  expect_identical(D_1 != D_2, TRUE)
  expect_identical(D_1 > D_2, FALSE)
  expect_identical(D_1 >= D_2, FALSE)
  expect_identical(D_1 < D_2, TRUE)
  expect_identical(D_1 <= D_2, TRUE)

  expect_identical(D_2 == D_1, FALSE)
  expect_identical(D_2 != D_1, TRUE)
  expect_identical(D_2 > D_1, TRUE)
  expect_identical(D_2 >= D_1, TRUE)
  expect_identical(D_2 < D_1, FALSE)
  expect_identical(D_2 <= D_1, FALSE)
})

test_that("datey and durationy arithmetic operators", {

  T_1990 <- datey(1990)
  T_2000 <- datey(2000)
  D_10 <- durationy(10)
  D_15 <- durationy(15)
  D_5 <- durationy(5)

  # T - T => Δ
  expect_identical(T_2000 - T_1990, D_10)
  # T + Δ => T
  expect_identical(T_1990 + D_10, T_2000)
  # T - Δ => T
  expect_identical(T_2000 - D_10, T_1990)

  # Δ + T => T
  expect_identical(D_10 + T_1990, T_2000)
  # Δ + Δ => Δ
  expect_identical(D_10 + D_5, D_15)
  # Δ - Δ => Δ
  expect_identical(D_15 - D_5, D_10)
})

test_that("adding whole years preserves month, day and day fraction", {

  testX <- function(year, month, day, day_fraction) {
    x <- datey(year, month, day, day_fraction)

    for (n in c(-101L, -4L, -1L, 1L, 2L, 3L, 4L, 100L)) {
      y <- x + durationy(n)

      expect_identical(y$year, as.integer(year) + n)
      expect_identical(y$month, as.integer(month))
      expect_identical(y$day, as.integer(day))
      expect_equal(y$day_fraction, day_fraction)
      expect_identical(y - x, durationy(n))
      expect_identical(y - durationy(n), x)

      if (!(month == 2 && day == 29) || is_leap_year(year + n)) {
        expect_identical(y, datey(year + n, month, day, day_fraction))
      }
    }
  }

  # 2000 and 2024 are leap years, 1900, 2023 and 2100 are not
  for (year in c(1900L, 2000L, 2023L, 2024L, 2100L)) {
    for (day_fraction in c(0, 1 / 960, 240 / 960, 480 / 960, 959 / 960)) {
      testX(year, 1, 1, day_fraction)
      testX(year, 2, 28, day_fraction)
      testX(year, 3, 1, day_fraction)
      testX(year, 7, 15, day_fraction)
      testX(year, 12, 31, day_fraction)
    }
  }
  for (year in c(2000L, 2024L)) {
    for (day_fraction in c(0, 1 / 240, 60 / 240, 120 / 240, 239 / 240)) {
      testX(year, 2, 29, day_fraction)
    }
  }
})

test_that("adding whole years to `start_day()` and `mid_day()` gives the same day", {

  testX <- function(year, month, day) {
    for (n in c(-3L, -1L, 1L, 4L, 99L)) {
      expect_identical(start_day(year, month, day) + durationy(n), start_day(year + n, month, day))
      expect_identical(mid_day(year, month, day) + durationy(n), mid_day(year + n, month, day))
      expect_identical(end_day(year, month, day) + durationy(n), end_day(year + n, month, day))
    }
  }

  for (year in c(1900L, 2000L, 2023L, 2024L)) {
    testX(year, 1, 1)
    testX(year, 2, 1)
    testX(year, 3, 1)
    testX(year, 10, 1)
    testX(year, 12, 31)
  }

  # 28 Feb ends at a different grid point in leap years, so `end_day()`
  # is checked separately
  for (year in c(1900L, 2000L, 2023L, 2024L)) {
    for (n in c(-3L, -1L, 1L, 4L, 99L)) {
      expect_identical(start_day(year, 2, 28) + durationy(n), start_day(year + n, 2, 28))
      expect_identical(mid_day(year, 2, 28) + durationy(n), mid_day(year + n, 2, 28))
    }
  }

  # 29 Feb of a leap year moves to the 29 Feb slot of every other year
  for (n in c(-4L, -1L, 1L, 4L, 76L)) {
    shifted <- start_day(2024, 2, 29) + durationy(n)
    expect_identical(format(shifted), paste0(2024L + n, "-02-29.0"))
    expect_identical(format(mid_day(2024, 2, 29) + durationy(n)), paste0(2024L + n, "-02-29.5"))
    if (is_leap_year(2024L + n)) {
      expect_identical(shifted, start_day(2024L + n, 2, 29))
    }
  }
})

test_that("undefined operators throw errors for dateys", {

  T1 <- datey(1999)
  T2 <- datey(2000)
  N1 <- 1
  N2 <- 2L

  expect_error(+T1)
  expect_error(-T1)

  expect_error(T1 + T2)
  expect_error(T1 * T2)
  expect_error(T1 * N1)
  expect_error(T1 * N2)
  expect_error(N1 * T1)
  expect_error(N2 * T1)

  expect_error(T1 / N2)
  expect_error(N1 / T1)
})
test_that("undefined operators throw errors for durationys", {

  D1 <- durationy(1)
  D2 <- durationy(2)

  expect_error(D1 * D2)
  expect_error(D1 %/% D2)
  expect_error(D1 %% D2)
})

test_that("a duration divided by a duration is a number", {
  d <- durationy(c(1, 2.5, -3, NA))
  expect_identical(d / durationy(2), c(0.5, 1.25, -1.5, NA))
  expect_identical(durationy(1) / durationy(0), Inf)
  expect_error(durationy(1) / datey(2000))
  expect_error(datey(2000) / durationy(1))
})

test_that("only `abs()` of a duration is defined in the `Math` group", {
  d <- durationy(c(1, -2.5, NA))
  expect_identical(abs(d), durationy(c(1, 2.5, NA)))

  interval <- 2000 %to% 2001
  expect_error(abs(datey(2000)), "`abs` is not defined for `datey`")
  expect_error(abs(interval), "`abs` is not defined for `datey_interval`")
  for (f in list(round, signif, floor, ceiling, trunc, sqrt, sign, exp, cumsum, cummax)) {
    expect_error(f(d), "is not defined for `durationy`")
    expect_error(f(datey(2000)), "is not defined for `datey`")
    expect_error(f(interval), "is not defined for `datey_interval`")
  }
})

test_that("datey / durationy operators with numerics", {

  T_2000 <- datey(2000)
  D_10 <- durationy(10)

  # ✔ T  + - == != < <= > >=  N => ?
  expect_identical(T_2000 + 1, 2001)
  expect_identical(T_2000 - 1, 1999)
  expect_identical(T_2000 == 2000, TRUE)
  expect_identical(T_2000 != 2000, FALSE)
  expect_identical(T_2000 < 2000, FALSE)
  expect_identical(T_2000 <= 2000, TRUE)
  expect_identical(T_2000 > 2000, FALSE)
  expect_identical(T_2000 >= 2000, TRUE)
  expect_identical(T_2000 == 1999, FALSE)
  expect_identical(T_2000 != 1999, TRUE)
  expect_identical(T_2000 < 1999, FALSE)
  expect_identical(T_2000 <= 1999, FALSE)
  expect_identical(T_2000 > 1999, TRUE)
  expect_identical(T_2000 >= 1999, TRUE)

  # ✔ N  + - == != < <= > >=  T => ?
  expect_identical(1 + T_2000, 2001)
  expect_identical(1 - T_2000, -1999)
  expect_identical(2000 == T_2000, TRUE)
  expect_identical(2000 != T_2000, FALSE)
  expect_identical(2000 < T_2000, FALSE)
  expect_identical(2000 <= T_2000, TRUE)
  expect_identical(2000 > T_2000, FALSE)
  expect_identical(2000 >= T_2000, TRUE)
  expect_identical(1999 == T_2000, FALSE)
  expect_identical(1999 != T_2000, TRUE)
  expect_identical(1999 < T_2000, TRUE)
  expect_identical(1999 <= T_2000, TRUE)
  expect_identical(1999 > T_2000, FALSE)
  expect_identical(1999 >= T_2000, FALSE)

  # ✔ Δ  + - * / == != < <= > >=  N => ?
  expect_identical(D_10 + 1, 11)
  expect_identical(D_10 - 1, 9)
  expect_identical(D_10 * 2, 20)
  expect_identical(D_10 / 2, 5)
  expect_identical(D_10 == 10, TRUE)
  expect_identical(D_10 != 10, FALSE)
  expect_identical(D_10 < 10, FALSE)
  expect_identical(D_10 <= 10, TRUE)
  expect_identical(D_10 > 10, FALSE)
  expect_identical(D_10 >= 10, TRUE)
  expect_identical(D_10 == 9, FALSE)
  expect_identical(D_10 != 9, TRUE)
  expect_identical(D_10 < 9, FALSE)
  expect_identical(D_10 <= 9, FALSE)
  expect_identical(D_10 > 9, TRUE)
  expect_identical(D_10 >= 9, TRUE)

  # ✔ N  + - * / == != < <= > >=  Δ => ?
  expect_identical(1 + D_10, 11)
  expect_identical(1 - D_10, -9)
  expect_identical(2 * D_10, 20)
  expect_identical(20 / D_10, 2)
  expect_identical(10 == D_10, TRUE)
  expect_identical(10 != D_10, FALSE)
  expect_identical(10 < D_10, FALSE)
  expect_identical(10 <= D_10, TRUE)
  expect_identical(10 > D_10, FALSE)
  expect_identical(10 >= D_10, TRUE)
  expect_identical(9 == D_10, FALSE)
  expect_identical(9 != D_10, TRUE)
  expect_identical(9 < D_10, TRUE)
  expect_identical(9 <= D_10, TRUE)
  expect_identical(9 > D_10, FALSE)
  expect_identical(9 >= D_10, FALSE)
})

test_that("intersection for datey_interval", {

  T1 <- datey(2001)
  T2 <- datey(2002)
  T3 <- datey(2003)
  T4 <- datey(2004)

  I12 <- datey_interval(T1, T2)
  I13 <- datey_interval(T1, T3)
  I23 <- datey_interval(T2, T3)
  I24 <- datey_interval(T2, T4)
  I34 <- datey_interval(T3, T4)

  # Overlapping intervals
  expect_identical(I13 & I24, I23)

  # Adjacent intervals produce an empty (collapsed, proper) interval
  expect_identical(I12 & I23, datey_interval(T2, T2))
  expect_true(is_collapsed(I12 & I23))
  expect_true(is_proper(I12 & I23))

  # Non-adjacent non-intersecting intervals produce NA
  expect_identical(I12 & I34, NA_datey_interval_)
})

test_that("equality for datey_interval", {

  T1 <- datey(2001)
  T2 <- datey(2002)
  T3 <- datey(2003)

  I12 <- datey_interval(T1, T2)
  I13 <- datey_interval(T1, T3)

  expect_identical(I12 == I12, TRUE)
  expect_identical(I12 != I12, FALSE)
  expect_identical(I12 == I13, FALSE)
  expect_identical(I12 != I13, TRUE)

  # NA propagation: NA interval produces NA result
  expect_identical(NA_datey_interval_ == I12, NA)
  expect_identical(I12 == NA_datey_interval_, NA)
  expect_identical(NA_datey_interval_ == NA_datey_interval_, NA)
})

test_that("%includes% accepts numeric RHS", {

  interval <- datey(2000) %to% datey(2001)

  expect_identical(interval %includes% 2000,   TRUE)
  expect_identical(interval %includes% 2000.5, TRUE)
  expect_identical(interval %includes% 2001,   FALSE)
  expect_identical(interval %includes% 1999.9, FALSE)
  expect_identical(interval %includes% 2001.1, FALSE)
})

test_that("all op result types", {

  t <- datey(2000)
  t2 <- datey(2002.5)
  d <- durationy(2.5)
  d2 <- durationy(5)
  interval <- datey_interval(t, t2)

  # | `datey` | `==` `!=` `<` `<=` `>` `>=` | `datey` | logical | Order relation for dates
  expect_identical(t == t2, FALSE)
  expect_identical(t != t2, TRUE)
  expect_identical(t < t2, TRUE)
  expect_identical(t <= t2, TRUE)
  expect_identical(t > t2, FALSE)
  expect_identical(t >= t2, FALSE)

  # | `datey` | `-` | `datey` | `durationy` | Duration between two dates
  expect_identical(t2 - t, d)
  # | `datey` | `+` `-` | `durationy` | `datey` | A date offset by a duration
  expect_identical(t + d, t2)
  expect_identical(t2 - d, t)
  # | `durationy` | `+` | `datey` | `datey` | A date offset by a duration
  expect_identical(d + t, t2)

  # | `durationy` | `==` `!=` `<` `<=` `>` `>=` | `durationy` | `logical` |  Order relation for durations
  expect_identical(d == d2, FALSE)
  expect_identical(d != d2, TRUE)
  expect_identical(d < d2, TRUE)
  expect_identical(d <= d2, TRUE)
  expect_identical(d > d2, FALSE)
  expect_identical(d >= d2, FALSE)

  # | `durationy` | `+` `-` | `durationy` | `durationy` | Duration addition and subtraction
  expect_identical(d + d, d2)
  expect_identical(d2 - d, d)

  # | `datey` | `%to%` | `datey` | `datey_interval` | Syntactic sugar for `datey_interval()`
  expect_identical(t %to% t2, interval)

  # | `datey_interval` | `%includes%` | `datey` | `logical` | Whether the interval contains the date
  expect_identical(interval %includes% t, TRUE)
  expect_identical(interval %includes% t2, FALSE)


  #' - Comparison, i.e. a `datey` or `durationy` `==` `!=` `<` `<=` `>` `>=` numeric or vice versa. Result is `logical`.
  expect_identical(t == 2002.5, FALSE)
  expect_identical(t != 2002.5, TRUE)
  expect_identical(t < 2002.5, TRUE)
  expect_identical(t <= 2002.5, TRUE)
  expect_identical(t > 2002.5, FALSE)
  expect_identical(t >= 2002.5, FALSE)
  expect_identical(d == 5, FALSE)
  expect_identical(d != 5, TRUE)
  expect_identical(d < 5, TRUE)
  expect_identical(d <= 5, TRUE)
  expect_identical(d > 5, FALSE)
  expect_identical(d >= 5, FALSE)

  #' - `datey` addition and subtraction, i.e. a `datey` `+` `-` a numeric or vice versa. Result is `double`.
  expect_identical(t + 2.5, 2002.5)
  expect_identical(2.5 + t, 2002.5)
  expect_identical(t2 - 2.5, 2000)
  expect_identical(2002.5 - t, 2.5)

  #' - `durationy` arithmetic, i.e. a `durationy` `+` `-` `*` `/` a numeric or vice versa. Result is `double`.
  expect_identical(d + 2, 4.5)
  expect_identical(2 + d, 4.5)
  expect_identical(d - 2, 0.5)
  expect_identical(2 - d, -0.5)
  expect_identical(d * 2, 5)
  expect_identical(2 * d, 5)
  expect_identical(d / 2, 1.25)
  expect_identical(2 / d, 0.8)
})
