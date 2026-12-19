# Date and duration arithmetic on an annual grid for R
#
# This file is licensed to you under the MIT License.
#
# Copyright (c) Tim Gordon

# datey constants ==================================================
test_that("`NA_datey_` is a `datey`", expect_identical(is_datey(NA_datey_), TRUE))
test_that("`NA_datey_` is NA", expect_identical(is.na(NA_datey_), TRUE))
test_that("`valid_years_start` is 1000", expect_identical(valid_years_start, 1000L))
test_that("`valid_years_end` is 3000", expect_identical(valid_years_end, 3000L))

# is_datey <- function(x) ==================================================
test_that("`is_datey()`", {
  expect_identical(is_datey(NA_datey_), TRUE)
  expect_identical(is_datey(datey(2000, 1, 1, 0)), TRUE)

  expect_identical(is_datey(NA), FALSE)
  expect_identical(is_datey(TRUE), FALSE)
  expect_identical(is_datey(2000), FALSE)
  expect_identical(is_datey(2000L), FALSE)
  expect_identical(is_datey("2000-01-01"), FALSE)
})

# datey <- function(year, month, day, day_fraction, strict = TRUE) ==================================================
test_that("`datey()` clicks", {

  # There are 350640 clicks per year, 960 clicks per ordinary day and 240
  # clicks in 29 Feb. 1 Mar starts 59 * 960 + 240 = 56880 clicks into a year.

  expect_identical(unclass(datey(0999, 12, 31, 1.00)), 350640000L)
  expect_identical(unclass(datey(1000, 01, 01, 0.00)), 350640000L)
  expect_identical(unclass(datey(2000, 01, 01, 0.00)), 701280000L)
  expect_identical(unclass(datey(2000, 01, 01, 0.50)), 701280480L)
  # 2021 * 350640 + 56880 + 15 * 960
  expect_identical(unclass(datey(2021, 03, 15, 1.00)), 708714720L)
  expect_identical(unclass(datey(2021, 03, 16, 0.00)), 708714720L)
})
test_that("`datey()` clicks are the same within leap and non-leap years", {

  testX <- function(month, day, day_fraction, clicks_into_year) {
    for (year in c(1900L, 2000L, 2023L, 2024L)) {
      expect_identical(
        unclass(datey(year, month, day, day_fraction)) - year * 350640L,
        clicks_into_year
      )
    }
  }

  testX(01, 01, 0.00, 0L)
  testX(01, 31, 0.50, 30L * 960L + 480L)
  testX(02, 01, 0.00, 31L * 960L)
  testX(02, 28, 0.00, 58L * 960L)
  testX(02, 28, 0.25, 58L * 960L + 240L)
  testX(03, 01, 0.00, 56880L)
  testX(03, 01, 0.75, 56880L + 720L)
  testX(07, 01, 0.00, 56880L + 122L * 960L)
  testX(12, 31, 0.00, 350640L - 960L)
  testX(12, 31, 1.00, 350640L)

  # 29 Feb starts at 59 * 960 = 56640 in a leap year
  expect_identical(unclass(datey(2024, 02, 29, 0.00)) - 2024L * 350640L, 56640L)
  expect_identical(unclass(datey(2024, 02, 29, 0.50)) - 2024L * 350640L, 56760L)
  expect_identical(unclass(datey(2024, 02, 29, 1.00)) - 2024L * 350640L, 56880L)
})
# datey <- function(year, month, day, day_fraction, strict = TRUE) ==================================================
test_that("`datey()` with vector and scalar `day_fraction`s", {

  year <- c(1960, 2001, 2099);
  month <- c(11, 3, 7);
  day <- c(3, 31, 15);
  df_scalar <- 0.25;
  df_vector <- c(0.25, 0.25, 0.25);

  datey_scalar <- datey(year, month, day, df_scalar)

  datey_vector <- datey(year, month, day, df_vector)

  expect_identical(datey_vector, datey_scalar)
})
test_that("`datey()` cyclically and for integer/double combos", {

  y <- c(1960, 2001, 1999, 2000, 2001, 2099)
  m <- c(12, 3, 7, 1, 8, 5) # All months with 31 days
  d <- c(3, 31, 15, 10, 1, 25)
  f <- c(0.9, 0.1, 0.7, 0.3, 0.55, 0.45)

  y3 <- c(1960, 2001, 1999)
  y3_full <- c(1960, 2001, 1999, 1960, 2001, 1999)
  y2 <- c(1960, 2001)
  y2_full <- c(1960, 2001, 1960, 2001, 1960, 2001)
  y1 <- 1960
  y1_full <- c(1960, 1960, 1960, 1960, 1960, 1960)

  m3 <- c(12, 3, 7)
  m3_full <- c(12, 3, 7, 12, 3, 7)
  m2 <- c(12, 3)
  m2_full <- c(12, 3, 12, 3, 12, 3)
  m1 <- 12
  m1_full <- c(12, 12, 12, 12, 12, 12)

  d3 <- c(3, 31, 15)
  d3_full <- c(3, 31, 15, 3, 31, 15)
  d2 <- c(3, 31)
  d2_full <- c(3, 31, 3, 31, 3, 31)
  d1 <- 3
  d1_full <- c(3, 3, 3, 3, 3, 3)

  f3 <- c(0.9, 0.1, 0.7)
  f3_full <- c(0.9, 0.1, 0.7, 0.9, 0.1, 0.7)
  f2 <- c(0.9, 0.1)
  f2_full <- c(0.9, 0.1, 0.9, 0.1, 0.9, 0.1)
  f1 <- 0.9
  f1_full <- c(0.9, 0.9, 0.9, 0.9, 0.9, 0.9)

  testX <- function(y_act, m_act, d_act, f_act, y_exp, m_exp, d_exp, f_exp) {

    expected <- datey(y_exp, m_exp, d_exp, f_exp)

    y_int <- as.integer(y_act)
    m_int <- as.integer(m_act)
    d_int <- as.integer(d_act)

    y_dbl <- as.double(y_act)
    m_dbl <- as.double(m_act)
    d_dbl <- as.double(d_act)

    expect_identical(datey(y_int, m_int, d_int, f_act), expected)
    expect_identical(datey(y_int, m_int, d_dbl, f_act), expected)
    expect_identical(datey(y_int, m_dbl, d_int, f_act), expected)
    expect_identical(datey(y_int, m_dbl, d_dbl, f_act), expected)
    expect_identical(datey(y_dbl, m_int, d_int, f_act), expected)
    expect_identical(datey(y_dbl, m_int, d_dbl, f_act), expected)
    expect_identical(datey(y_dbl, m_dbl, d_int, f_act), expected)
    expect_identical(datey(y_dbl, m_dbl, d_dbl, f_act), expected)
  }

  testX(y, m, d, f, y, m, d, f) # Test double/integer combos

  testX(y3, m, d, f, y3_full, m, d, f)
  testX(y, m3, d, f, y, m3_full, d, f)
  testX(y, m, d3, f, y, m, d3_full, f)
  testX(y, m, d, f3, y, m, d, f3_full)

  testX(y2, m, d, f, y2_full, m, d, f)
  testX(y, m2, d, f, y, m2_full, d, f)
  testX(y, m, d2, f, y, m, d2_full, f)
  testX(y, m, d, f2, y, m, d, f2_full)

  testX(y1, m, d, f, y1_full, m, d, f)
  testX(y, m1, d, f, y, m1_full, d, f)
  testX(y, m, d1, f, y, m, d1_full, f)
  testX(y, m, d, f1, y, m, d, f1_full)

  testX(y3, m2, d, f, y3_full, m2_full, d, f)
  testX(y, m3, d, f, y, m3_full, d, f)
  testX(y2, m, d3, f, y2_full, m, d3_full, f)
  testX(y, m2, d, f3, y, m2_full, d, f3_full)
  testX(y3, m2, d, f3, y3_full, m2_full, d, f3_full)
  testX(y3, m, d2, f1, y3_full, m, d2_full, f1_full)

  expect_error(datey(y3, m2, d1, f1))
  expect_error(datey(y1, m3, d2, f1))
  expect_error(datey(y1, m1, d3, f2))
  expect_error(datey(y2, m1, d1, f3))
})
test_that("`datey` is illegal but not error for 2999-12-31 plus `day_fraction = 1`", {
  expect_identical(unclass(datey(2999, 12, 31, 1)), 3000L * 350640L)
  expect_identical(unclass(datey(2999, 12, 31, 1)), 1051920000L)
})
test_that("`datey` errors in invalid inputs when `strict = TRUE`", {
  expect_error(datey(999, 12, 31, 0.999998))
  expect_error(datey(3000,01, 01, 0.000002))
})
test_that("`datey` errors for non-integer years, months or days", {
  expect_error(datey(1000.01, 01.00, 01.00, 0.00))
  expect_error(datey(1800.00, 02.01, 05.00, 0.00))
  expect_error(datey(1900.00, 04.00, 10.01, 0.00))
  expect_error(datey(1999.99, 06.00, 15.00, 0.00))
  expect_error(datey(2000.00, 08.99, 20.00, 0.00))
  expect_error(datey(2087.00, 10.00, 25.99, 0.00))
  expect_error(datey(2999.50, 12.00, 31.00, 0.00))
})

# start_day / mid_day <- function(year, month, day, strict = TRUE) ==================================================
test_that("`datey` and `start_day`, `mid_day` and `end_day` are consistent", {
  y <- c(999, 1000, 1900, 1950, 2000, 2020, 2999, 3000)
  m <- c(12, 1, 6, 3, 2, 5, 6, 1)
  d <- c(31, 1, 15, 3, 29, 20, 10, 1)

  expect_identical(datey(y, m, d, 0, strict = FALSE), start_day(y, m, d, strict = FALSE))
  expect_identical(datey(y, m, d, 0.5, strict = FALSE), mid_day(y, m, d, strict = FALSE))
  expect_identical(datey(y, m, d, 1, strict = FALSE), end_day(y, m, d, strict = FALSE))
})

# to_ymdf and datey$xxx ==================================================
test_that("`datey` round-trips from ymdf and back", {

  testX <- function(year, month, day, day_fraction) {
    datey <- datey(year, month, day, day_fraction)

    expect_identical(datey$year, as.integer(year))
    expect_identical(datey$month, as.integer(month))
    expect_identical(datey$day, as.integer(day))
    expect_equal(datey$day_fraction, as.double(day_fraction))

    ymdf <- to_ymdf(datey)
    expect_identical(ymdf$year, as.integer(year))
    expect_identical(ymdf$month, as.integer(month))
    expect_identical(ymdf$day, as.integer(day))
    expect_equal(ymdf$day_fraction, as.double(day_fraction))
  }

  # There are
  # - 960 clicks in every day other than 29 Feb
  # - 240 clicks in 29 Feb

  testX(1800L, 1L, 1L, 0L) # LLLL
  testX(1857L, 1L, 31L, 0.25) # LLLD
  testX(1899, 2, 1, 123 / 960)
  testX(1900, 2, 28, 959 / 960)
  testX(1904, 2, 28, 959 / 960)
  testX(1904, 2, 29, 123 / 240)
  testX(2000, 2, 29, 67 / 240)
  testX(2004, 2, 29, 239 / 240)
  testX(1901, 3, 1, 731 / 960)
  testX(1932L, 3L, 31, 0L) # LLDL
  testX(1945L, 4L, 1, 0) # LLDD
  testX(1976L, 4, 30L, 0L) # LDLL
  testX(1989L, 5, 1L, 0) # LDLD
  testX(2010L, 5, 31, 0L) # LDDL
  testX(2023L, 6, 1, 0) # LDDD
  testX(2054, 6L, 30L, 0L) # DLLL
  testX(2067, 7L, 1L, 0) # DLLD
  testX(2098, 7L, 31, 0L) # DLDL
  testX(2101, 8L, 1, 0) # DLDD
  testX(2132, 8, 31L, 0L) # DDLL
  testX(2145, 9, 1L, 0) # DDLD
  testX(2176, 9, 30, 0L) # DDDL
  testX(2189, 10, 1, 0) # DDDD
  testX(2210, 10, 31, 0)
  testX(2223, 11, 1, 0)
  testX(2254, 11, 30, 0)
  testX(2267, 12, 1, 0)
  testX(2298, 12, 31, 0)
})

# datey.default <- function(x, day_fraction = NULL, strict = TRUE, ...) ==================================================
test_that("`datey.default()`", {
  expect_error(datey(structure(0, class = "FAKE")))
})

# datey.datey <- function(x, day_fraction = NULL, strict = TRUE, ...) ==================================================
test_that("`datey.datey()`", {
  expect_identical(datey(datey(1999, 02, 28, 0.00)), datey(1999, 02, 28, 0.00))
  expect_identical(datey(datey(1999, 11, 17, 0.25)), datey(1999, 11, 17, 0.25))
  expect_identical(datey(datey(2000, 10, 11, 0.00)), datey(2000, 10, 11, 0.00))
  expect_identical(datey(datey(2000, 03, 05, 0.25)), datey(2000, 03, 05, 0.25))
  expect_identical(datey(datey(0999, 12, 31, 0.90, strict = FALSE)), datey::NA_datey_)

  expect_identical(datey(datey(1999, 02, 28, 0.00), day_fraction = 0.75), datey(1999, 02, 28, 0.75))
  expect_identical(datey(datey(1999, 11, 17, 0.25), day_fraction = 0.75), datey(1999, 11, 17, 0.75))
  expect_identical(datey(datey(2000, 10, 11, 0.00), day_fraction = 0.75), datey(2000, 10, 11, 0.75))
  expect_identical(datey(datey(2000, 03, 05, 0.25), day_fraction = 0.75), datey(2000, 03, 05, 0.75))

  expect_identical(datey(datey(0999, 12, 31, 0.90, strict = FALSE), day_fraction = 0.75), datey::NA_datey_)
  expect_identical(datey(datey(0999, 12, 31, 1.00), day_fraction = 0.75), datey(1000, 01, 01, 0.75))
  expect_identical(datey(datey(3000, 01, 01, 0.10, strict = FALSE), day_fraction = 0.25), datey::NA_datey_)
  expect_identical(datey(datey(3000, 01, 01, 0.00), day_fraction = 0.25, strict = FALSE), datey::NA_datey_)
})

# datey.integer <- function(x, day_fraction = NULL, strict = TRUE, ...) ==================================================
test_that("`datey.integer()`", {
  expect_identical(datey(1000L), datey(0999, 12, 31, 1.00))
  expect_identical(datey(1000L), datey(1000, 01, 01, 0.00))
  expect_identical(datey(2999L), datey(2999, 01, 01, 0.00))
  expect_identical(datey(3000L), datey(2999, 12, 31, 1.00))
  expect_identical(datey(3000L), datey(3000, 01, 01, 0.00))

  expect_identical(datey(0999L, strict = FALSE), datey::NA_datey_)
  expect_identical(datey(3001L, strict = FALSE), datey::NA_datey_)
})

# datey.double <- function(x, day_fraction = NULL, strict = TRUE, ...) ==================================================
test_that("`datey.double()`", {

  d_1999_01_15_0.25 <- 1999 + ((15.25 - 1) * 960) / 350640 # Normal year
  d_2000_01_15_0.25 <- 2000 + ((15.25 - 1) * 960) / 350640 # Leap year
  d_2108_02_29_0.25 <- 2108 + (59 * 960 + 0.25 * 240) / 350640 # Leap year
  d_2109_02_28_0.25 <- 2109 + ((31 + 28.25 - 1) * 960) / 350640 # Normal year
  d_2109_03_01_0.25 <- 2109 + (59 * 960 + 240 + 0.25 * 960) / 350640 # Normal year

  expect_identical(datey(1000), datey(0999, 12, 31, 1.0))
  expect_identical(datey(d_1999_01_15_0.25), datey(1999, 01, 15, 0.25))
  expect_identical(datey(d_2000_01_15_0.25), datey(2000, 01, 15, 0.25))
  expect_identical(datey(d_2108_02_29_0.25), datey(2108, 02, 29, 0.25))
  expect_identical(datey(d_2109_02_28_0.25), datey(2109, 02, 28, 0.25))
  expect_identical(datey(d_2109_03_01_0.25), datey(2109, 03, 01, 0.25))

  expect_identical(datey(3000), datey(3000, 01, 01, 0.0))

  expect_identical(datey(1000 - 1/350640, strict = FALSE), datey::NA_datey_)
  expect_identical(datey(3000 + 1/350640, strict = FALSE), datey::NA_datey_)
})
test_that("`datey.double()` maps a year fraction to the same day in every year", {

  # Half a year is 175320 clicks = 56880 + 123 * 960 + 360,
  # i.e. 123 days after 1 Mar (2 Jul) plus 360 / 960 = 0.375 of a day
  for (year in c(1900, 1999, 2000, 2001, 2024)) {
    expect_identical(unclass(datey(year + 0.5)) - as.integer(year) * 350640L, 175320L)
    expect_identical(datey(year + 0.5), datey(year, 07, 02, 0.375))
    expect_identical(format(datey(year + 0.5)), paste0(year, "-07-02.375"))
  }

  # Year fractions are not calendar fractions
  expect_equal(as.double(mid_day(2000, 10, 01)), 2000 + (56880 + 214 * 960 + 480) / 350640)
  expect_false(as.double(mid_day(2000, 10, 01)) == 2000.75)
})

# datey.Date <- function(x, day_fraction = NULL, strict = TRUE, ...) ==================================================
test_that("`datey.Date()`", {

  # Get a `Date` that is actually a fraction
  D_2021_09_16.5 <- mean(c(as.Date("2021-09-16"), as.Date("2021-09-17")))

  expect_identical(datey(as.Date("1000-01-01"), day_fraction = 0.75), datey(1000, 01, 01, 0.75))
  expect_identical(datey(as.Date("2000-07-23"), day_fraction = 0.75), datey(2000, 07, 23, 0.75))
  expect_identical(datey(as.Date("2999-12-31"), day_fraction = 0.75), datey(2999, 12, 31, 0.75))
  expect_identical(datey(D_2021_09_16.5, day_fraction = 0.75), datey(2021, 09, 16, 0.75))
  expect_identical(datey(as.Date("0999-12-31"), day_fraction = 1.00, strict = FALSE), datey::NA_datey_)
  expect_identical(datey(as.Date("3000-01-01"), day_fraction = 0.00, strict = FALSE), datey::NA_datey_)
})
test_that("`datey.Date()` cyclically", {

  Date_A <- as.Date("1000-01-01")
  Date_B <- as.Date("1801-03-05")
  Date_C <- as.Date("1999-05-10")
  Date_D <- as.Date("2004-08-20")
  Date_E <- as.Date("2101-10-25")
  Date_F <- as.Date("2999-12-31")

  Dates <- c(Date_A, Date_B, Date_C, Date_D, Date_E, Date_F)

  f <- c(0.9, 0.1, 0.7, 0.3, 0.55, 0.45)

  Dates3 <- c(Date_A, Date_B, Date_C)
  Dates3_full <- c(Date_A, Date_B, Date_C, Date_A, Date_B, Date_C)
  Dates2 <- c(Date_A, Date_B)
  Dates2_full <- c(Date_A, Date_B, Date_A, Date_B, Date_A, Date_B)
  Dates1 <- Date_A
  Dates1_full <- c(Date_A, Date_A, Date_A, Date_A, Date_A, Date_A)

  f3 <- c(0.9, 0.1, 0.7)
  f3_full <- c(0.9, 0.1, 0.7, 0.9, 0.1, 0.7)
  f2 <- c(0.9, 0.1)
  f2_full <- c(0.9, 0.1, 0.9, 0.1, 0.9, 0.1)
  f1 <- 0.9
  f1_full <- c(0.9, 0.9, 0.9, 0.9, 0.9, 0.9)

  expect_identical(datey(Dates, day_fraction = f3), datey(Dates, day_fraction = f3_full))
  expect_identical(datey(Dates, day_fraction = f2), datey(Dates, day_fraction = f2_full))
  expect_identical(datey(Dates, day_fraction = f1), datey(Dates, day_fraction = f1_full))
  expect_identical(datey(Dates3, day_fraction = f), datey(Dates3_full, day_fraction = f))
  expect_identical(datey(Dates2, day_fraction = f), datey(Dates2_full, day_fraction = f))
  expect_identical(datey(Dates1, day_fraction = f), datey(Dates1_full, day_fraction = f))

  expect_error(datey(Dates3, day_fraction = f2))
  expect_error(datey(Dates2, day_fraction = f3))
})

# datey.POSIXct <- function(x, day_fraction = NULL, strict = TRUE, ...) ==================================================
test_that("`datey.POSIXct()`", {

  expect_identical(datey(as.POSIXct("1000-01-01")), datey(1000, 01, 01, 0.00))
  expect_identical(datey(as.POSIXct("2000-07-23")), datey(2000, 07, 23, 0.00))
  expect_identical(datey(as.POSIXct("3000-01-01")), datey(3000, 01, 01, 0.00))
  expect_identical(datey(as.POSIXct("0999-12-31"), strict = FALSE), datey::NA_datey_)
  expect_identical(datey(as.POSIXct("3000-01-01 00:00:01"), strict = FALSE), datey::NA_datey_)

  expect_identical(datey(as.POSIXct("1000-01-01"), day_fraction = 0.75), datey(1000, 01, 01, 0.75))
  expect_identical(datey(as.POSIXct("2000-07-23"), day_fraction = 0.75), datey(2000, 07, 23, 0.75))
  expect_identical(datey(as.POSIXct("2999-12-31"), day_fraction = 0.75), datey(2999, 12, 31, 0.75))
  expect_identical(datey(as.POSIXct("2021-09-16 12:00"), day_fraction = 0.75), datey(2021, 09, 16, 0.75))
  expect_identical(datey(as.POSIXct("3000-01-01"), day_fraction = 0.00), datey(3000, 01, 01, 0.00))
  expect_identical(datey(as.POSIXct("0999-12-31"), day_fraction = 1.00, strict = FALSE), datey::NA_datey_)
  expect_identical(datey(as.POSIXct("3000-01-01"), day_fraction = 0.0007, strict = FALSE), datey::NA_datey_)
})
test_that("`datey.POSIXct()` uses the time of day as the day fraction", {

  expect_identical(datey(as.POSIXct("2021-09-16 12:00")), datey(2021, 09, 16, 0.50))
  expect_identical(datey(as.POSIXct("2021-09-16 06:00")), datey(2021, 09, 16, 0.25))
  expect_identical(datey(as.POSIXct("2021-09-16 18:00")), datey(2021, 09, 16, 0.75))
  expect_identical(datey(as.POSIXct("2024-02-29 12:00")), mid_day(2024, 02, 29))
  expect_identical(datey(as.POSIXct("2023-02-28 12:00")), mid_day(2023, 02, 28))

  # 1 minute is 960 / 1440 = 2 / 3 click so 1 minute after midnight rounds
  # to 1 click
  expect_identical(
    unclass(datey(as.POSIXct("2021-09-16 00:01"))),
    unclass(start_day(2021, 09, 16)) + 1L
  )

  # One second before midnight rounds to the end of the day, which on 28 Feb
  # is the start of 1 Mar in a non-leap year and of 29 Feb in a leap year
  expect_identical(datey(as.POSIXct("2023-02-28 23:59:59")), start_day(2023, 03, 01))
  expect_identical(datey(as.POSIXct("2024-02-28 23:59:59")), start_day(2024, 02, 29))
})

# datey.POSIXlt <- function(x, day_fraction = NULL, strict = TRUE, ...) ==================================================
test_that("`datey.POSIXlt()`", {

  expect_identical(datey(as.POSIXlt("1000-01-01")), datey(1000, 01, 01, 0.00))
  expect_identical(datey(as.POSIXlt("2000-07-23")), datey(2000, 07, 23, 0.00))
  expect_identical(datey(as.POSIXlt("3000-01-01")), datey(3000, 01, 01, 0.00))
  expect_identical(datey(as.POSIXlt("0999-12-31"), strict = FALSE), datey::NA_datey_)
  expect_identical(datey(as.POSIXlt("3000-01-01 00:00:01"), strict = FALSE), datey::NA_datey_)

  expect_identical(datey(as.POSIXlt("1000-01-01"), day_fraction = 0.75), datey(1000, 01, 01, 0.75))
  expect_identical(datey(as.POSIXlt("2000-07-23"), day_fraction = 0.75), datey(2000, 07, 23, 0.75))
  expect_identical(datey(as.POSIXlt("2999-12-31"), day_fraction = 0.75), datey(2999, 12, 31, 0.75))
  expect_identical(datey(as.POSIXlt("2021-09-16 12:00"), day_fraction = 0.75), datey(2021, 09, 16, 0.75))
  expect_identical(datey(as.POSIXlt("3000-01-01"), day_fraction = 0.00), datey(3000, 01, 01, 0.00))
  expect_identical(datey(as.POSIXlt("0999-12-31"), day_fraction = 1.00, strict = FALSE), datey::NA_datey_)
  expect_identical(datey(as.POSIXlt("3000-01-01"), day_fraction = 0.0007, strict = FALSE), datey::NA_datey_)
})

# datey.character <- function(x, day_fraction = NULL, strict = TRUE, blank_is_NA = FALSE, ...) ==================================================
test_that("`datey.character()`", {

  testX <- function(x, text) {
    expect_identical(datey(text), x)

    text_no_fraction <- sub("\\..*", "", text)
    expect_identical(datey(text_no_fraction, day_fraction = 0.00), datey(x, day_fraction = 0.00))
    expect_identical(datey(text_no_fraction, day_fraction = 0.75), datey(x, day_fraction = 0.75))

    # While we're here, check that text round-trips
    expect_identical(x, datey(format(x)))
  }

  testX(datey(1999), "1999-01-01")
  testX(datey(1999), "1999-01-01.000")

  # 1 day is 960 clicks in every year
  # 1 click / 1 day = 1 / 960 = 0.0010416667
  testX(datey(1999 + 1 / 350640), "1999-01-01.001")
  testX(datey(1999 + 1 / 350640), "1999-01-01.0010416667")
  testX(datey(2000 + 1 / 350640), "2000-01-01.001")
  testX(datey(2000 + 1 / 350640), "2000-01-01.0010416667")

  # 1 July is 59 * 960 + 240 + 122 * 960 = 174000 clicks into every year
  # 777 clicks / 1 day = 777 / 960 = 0.809375
  testX(datey(1999 + (174000 + 777) / 350640), "1999-07-01.8094")
  testX(datey(1999 + (174000 + 777) / 350640), "1999-07-01.809375")
  testX(datey(2000 + (174000 + 777) / 350640), "2000-07-01.8094")
  testX(datey(2000 + (174000 + 777) / 350640), "2000-07-01.809375")

  # (1 day less 1 click) / 1 day = 959 / 960 = 0.9989583
  testX(datey(1999 + (350640 - 1) / 350640), "1999-12-31.999")
  testX(datey(1999 + (350640 - 1) / 350640), "1999-12-31.9989583")
  testX(datey(2000 + (350640 - 1) / 350640), "2000-12-31.999")
  testX(datey(2000 + (350640 - 1) / 350640), "2000-12-31.9989583")

  # 29 Feb is 240 clicks starting 59 * 960 = 56640 clicks into the year
  # 1 click / 29 Feb = 1 / 240 = 0.0041666667
  testX(datey(2000 + (56640 + 1) / 350640), "2000-02-29.0042")
  testX(datey(2000 + (56640 + 1) / 350640), "2000-02-29.0041666667")
  testX(datey(2000 + (56640 + 60) / 350640), "2000-02-29.25")
})
test_that("`datey.character()` accepts 29 Feb in any year without a `day_fraction`", {

  feb_29_2025 <- start_day(2024, 02, 29) + durationy(1)

  expect_identical(unclass(feb_29_2025), 2025L * 350640L + 56640L)
  expect_identical(datey("2025-02-29"), feb_29_2025)
  expect_identical(datey("2025-02-29.0"), feb_29_2025)
  expect_identical(datey("2025-02-29.5"), feb_29_2025 + durationy(120 / 350640))
  expect_identical(datey("2025-02-29.25"), feb_29_2025 + durationy(60 / 350640))
  expect_identical(datey("1900-02-29.75"), datey(1900 + (56640 + 180) / 350640))

  # A whole 29 Feb takes a non-leap year to 1 Mar
  expect_identical(datey("2025-02-29.99999"), start_day(2025, 03, 01))

  # Other days that do not exist are still invalid
  expect_error(datey("2025-02-30"))
  expect_error(datey("2024-02-30"))
  expect_identical(datey("2025-02-30", strict = FALSE), NA_datey_)
})
test_that("`datey.character()` rejects 29 Feb in a non-leap year with a `day_fraction`", {

  msg <- "`day` must be 1 to M, where M is the number of days in the month."

  expect_error(datey("2025-02-29", day_fraction = 0.5), msg, fixed = TRUE)
  expect_error(start_day("2025-02-29"), msg, fixed = TRUE)
  expect_error(mid_day("2025-02-29"), msg, fixed = TRUE)
  expect_error(end_day("2025-02-29"), msg, fixed = TRUE)
  expect_identical(datey("2025-02-29", day_fraction = 0.5, strict = FALSE), NA_datey_)
  expect_identical(start_day("2025-02-29", strict = FALSE), NA_datey_)

  expect_identical(start_day("2024-02-29"), start_day(2024, 02, 29))
})
test_that("`datey.character()` cyclically", {

  text_A <- "1000-01-01"
  text_B <- "1801-03-05"
  text_C <- "1999-05-10"
  text_D <- "2004-08-20"
  text_E <- "2101-10-25"
  text_F <- "2999-12-31"

  texts <- c(text_A, text_B, text_C, text_D, text_E, text_F)

  f <- c(0.9, 0.1, 0.7, 0.3, 0.55, 0.45)

  texts3 <- c(text_A, text_B, text_C)
  texts3_full <- c(text_A, text_B, text_C, text_A, text_B, text_C)
  texts2 <- c(text_A, text_B)
  texts2_full <- c(text_A, text_B, text_A, text_B, text_A, text_B)
  texts1 <- text_A
  texts1_full <- c(text_A, text_A, text_A, text_A, text_A, text_A)

  f3 <- c(0.9, 0.1, 0.7)
  f3_full <- c(0.9, 0.1, 0.7, 0.9, 0.1, 0.7)
  f2 <- c(0.9, 0.1)
  f2_full <- c(0.9, 0.1, 0.9, 0.1, 0.9, 0.1)
  f1 <- 0.9
  f1_full <- c(0.9, 0.9, 0.9, 0.9, 0.9, 0.9)

  expect_identical(datey(texts, day_fraction = f3), datey(texts, day_fraction = f3_full))
  expect_identical(datey(texts, day_fraction = f2), datey(texts, day_fraction = f2_full))
  expect_identical(datey(texts, day_fraction = f1), datey(texts, day_fraction = f1_full))
  expect_identical(datey(texts3, day_fraction = f), datey(texts3_full, day_fraction = f))
  expect_identical(datey(texts2, day_fraction = f), datey(texts2_full, day_fraction = f))
  expect_identical(datey(texts1, day_fraction = f), datey(texts1_full, day_fraction = f))

  expect_error(datey(texts3, day_fraction = f2))
  expect_error(datey(texts2, day_fraction = f3))
})
test_that("`datey.character()` handles blanks as specified", {

  expect_error(datey(""))
  expect_error(datey("", strict = TRUE))
  expect_error(datey("", strict = FALSE))

  expect_error(datey("", blank_is_NA = FALSE))
  expect_error(datey("", strict = TRUE, blank_is_NA = FALSE))
  expect_error(datey("", strict = FALSE, blank_is_NA = FALSE))

  expect_identical(datey("", blank_is_NA = TRUE), NA_datey_)
  expect_identical(datey("", strict = TRUE, blank_is_NA = TRUE), NA_datey_)
  expect_identical(datey("", strict = FALSE, blank_is_NA = TRUE), NA_datey_)
})
test_that("`datey.character()` handling of doubly specified day_fractions", {
  expect_error(datey("2000-01-01.0", day_fraction = 0))
})
test_that("`datey.character()` handles invalids as specified", {

  testInvalid <- function(text) {
    expect_error(datey(text))
    expect_error(datey(text, strict = TRUE))
    expect_identical(datey(text, strict = FALSE), NA_datey_)
  }

  testInvalid("abc")
  testInvalid("0999-12-31.9999999")
  testInvalid("0999-12-31")
  testInvalid("3000-01-01.0000001")
  testInvalid("3000-01-02")
})
# start_day / mid_day / end_day / is_start_day / is_mid_day ==================================================
test_that("`as_XXX_day()` and `is_XXX_day()`", {

  testX <- function(y, m, d) {
    d_0.00 <- datey(y, m, d, 0.00)
    d_0.50 <- datey(y, m, d, 0.50)
    d_1.00 <- datey(y, m, d, 1.00)

    expect_identical(start_day(y, m, d), d_0.00)
    expect_identical(mid_day(y, m, d), d_0.50)
    expect_identical(end_day(y, m, d), d_1.00)

    expect_identical(is_start_day(d_0.00), TRUE)
    expect_identical(is_mid_day(d_0.00), FALSE)
    expect_identical(is_start_day(d_0.50), FALSE)
    expect_identical(is_mid_day(d_0.50), TRUE)
    expect_identical(is_start_day(d_1.00), TRUE)
    expect_identical(is_mid_day(d_1.00), FALSE)

    d_0.25 <- datey(y, m, d, 0.25)
    expect_identical(is_start_day(d_0.25), FALSE)
    expect_identical(is_mid_day(d_0.25), FALSE)
  }

  testX(1000, 01, 01)
  testX(2000, 07, 23)
  testX(2024, 02, 28)
  testX(2024, 02, 29)
  testX(2024, 03, 01)
  testX(2025, 02, 28)
  testX(2025, 03, 01)
  testX(2999, 12, 30) # day = 31 will create an NA
})
test_that("`end_day()` of 28 Feb is the start of the next grid day", {

  # Non-leap years: the end of 28 Feb is the start of 1 Mar
  for (year in c(1900, 1999, 2001, 2023, 2025, 2100)) {
    expect_identical(end_day(year, 02, 28), start_day(year, 03, 01))
    expect_identical(datey(year, 02, 28, 1.00), start_day(year, 03, 01))
    # 0.9999 of a day is 959.904 clicks, which rounds to the full 960 clicks
    expect_identical(datey(year, 02, 28, 0.9999), start_day(year, 03, 01))
    expect_identical(datey(year, 02, 28, 959 / 960), start_day(year, 03, 01) - durationy(241 / 350640))
  }

  # Leap years: the end of 28 Feb is the start of 29 Feb
  for (year in c(1904, 2000, 2024)) {
    expect_identical(end_day(year, 02, 28), start_day(year, 02, 29))
    expect_identical(datey(year, 02, 28, 0.9999), start_day(year, 02, 29))
    expect_identical(end_day(year, 02, 29), start_day(year, 03, 01))
  }
})
test_that("28 Feb to 1 Mar spans 1200 clicks in every year", {
  for (year in c(1000L, 1900L, 1999L, 2000L, 2001L, 2002L, 2003L, 2004L, 2100L, 2999L)) {
    expect_identical(unclass(start_day(year, 03, 01)) - unclass(start_day(year, 02, 28)), 1200L)
    expect_identical(start_day(year, 03, 01) - start_day(year, 02, 28), durationy(1200 / 350640))
  }
})
test_that("calendar constructors reject 29 Feb in non-leap years", {

  msg <- "`day` must be 1 to M, where M is the number of days in the month."

  for (year in c(1900, 2001, 2023, 2025, 2100)) {
    expect_error(start_day(year, 02, 29), msg, fixed = TRUE)
    expect_error(mid_day(year, 02, 29), msg, fixed = TRUE)
    expect_error(end_day(year, 02, 29), msg, fixed = TRUE)
    expect_error(datey(year, 02, 29, 0.5), msg, fixed = TRUE)

    expect_identical(start_day(year, 02, 29, strict = FALSE), NA_datey_)
    expect_identical(datey(year, 02, 29, 0.5, strict = FALSE), NA_datey_)
  }

  for (year in c(1904, 2000, 2024)) {
    expect_false(is.na(start_day(year, 02, 29)))
    expect_false(is.na(datey(year, 02, 29, 0.5)))
  }
})
test_that("29 Feb in a non-leap year is a valid `datey` reachable by arithmetic", {

  feb_29_2024 <- start_day(2024, 02, 29)
  clicks <- function(n) durationy(n / 350640)

  # 2025, 2026, 2027, 2100 (a century), 2023 and 2001
  for (n in c(1L, 2L, 3L, 76L, -1L, -23L)) {
    year <- 2024L + n
    start <- feb_29_2024 + durationy(n)
    quarter <- start + clicks(60)
    middle <- start + clicks(120)
    last <- start + clicks(239)

    expect_identical(unclass(start), year * 350640L + 56640L)

    expect_identical(start$year, year)
    expect_identical(start$month, 2L)
    expect_identical(start$day, 29L)
    expect_identical(start$day_fraction, 0)
    ymdf <- to_ymdf(middle)
    expect_identical(ymdf$year, year)
    expect_identical(ymdf$month, 2L)
    expect_identical(ymdf$day, 29L)
    expect_identical(ymdf$day_fraction, 0.5)
    expect_equal(quarter$day_fraction, 0.25)
    expect_equal(last$day_fraction, 239 / 240)

    expect_identical(format(start), paste0(year, "-02-29.0"))
    expect_identical(format(quarter), paste0(year, "-02-29.25"))
    expect_identical(format(middle), paste0(year, "-02-29.5"))
    expect_identical(format(last), paste0(year, "-02-29.9958"))
    expect_identical(format(middle, include_day_fraction = FALSE), paste0(year, "-02-29"))

    # Text round trips
    for (x in list(start, quarter, middle, last)) {
      expect_identical(datey(as.character(x)), x)
      expect_identical(datey(format(x)), x)
    }

    expect_identical(is_start_day(c(start, quarter, middle, last)), c(TRUE, FALSE, FALSE, FALSE))
    expect_identical(is_mid_day(c(start, quarter, middle, last)), c(FALSE, FALSE, TRUE, FALSE))

    # Either side of the 29 Feb slot
    expect_identical(start - clicks(960), start_day(year, 02, 28))
    expect_identical(start + clicks(240), start_day(year, 03, 01))
    expect_identical(last + clicks(1), start_day(year, 03, 01))
  }
})
test_that("`datey.datey()` replaces the day fraction within the grid day", {

  feb_29_2025 <- start_day(2024, 02, 29) + durationy(1)
  clicks <- function(n) durationy(n / 350640)
  inside <- feb_29_2025 + clicks(60)

  expect_identical(datey(inside, day_fraction = 0.00), feb_29_2025)
  expect_identical(datey(inside, day_fraction = 0.50), feb_29_2025 + clicks(120))
  expect_identical(datey(inside, day_fraction = 1.00), start_day(2025, 03, 01))
  expect_identical(start_day(inside), feb_29_2025)
  expect_identical(mid_day(inside), feb_29_2025 + clicks(120))
  expect_identical(end_day(inside), start_day(2025, 03, 01))

  # In a non-leap year the end of 28 Feb is the start of 1 Mar
  expect_identical(datey(datey(2025, 02, 28, 0.25), day_fraction = 1.00), start_day(2025, 03, 01))
  expect_identical(datey(datey(2024, 02, 28, 0.25), day_fraction = 1.00), start_day(2024, 02, 29))
  expect_identical(datey(datey(2024, 02, 29, 0.25), day_fraction = 1.00), start_day(2024, 03, 01))
})

# as.double.datey <- function(x, ...) ==================================================
# as.numeric dispatches to as.double.XXX
test_that("`is.numeric.datey()`, `as.numeric.datey()` and `as.double.datey()`", {
  expect_identical(is.numeric(datey(2000, 1, 1, 0)), FALSE)
  expect_identical(as.numeric(datey(2000, 1, 1, 0)), 2000)
  expect_identical(as.double(datey(2000, 1, 1, 0)), 2000)
  expect_identical(is.numeric(NA_datey_), FALSE)
  expect_identical(as.numeric(NA_datey_), NA_real_)
  expect_identical(as.double(NA_datey_), NA_real_)
})

# as.integer.datey <- function(x, ...) ==================================================
test_that("`as.integer.datey()`", {
  expect_identical(as.integer(datey(2000, 1, 1, 0)), 2000L)
  expect_identical(as.integer(datey(2000, 7, 1, 0)), 2000L)
  expect_identical(as.integer(datey(2000, 7, 15, 0.75)), 2000L)
  expect_identical(as.integer(datey(2000, 12, 31, 0.9993)), 2000L)
  expect_identical(as.integer(NA_datey_), NA_integer_)
})

# is.na.datey <- function(x) ==================================================
test_that("`is.na.datey()`", {
  expect_identical(is.na(NA_datey_), TRUE)
  expect_identical(is.na(datey(0999, 12, 31, 0.999998, strict = FALSE)), TRUE)
  expect_identical(is.na(datey(3000, 01, 01, 0.000002, strict = FALSE)), TRUE)

  expect_identical(is.na(datey(0999, 12, 31, 1.00)), FALSE)
  expect_identical(is.na(datey(1000, 01, 01, 0.00)), FALSE)
  expect_identical(is.na(datey(2020, 05, 23, 0.4567)), FALSE)
  expect_identical(is.na(datey(2999, 12, 31, 1.0)), FALSE)
})

# anyNA.datey = function(x, recursive=FALSE) ==================================================
test_that("`anyNA.datey()`", {

  na_1 <- NA_datey_
  na_2 <- datey(0999, 12, 31, 0.999998, strict = FALSE)
  na_3 <- datey(3000, 01, 01, 0.000002, strict = FALSE)

  d_1 <- datey(1000, 01, 01, 0.00)
  d_2 <- datey(2020, 05, 23, 0.4567)
  d_3 <- datey(2999, 12, 31, 0.9993)

  expect_identical(anyNA(c(na_1)), TRUE)
  expect_identical(anyNA(c(na_2)), TRUE)
  expect_identical(anyNA(c(na_1, na_2)), TRUE)
  expect_identical(anyNA(c(d_1, na_2, na_3)), TRUE)
  expect_identical(anyNA(c(na_2, d_3, na_3)), TRUE)
  expect_identical(anyNA(c(d_1, d_2, na_3)), TRUE)

  expect_identical(anyNA(c(d_1)), FALSE)
  expect_identical(anyNA(c(d_1, d_2)), FALSE)
  expect_identical(anyNA(c(d_1, d_2, d_3)), FALSE)
})

# c.datey <- function(..., recursive = FALSE) ==================================================
test_that("`c()` on `datey`", {
  expect_identical(is_datey(c(datey(2000, 1, 1, 0), datey(2000, 1, 1, 0))), TRUE)
  expect_identical(is_datey(c(NA_datey_, datey(2000, 1, 1, 0))), TRUE)
})

# format.datey <- function(x, include_day_fraction = TRUE, ...) ==================================================
test_that("`format.datey()` on NA", {

  expect_identical(format(NA_datey_), NA_character_)
  expect_identical(format(datey(0999, 12, 31, 0.999998, strict = FALSE)), NA_character_)
  expect_identical(format(datey(3000, 01, 01, 0.000002, strict = FALSE)), NA_character_)
})
test_that("`format.datey()`", {

  testX <- function(y, m, d, f, text) {
    x <- datey(y, m, d, f)

    expect_identical(format(x), text)
    expect_identical(format(x, include_day_fraction = TRUE), text)

    # While we're here check this round trips:
    expect_identical(datey(text), x)

    text_no_fraction <- sub("\\..*", "", text)
    expect_identical(format(x, include_day_fraction = FALSE), text_no_fraction)
  }

  # Clicks in an ordinary day = 960 = 2^6 * 3 * 5
  # Clicks in 29 Feb = 240 = 2^4 * 3 * 5

  # Min legal
  testX(1000, 01, 01, 0.0000, "1000-01-01.0")
  # Max legal
  testX(3000, 01, 01, 0.0000, "3000-01-01.0")

  # Days are the same length in leap and non-leap years
  for (y in c(1999, 2000)) {
    # 1 dp:
    testX(y, 07, 23, 0 / 960, paste0(y, "-07-23.0"))
    testX(y, 07, 23, 96 / 960, paste0(y, "-07-23.1"))
    testX(y, 07, 23, 480 / 960, paste0(y, "-07-23.5"))
    testX(y, 07, 23, 864 / 960, paste0(y, "-07-23.9"))
    # 2 dp:
    testX(y, 07, 23, 48 / 960, paste0(y, "-07-23.05"))
    testX(y, 07, 23, 240 / 960, paste0(y, "-07-23.25"))
    testX(y, 07, 23, 432 / 960, paste0(y, "-07-23.45"))
    testX(y, 07, 23, 912 / 960, paste0(y, "-07-23.95"))
    # 3 dp:
    testX(y, 07, 23, 1 / 960, paste0(y, "-07-23.001"))
    testX(y, 07, 23, 120 / 960, paste0(y, "-07-23.125"))
    testX(y, 07, 23, 479 / 960, paste0(y, "-07-23.499"))
    testX(y, 07, 23, 481 / 960, paste0(y, "-07-23.501"))
    testX(y, 07, 23, 840 / 960, paste0(y, "-07-23.875"))
    testX(y, 07, 23, 959 / 960, paste0(y, "-07-23.999"))
    # 4 dp:
    testX(y, 07, 23, 2 / 960, paste0(y, "-07-23.0021"))
    testX(y, 07, 23, 7 / 960, paste0(y, "-07-23.0073"))
    testX(y, 07, 23, 319 / 960, paste0(y, "-07-23.3323"))
    testX(y, 07, 23, 320 / 960, paste0(y, "-07-23.3333"))
    testX(y, 07, 23, 321 / 960, paste0(y, "-07-23.3344"))
    testX(y, 07, 23, 640 / 960, paste0(y, "-07-23.6667"))
    testX(y, 07, 23, 641 / 960, paste0(y, "-07-23.6677"))
    testX(y, 07, 23, 958 / 960, paste0(y, "-07-23.9979"))
  }

  # 29 Feb in a leap year:
  testX(2000, 02, 29, 0 / 240, "2000-02-29.0")
  testX(2000, 02, 29, 1 / 240, "2000-02-29.0042")
  testX(2000, 02, 29, 24 / 240, "2000-02-29.1")
  testX(2000, 02, 29, 60 / 240, "2000-02-29.25")
  testX(2000, 02, 29, 120 / 240, "2000-02-29.5")
  testX(2000, 02, 29, 239 / 240, "2000-02-29.9958")
})

test_that("`format.datey()` with `day_fraction_digits`", {
  text <- function(x, digits) format(datey(x), day_fraction_digits = digits)

  expect_identical(text("1945-01-11.2188", NULL), "1945-01-11.2188")
  expect_identical(text("1945-01-11.2188", 1), "1945-01-11.2")
  expect_identical(text("1945-01-11.2188", 2L), "1945-01-11.22")

  # Trailing zeros are kept
  expect_identical(text("2001-02-03.5", 3), "2001-02-03.500")
  expect_identical(text("2001-02-03.0", 1), "2001-02-03.0")

  # Exact ties go to the even digit
  expect_identical(text(c("2001-02-03.05", "2001-02-03.15", "2001-02-03.25"), 1), paste0("2001-02-03.", c(0, 2, 2)))

  # A fraction that rounds up to 1 moves to the next day on the grid
  expect_identical(text("1945-01-11.94", 1), "1945-01-11.9")
  expect_identical(text("1945-01-11.98", 1), "1945-01-12.0")
  expect_identical(text("1945-01-11.98", 2), "1945-01-11.98")
  expect_identical(text("2019-12-31.98", 1), "2020-01-01.0")
  expect_identical(text("2999-12-31.98", 1), "3000-01-01.0")
  expect_identical(text("2020-02-28.98", 1), "2020-02-29.0")
  expect_identical(text("2020-02-29.98", 1), "2020-03-01.0")
  expect_identical(text("2019-02-28.98", 1), "2019-02-29.0")
  expect_identical(text("2019-02-29.98", 1), "2019-03-01.0")

  expect_identical(format(c(datey(2000), NA_datey_), day_fraction_digits = 1), c("2000-01-01.0", NA))
  expect_output(print(datey("1945-01-11.2188"), day_fraction_digits = 1), "1945-01-11.2$")
})
test_that("`format.datey()` with `day_fraction_digits` for every click in a year", {
  x <- datey(2019) + durationy((0:350639) / 350640)
  ymdf <- to_ymdf(x)
  clicks_in_day <- ifelse(ymdf$month == 2L & ymdf$day == 29L, 240, 960)
  clicks_into_day <- round(ymdf$day_fraction * clicks_in_day)
  start_of_next_day <- x + durationy((clicks_in_day - clicks_into_day) / 350640)

  for (digits in 1:4) {
    scaled <- clicks_into_day * 10^digits
    expected <- scaled %/% clicks_in_day
    twice_remainder <- 2 * (scaled %% clicks_in_day)
    round_up <- twice_remainder > clicks_in_day | (twice_remainder == clicks_in_day & expected %% 2 == 1)
    expected <- expected + round_up
    is_next_day <- expected == 10^digits
    day <- x
    day[is_next_day] <- start_of_next_day[is_next_day]
    expected[is_next_day] <- 0
    expected <- paste0(format(day, include_day_fraction = FALSE), sprintf(".%0*d", digits, as.integer(expected)))
    expect_identical(format(x, day_fraction_digits = digits), expected)
  }

  # 4 places is the same as the default except for trailing zeros
  expect_identical(sub("(\\..+?)0+$", "\\1", format(x, day_fraction_digits = 4), perl = TRUE), format(x))
})
test_that("`day_fraction_digits` is validated", {
  x <- datey(2000)
  for (digits in list(0, 5, 1.5, NA, NA_real_, "1", 1:2, numeric(), TRUE)) {
    expect_error(format(x, day_fraction_digits = digits), "must be `NULL` or 1, 2, 3 or 4")
  }
  expect_error(format(x, include_day_fraction = FALSE, day_fraction_digits = 1), "cannot be used")
})

# print.datey <- function(x, include_day_fraction = TRUE, max = NULL, ...) ==================================================
# NO EXPLICIT TEST
