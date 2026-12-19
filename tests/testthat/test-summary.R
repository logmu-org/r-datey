# Date and duration arithmetic on an annual grid for R
#
# This file is licensed to you under the MIT License.
#
# Copyright (c) Tim Gordon

test_that("mean of datey", {
  x <- c(datey(1950), datey(1900), datey(2000), datey(2050))
  expect_identical(mean(x), datey(1975))
})

test_that("mean of durationy", {
  x <- c(durationy(-5), durationy(+10), durationy(+1))
  expect_identical(mean(x), durationy(+2))
})

test_that("summaries of datey", {
  x <- c(datey(1950), datey(1900), datey(2000), datey(2050))
  x2 <- c(datey(1800), datey(2100))
  expect_identical(min(x), datey(1900))
  expect_identical(min(x, x2), datey(1800))
  expect_identical(max(x), datey(2050))
  expect_identical(max(x, x2), datey(2100))
  expect_identical(range(x), c(datey(1900), datey(2050)))
  expect_identical(range(x, x2), c(datey(1800), datey(2100)))
})

test_that("summaries of durationy", {
  x <- c(durationy(-5), durationy(+10), durationy(+1))
  x2 <- c(durationy(-10), durationy(+20))
  expect_identical(min(x), durationy(-5))
  expect_identical(min(x, x2), durationy(-10))
  expect_identical(max(x), durationy(+10))
  expect_identical(max(x, x2), durationy(+20))
  expect_identical(range(x), c(durationy(-5),durationy(+10)))
  expect_identical(range(x, x2), c(durationy(-10),durationy(+20)))
})

test_that("sum of durationy is a number of years", {
  d <- durationy(c(1, 2.5, -0.25))
  expect_identical(sum(d), 3.25)
  expect_identical(sum(d, durationy(1)), 4.25)
  expect_identical(sum(d[0]), 0)

  # More than the limit for a `durationy` and the largest integer
  expect_identical(sum(rep(durationy(2000), 100)), 200000)

  expect_identical(sum(c(d, NA_durationy_)), NA_real_)
  expect_identical(sum(c(d, NA_durationy_), na.rm = TRUE), 3.25)
  expect_identical(sum(NA_durationy_, na.rm = TRUE), 0)

  expect_error(sum(d, datey(2000)))
  expect_error(sum(datey(2000)))
  expect_error(prod(d))
})

test_that("summary of datey and durationy", {
  labels <- c("Min", "Q1", "Median", "Mean", "Q3", "Max", "Missing")

  s <- summary(datey(c(2000, 2002, NA, 2004)))
  expect_named(s, labels)
  expect_identical(
    unclass(s),
    list(
      Min = datey(2000), Q1 = datey(2001), Median = datey(2002), Mean = datey(2002),
      Q3 = datey(2003), Max = datey(2004), Missing = 1L
    )
  )

  s <- summary(durationy(c(1, 2, 3, 6)))
  expect_identical(
    unclass(s),
    list(
      Min = durationy(1), Q1 = durationy(1.75), Median = durationy(2.5), Mean = durationy(3),
      Q3 = durationy(3.75), Max = durationy(6), Missing = 0L
    )
  )

  # Rounded to the nearest click, as for `mean()`
  one_click <- durationy(1 / 350640)
  x <- datey(2000) + c(durationy(0), one_click, one_click)
  expect_identical(summary(x)$Mean, datey(2000) + one_click)
  expect_identical(summary(x)$Mean, mean(x))
})

test_that("summary with no valid values", {
  for (x in list(NA_datey_, datey(2000)[0], NA_durationy_, durationy(1)[0])) {
    s <- summary(x)
    expect_true(all(vapply(s[1:6], is.na, NA)))
    expect_identical(class(s$Mean), class(x))
    expect_identical(s$Missing, length(x))
  }
})

test_that("summary is formatted and printed", {
  s <- summary(datey(c("1945-01-11.2188", "1945-01-11.2188")))
  expect_identical(format(s)[["Min"]], "1945-01-11.2188")
  expect_identical(format(s, day_fraction_digits = 1)[["Min"]], "1945-01-11.2")
  expect_identical(format(s)[["Missing"]], "0")
  expect_output(expect_identical(print(s, day_fraction_digits = 1), s), "1945-01-11.2 ", fixed = TRUE)
})

test_that("summary of a data frame", {
  data <- data.frame(
    date = datey(c(2000, 2002, NA, 2004)),
    duration = durationy(c(1, 2, 3, 6)),
    number = 1:4
  )
  cells <- summary(data)
  expect_match(cells[1, 1], "Min +:2000-01-01.0")
  expect_match(cells[7, 1], "Missing *:1")
  expect_match(cells[4, 2], "Mean +:3 yr")

  # An interval has no summary of its own but must not stop the others
  data$interval <- data$date %to% datey(2005)
  expect_error(summary(data), NA)
})
